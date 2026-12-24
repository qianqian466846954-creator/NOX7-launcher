import AppKit
import AVFoundation

let ink = NSColor(srgbRed:0.08,green:0.23,blue:0.24,alpha:1)
let paper = NSColor(srgbRed:0.92,green:0.94,blue:0.925,alpha:1)
let accent = NSColor(srgbRed:0.09,green:0.39,blue:0.40,alpha:1)
func label(_ text: String, size: CGFloat, mono: Bool = false) -> NSTextField {
    let field = NSTextField(labelWithString:text)
    field.font = mono ? .monospacedSystemFont(ofSize:size,weight:.medium) : .systemFont(ofSize:size,weight:.medium)
    field.textColor = ink
    field.sizeToFit()
    return field
}
func button(_ name: String, target: AnyObject?, action: Selector) -> NSButton {
    let b = NSButton(title:name,target:target,action:action)
    b.bezelStyle = .rounded
    b.sizeToFit()
    return b
}

// A decorative surface must never participate in hit-testing or first responder selection.
final class Wallpaper: NSView {
    let code = CALayer()
    let titles = CALayer()
    let plain=CALayer()
    let helix=CALayer()
    let helixInk=CALayer()
    let helixGuard=CAGradientLayer()
    let keepType=CALayer()
    let curve=try? SealMap.read(Settings.directory.appendingPathComponent("seal-phase.json"))
    var angle=0.0
    let poster = CALayer()
    let codeMask = CAGradientLayer()
    private(set) var waiting = false
    private(set) var imageRect = CGRect.zero
    var isWallpaper = false
    let playback: Playback
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override var acceptsFirstResponder: Bool { false }
    init(_ p: Playback) {
        playback = p
        super.init(frame:.zero)
        wantsLayer = true
        layer?.backgroundColor = paper.cgColor
        layer?.masksToBounds = true
        layer?.addSublayer(poster)
        layer?.addSublayer(p.idle)
        layer?.addSublayer(p.opening)
        layer?.insertSublayer(titles,below:p.opening)
        layer?.insertSublayer(plain,below:titles)
        plain.opacity=0
        helix.opacity=0
        titles.opacity=0
        func load(_ name:String) -> CGImage {
            let url=Settings.directory.appendingPathComponent(name)
            let src=CGImageSourceCreateWithURL(url as CFURL,nil)!
            return CGImageSourceCreateImageAtIndex(src,0,[kCGImageSourceShouldCacheImmediately:true] as CFDictionary)!
        }
        if p.settings.idleFPS != nil {
            layer?.insertSublayer(helix,below:titles)
            helixInk.contents=load("dna.png")
            helixInk.mask=helixGuard
            helixGuard.colors=[NSColor.black.cgColor,NSColor.clear.cgColor]
            helixGuard.locations=[0.485,0.516]
            helixGuard.startPoint=CGPoint(x:0,y:0.5)
            helixGuard.endPoint=CGPoint(x:1,y:0.5)
            helix.mask=helixInk
            helix.backgroundColor=NSColor.white.cgColor
            helix.opacity=0
            layer?.insertSublayer(plain,below:poster)
            plain.opacity=1
        }
        titles.contents=load("type.png")
        keepType.contents=load("hold.png")
        mark.contents=load("seal.png")
        plain.contents=load("paper.png")
        mark.opacity=0
        layer?.insertSublayer(mark,below:p.opening)
        layer?.insertSublayer(code,below:p.opening)
        code.addSublayer(streams)
        code.opacity = 0
        code.masksToBounds = true
        installCode()
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        playback.opening.frame = bounds
        let sx = bounds.width/3840, sy = bounds.height/2160
        let scale = playback.settings.gravity == "fit" ? min(sx,sy) : max(sx,sy)
        imageRect = CGRect(x:(bounds.width-3840*scale)/2,y:(bounds.height-2160*scale)/2,width:3840*scale,height:2160*scale)
        poster.frame = imageRect
        titles.frame=CGRect(x:imageRect.minX,y:imageRect.minY,width:imageRect.width/2,height:imageRect.height)
        if playback.settings.idleFPS != nil {
            titles.frame=imageRect
            plain.frame=imageRect
            helix.frame=imageRect
            helixInk.frame=helix.bounds
            helixGuard.frame=helix.bounds
        } else {plain.frame=titles.frame}
        keepType.frame=CGRect(x:imageRect.minX,y:imageRect.minY,width:imageRect.width/2,height:imageRect.height)
        if isWallpaper {
            // Pin the portrait at the right edge even on a narrow chat window.
            let size = playback.loop.currentItem?.presentationSize ?? .zero
            let aspect = size.height > 0 ? size.width/size.height : 16.0/9.0
            let width = max(bounds.width,bounds.height*aspect), height = width/aspect
            playback.idle.frame = NSRect(x:bounds.width-width,y:(bounds.height-height)/2,width:width,height:height)
        } else { playback.idle.frame = bounds }
        code.frame = NSRect(x:bounds.width*0.06,y:0,width:bounds.width*0.30,height:bounds.height)
        if waiting {
            code.frame = CGRect(x:imageRect.minX+imageRect.width*0.056,y:imageRect.minY,width:imageRect.width*0.34,height:imageRect.height)
        }
        codeMask.frame=code.bounds
        streams.frame=code.bounds
        if waiting || isWallpaper {editor.layout(streams.bounds)}
        mark.bounds=CGRect(x:0,y:0,width:420*scale,height:420*scale)
        mark.position=CGPoint(x:imageRect.minX+285*scale,y:imageRect.minY+1113*scale)
        if waiting,let button=entry {
            let hole=button.frame.insetBy(dx:-15,dy:-9).offsetBy(dx:-code.frame.minX,dy:-code.frame.minY)
            let path=CGMutablePath()
            path.addRect(code.bounds)
            path.addRoundedRect(in:hole,cornerWidth:12,cornerHeight:12)
            clearText.fillRule = .evenOdd
            clearText.frame=code.bounds
            clearText.path=path
            streams.mask=clearText
        } else { streams.mask=nil }
        CATransaction.commit()
    }
    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        code.sublayers?.forEach { $0.contentsScale = window?.backingScaleFactor ?? 2 }
    }
    var startScore = Rhythm.handoff
    var beatTimer:Timer?
    var lastMotion = Rhythm(Rhythm.handoff,Rhythm.handoff)
    var wallStart=0.0
    let mark=CALayer()
    let streams=CALayer()
    private let editor=EditorFeed()
    let clearText=CAShapeLayer()
    weak var entry: EntryButton?
    func showWait() {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        waiting=true
        titles.opacity=1
        titles.isHidden=playback.keepLast
        if playback.keepLast {
            if playback.idleRevealed {playback.opening.mask=keepType}
            if !playback.opening.isReadyForDisplay { titles.isHidden=false }
        }
        startScore=playback.entryScoreTime
        if playback.bed.sampleBase>0 || abs(startScore-Rhythm.handoff)<0.08 { startScore=Rhythm.handoff }
        if playback.entryVideoTime>0 {startScore+=0.185}
        code.opacity=0.18
        codeMask.colors=[0,0,1,1,0,0,1,1,0,0].map {NSColor.black.withAlphaComponent(CGFloat($0)).cgColor}
        codeMask.locations=[0,0.147,0.202,0.30,0.377,0.646,0.695,0.735,0.842,1]
        code.mask=codeMask
        installCode()
        needsLayout=true
        layoutSubtreeIfNeeded()
        animate(score:playback.bed.phaseClock)
        CATransaction.commit()
        beginTicks()
    }
    func beginTicks() {
        beatTimer?.invalidate()
        let timer=Timer(timeInterval:1.0/(waiting ? 60:24),repeats:true) { [weak self] t in
            guard let self else { t.invalidate(); return }
            if self.isWallpaper && self.playback.loop.rate==0 { return }
            self.animate(score:self.isWallpaper ? self.wallStart+CACurrentMediaTime():self.playback.bed.phaseClock)
        }
        RunLoop.main.add(timer,forMode:.common)
        beatTimer=timer
    }
    func animate(score:Double) {
        let r=Rhythm(score,startScore)
        lastMotion=r
        CATransaction.begin(); CATransaction.setDisableActions(true)
        if waiting {
            if playback.keepLast && playback.idleRevealed && playback.opening.mask==nil {
                playback.opening.mask=keepType
            }
            if playback.keepLast && !playback.opening.isReadyForDisplay { titles.isHidden=false }
            mark.opacity=1
            if playback.settings.idleFPS != nil {
                helix.opacity=1-r.paperOpacity
            } else {plain.opacity=r.paperOpacity}
            angle=curve?.angle(r.score-Rhythm.handoff) ?? r.degrees
            mark.setAffineTransform(CGAffineTransform(rotationAngle:-angle*Double.pi/180))
            entry?.update(r,score:score)
        }
        streams.opacity=waiting ? r.codeOpacity:1
        editor.advance(r.displacement(1),clock:r.score)
        editor.layer.opacity=r.highlight(0)
        CATransaction.commit()
    }
    func hideWait() {
        beatTimer?.invalidate()
        waiting=false
        playback.opening.removeFromSuperlayer()
        mark.opacity=0
        plain.opacity=0
        helix.opacity=0
        titles.opacity=0
        code.opacity=0
        code.mask=nil
        needsLayout=true
    }
    func becomeWallpaper(opacity: Double) {
        hideWait()
        isWallpaper=true
        needsLayout=true
        playback.idle.opacity=Float(opacity)
        code.opacity=0.12
        wallStart=lastMotion.score-CACurrentMediaTime()
        installCode()
        beginTicks()
    }
    deinit {beatTimer?.invalidate()}
    private func installCode() {
        if editor.layer.superlayer == nil {streams.addSublayer(editor.layer)}
    }
}

final class Stage: NSView {
    let wallpaper: Wallpaper
    let skip: NSButton, enter: NSButton
    let message = label("",size:13)
    init(_ frame:NSRect, _ p:Playback, _ settings:Settings, target:AnyObject) {
        wallpaper = Wallpaper(p)
        skip = button("跳过",target:target,action:#selector(Launcher.skip))
        enter = EntryButton(title:"进入",target:target,action:#selector(Launcher.enter))
        super.init(frame:frame)
        wantsLayer = true
        appearance = NSAppearance(named:.aqua)
        layer?.backgroundColor = paper.cgColor
        for v in [wallpaper,message,skip,enter] as [NSView] { addSubview(v) }
        skip.alphaValue = 0.68
        skip.controlSize = .small
        enter.controlSize = .large
        enter.isBordered = false
        wallpaper.entry=enter as? EntryButton
        enter.setAccessibilityLabel("进入 ENTER")
        enter.isHidden = true
        message.textColor = .systemRed
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layout() {
        super.layout()
        let w = bounds.width, h = bounds.height
        wallpaper.frame = bounds
        let sw = min(w,h*16/9), sh = sw*9/16
        skip.frame = CGRect(x:w-104,y:max(24,(h-sh)/2+sh*0.07),width:72,height:32)
        let f=max(0.76,min(1.32,sw/1680))
        enter.frame=CGRect(x:max(14,(w-sw)/2+sw*0.308-71*f),y:(h-sh)/2+sh*0.247-23*f,width:142*f,height:46*f)
        message.frame = CGRect(x:32,y:16,width:w-64,height:24)
        message.alignment = .center
    }
    func ready() {
        skip.isHidden = true
        enter.isHidden = false
        wallpaper.showWait()
        layoutSubtreeIfNeeded()
    }
    func transitioning(_ value: Bool) {
        enter.isHidden = value
        if value { wallpaper.hideWait() } else { wallpaper.showWait() }
        message.stringValue = ""
    }
}

// Local controls only. No real messages, logins or web content.
final class Demo: NSView {
    let sidebar = NSView()
    let title = label("方舟  /  本地交互测试",size:17)
    let badge = label("PREVIEW    04",size:11,mono:true)
    let hint = label("下方可试输入，内容只在本窗口显示。",size:15)
    let result = label("动态底层已启用",size:17)
    let input = NSTextField()
    let chat = NSButton(title:"对话",target:nil,action:nil)
    let work = NSButton(title:"Work",target:nil,action:nil)
    let submit = NSButton(title:"显示",target:nil,action:nil)
    override init(frame:NSRect) {
        super.init(frame:frame)
        appearance = NSAppearance(named:.aqua)
        wantsLayer = true
        sidebar.wantsLayer = true
        sidebar.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.46).cgColor
        badge.textColor = accent
        [sidebar,title,hint,badge,result,input,submit].forEach { addSubview($0) }
        for b in [chat,work] {
            sidebar.addSubview(b)
            b.target = self
            b.action = #selector(selectPage(_:))
        }
        input.placeholderString = "本地试输入"
        input.bezelStyle = .roundedBezel
        input.controlSize = .large
        input.target = self
        input.action = #selector(showInput)
        submit.target = self
        submit.action = #selector(showInput)
        submit.bezelColor = accent
        submit.controlSize = .large
        result.lineBreakMode = .byTruncatingTail
    }
    required init?(coder:NSCoder) { fatalError() }
    @objc func selectPage(_ sender:NSButton) { title.stringValue = "方舟  /  " + sender.title; title.sizeToFit() }
    @objc func showInput() { result.stringValue = input.stringValue; input.stringValue = "" }
    override func layout() {
        super.layout()
        let w = bounds.width,h = bounds.height,s = min(244,max(112,w*0.20)), x = s+28
        sidebar.frame = CGRect(x:0,y:0,width:s,height:h)
        chat.frame = CGRect(x:12,y:h-72,width:s-24,height:32)
        work.frame = CGRect(x:12,y:h-114,width:s-24,height:32)
        title.setFrameOrigin(NSPoint(x:x,y:h-60))
        badge.setFrameOrigin(NSPoint(x:x,y:h-120))
        result.frame = CGRect(x:x,y:h-158,width:w-x-24,height:26)
        hint.setFrameOrigin(NSPoint(x:x,y:96))
        input.frame = CGRect(x:x,y:39,width:w-x-120,height:42)
        submit.frame = CGRect(x:w-108,y:38,width:90,height:44)
    }
}
