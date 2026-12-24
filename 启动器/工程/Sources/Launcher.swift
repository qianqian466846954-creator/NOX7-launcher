import AppKit
import AVFoundation

final class Launcher: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var flow = Flow()
    var flight:Flight?
    var surface: Surface!
    var stage: Stage!
    var playback: Playback!
    var settings: Settings!
    var host: NSWindow?
    var demo: Demo?
    let boot=CACurrentMediaTime()
    let bridge=CommandLine.arguments.contains("--self-test") && CommandLine.arguments.contains("--bridge-check")
    let probe=CommandLine.arguments.contains("--agent-check")
    let watch=CommandLine.arguments.contains("--watch")
    var session=Session()
    var tray:NSStatusItem?
    var stateItem=NSMenuItem(title:"方舟 06",action:nil,keyEquivalent:"")
    var observers=[NSObjectProtocol]()
    var timer:Timer?
    lazy var wall=Wall()
    var nextScan=0.0
    var legacy=false,ambiguous=false,suspended=false
    var client: NSRunningApplication?
    var screen: NSScreen { NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main! }
    let test = CommandLine.arguments.contains("--self-test")
    let real = Bundle.main.object(forInfoDictionaryKey:"ArkClient") as? Bool == true
    var runTest: Smoke?
    var frameBeforeEntry: NSRect = .zero
    var externalToken = UUID()
    func applicationDidFinishLaunching(_ notification: Notification) {
        do {
            settings = try Settings.read()
            guard settings.clientID=="com.openai.codex" else{throw Issue("当前客户端标识不匹配")}
            if test {
                if bridge {runBridge();return}
                runTest=Smoke(self)
                guard session.handle(.appeared(701)) == .start else{Smoke.finish(false,"cold event")}
                try prepare()
                runTest?.start()
            } else {
                installMenu()
                installAgent()
                if probe {
                    DispatchQueue.main.asyncAfter(deadline:.now()+1.4){ [self] in
                        print("agent",tray?.button?.title ?? "?",tray?.isVisible == true,"items",tray?.menu?.items.count ?? 0,"live02",legacy,"bound",session.pid != nil,"movie",session.playing,"panel",wall.panel.isVisible,"front",NSApp.isActive)
                        fflush(stdout);quit()
                    }
                } else if !watch {manual()}
            }
        } catch { fail(error.localizedDescription) }
    }
    func installMenu() {
        let menu = NSMenu()
        let item = NSMenuItem()
        menu.addItem(item)
        item.submenu = NSMenu()
        item.submenu?.addItem(withTitle:"退出方舟",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        let edit = NSMenuItem()
        menu.addItem(edit)
        edit.submenu = NSMenu(title:"编辑")
        for (name,action,key) in [("剪切","cut:","x"),("复制","copy:","c"),("粘贴","paste:","v"),("全选","selectAll:","a")] {
            edit.submenu?.addItem(withTitle:name,action:NSSelectorFromString(action),keyEquivalent:key)
        }
        NSApp.mainMenu = menu
    }
    func prepare() throws {
        flow = Flow()
        for name in ["type.png","seal.png","paper.png","hold.png"] + (settings.idleFPS==nil ? []:["dna.png"]) {
            let url=Settings.directory.appendingPathComponent(name)
            guard let src=CGImageSourceCreateWithURL(url as CFURL,nil),CGImageSourceCreateImageAtIndex(src,0,nil) != nil else {throw Issue("等待图层不可读 "+name)}
        }
        let phase=Settings.directory.appendingPathComponent("seal-phase.json")
        if settings.idleFPS != nil || FileManager.default.fileExists(atPath:phase.path) { _=try SealMap.read(phase) }
        playback = try Playback(settings,muted:test)
        let rect = test ? NSRect(x:0,y:0,width:960,height:540) : screen.frame
        surface = Surface(contentRect:rect,styleMask:.borderless,backing:.buffered,defer:false)
        surface.backgroundColor = paper
        surface.isReleasedWhenClosed = false
        surface.hasShadow = false
        surface.isRestorable = false
        stage = Stage(NSRect(origin:.zero,size:rect.size),playback,settings,target:self)
        surface.contentView = stage
        stage.layoutSubtreeIfNeeded()
        playback.welcomeTick = { [weak button=stage.enter as? EntryButton] t,origin in
            button?.welcomeFrame(t,origin:origin)
        }
        playback.send = { [weak self] event in self?.act(event) }
        playback.fail = { [weak self] message in self?.fail(message) }
    }
    func fail(_ message:String) {
        if test { Smoke.finish(false,message) }
        playback?.stop()
        surface?.orderOut(nil)
        NSApp.presentationOptions = []
        let alert = NSAlert()
        alert.messageText = "方舟无法继续播放"
        alert.informativeText = message
        alert.runModal()
        cancel()
        if settings==nil {NSApp.terminate(nil)}
    }
    @objc func skip() { act(.skip) }
    @objc func enter() {
        guard let p=playback, p.afterSkip==nil else{return}
        let early = flow.phase == .opening
        if early || (p.resolvingSkip && (stage.enter as? EntryButton)?.motion.welcome==true) {
            guard let button=stage?.enter as? EntryButton,!button.isHidden,button.motion.welcome else{return}
            // Use the existing phase-aligned skip and finish the on-air phrase.
            // Keep the film up until the decoded idle frame has dissolved in.
            p.afterSkip = { [weak self,weak p] in
                guard let self,let p,self.playback===p,self.flow.phase == .waiting else{return}
                self.act(.enter)
            }
            if early { act(.skip) }
        } else { act(.enter) }
    }
    func act(_ event:Flow.Event) {
        guard session.playing,playback != nil else{return}
        let actions = flow.accept(event)
        for action in actions {
            switch action {
            case .stopOnce: playback.leaveOpening()
            case .music: playback.startMusic()
            case .showIdle:
                status("等待点击 ENTER")
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                playback.startIdle(skipped:event == .skip)
                stage.ready()
                CATransaction.commit()
            case .handoff:
                status("正在连接 ChatGPT")
                stage.transitioning(true)
                frameBeforeEntry = surface.frame
                if bridge { return }
                if real && !test { requestClient() } else { requestDemo() }
            case .restore:
                updateCover()
                status("窗口未就绪 · 可重试")
                surface.ignoresMouseEvents = false
                stage.transitioning(false)
                stage.message.stringValue = "窗口未就绪。请确认已打开 ChatGPT 主窗口，再点 ENTER 重试，或按 Esc 返回。"
            case .finish:
                flight?.stop();flight=nil
                playback.bed.stop()
                if real && (!test || bridge) { finishClient() } else { finishDemo() }
            }
        }
        runTest?.observe(event)
    }
    private func shrink(_ target:NSRect) {
        guard flight==nil else{return}
        if !test { NSApp.presentationOptions=[];updateCover() }
        playback.finishAudio()
        flight=Flight(self,target)
        flight?.start()
    }
    private func requestDemo() {
        let target = Windows.demoFrame(test ? frameBeforeEntry : (surface.screen ?? screen).visibleFrame)
        let mask: NSWindow.StyleMask = [.titled,.resizable,.closable,.miniaturizable]
        let w = NSWindow(contentRect:NSWindow.contentRect(forFrameRect:target,styleMask:mask),styleMask:mask,backing:.buffered,defer:false)
        w.setFrame(target,display:false)
        w.title = "方舟  ·  独立测试窗口"
        w.minSize = NSSize(width:560,height:390)
        w.isReleasedWhenClosed = false
        w.isRestorable = false
        w.delegate = self
        w.backgroundColor = paper
        host = w
        surface.level = .normal
        shrink(w.frame)
    }
    private func finishDemo() {
        guard let host,let root = host.contentView else { return }
        let wall = stage.wallpaper
        wall.removeFromSuperview()
        wall.frame = root.bounds
        wall.autoresizingMask = [.width,.height]
        root.addSubview(wall)
        wall.becomeWallpaper(opacity:settings.wallOpacity)
        let ui = Demo(frame:root.bounds)
        ui.autoresizingMask = [.width,.height]
        root.addSubview(ui)
        demo = ui
        root.layoutSubtreeIfNeeded()
        if !test {
            host.makeKeyAndOrderFront(nil)
            host.makeFirstResponder(ui.input)
            surface.orderOut(nil)
        } else { runTest?.inspect() }
    }
    private func requestClient() {
        guard !ambiguous else{act(.retry);return}
        let id = settings.clientID
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier:id) else { act(.retry); return }
        let token = UUID()
        externalToken = token
        opened=false;lastTarget=nil;stableSamples=0
        let config = NSWorkspace.OpenConfiguration()
        config.activates = true
        config.createsNewApplicationInstance = false
        surface.ignoresMouseEvents = false
        updateCover()
        surface.hidesOnDeactivate = false
        NSWorkspace.shared.openApplication(at:url,configuration:config) { [weak self] app,_ in
            DispatchQueue.main.async {
                guard let self, self.externalToken == token, self.flow.phase == .entering else { return }
                guard let app,app.bundleIdentifier == id else { self.act(.retry); return }
                self.opened=true
                self.client = app
                _=self.session.handle(.appeared(app.processIdentifier))
                self.awaitWindow(180,token)
            }
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+8) { [weak self] in
            guard let self, self.externalToken == token, !self.opened, self.flow.phase == .entering else { return }
            self.externalToken = UUID()
            self.act(.retry)
        }
    }
    var opened=false
    var lastTarget: Candidate?
    var stableSamples = 0
    func sample(_ target:Candidate?) ->Bool {
        guard session.playing,flow.phase == .entering else{return false}
        if let target, lastTarget?.number == target.number, lastTarget?.rect == target.rect {
            stableSamples += 1
            if stableSamples >= 2 {shrink(target.rect);return true}
        } else {stableSamples=0}
        lastTarget=target
        return false
    }
    private func awaitWindow(_ attempts:Int,_ token:UUID) {
        guard externalToken==token,flow.phase == .entering,let client,!client.isTerminated else{return}
        if !coverAllowed {
            updateCover()
            DispatchQueue.main.asyncAfter(deadline:.now()+0.15){[weak self] in self?.awaitWindow(attempts,token)}
            return
        }
        if sample(Windows.locate(client)) {return}
        if attempts==0 {
            act(.retry)
            updateCover()
            return
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+0.06) { [weak self] in self?.awaitWindow(attempts-1,token) }
    }
    private func finishClient() {
        surface.orderOut(nil)
        surface.level = .normal
        playback.loop.pause()
        _=session.handle(.finish)
        let token=externalToken
        func releaseWhenQuiet() {
            guard externalToken==token else{return}
            if playback.once[0].isPlaying {
                DispatchQueue.main.asyncAfter(deadline:.now()+0.06){[weak self] in
                    if self?.externalToken==token {releaseWhenQuiet()}
                }
            } else { releaseMovie() }
        }
        releaseWhenQuiet()
        poll()
    }
    func applicationDidResignActive(_ notification:Notification) {
        DispatchQueue.main.async { [weak self] in self?.updateCover() }
    }
    func applicationDidChangeScreenParameters(_ notification: Notification) {
        guard !test, let surface else { return }
        if flow.phase == .opening || flow.phase == .waiting { surface.setFrame((surface.screen ?? screen).frame,display:true) }
        wall.reset()
    }
    func windowDidChangeOcclusionState(_ n: Notification) {
        guard !test, flow.phase == .live, let host else { return }
        if host.occlusionState.contains(.visible) { playback.loop.play() } else { playback.loop.pause() }
    }
    func windowWillClose(_ n:Notification) { if !test { NSApp.terminate(nil) } }
    func applicationWillTerminate(_ n:Notification) {
        timer?.invalidate()
        for o in observers {NSWorkspace.shared.notificationCenter.removeObserver(o)}
        wall.reset()
        releaseMovie()
    }
}
