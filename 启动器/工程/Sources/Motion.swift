import AppKit
import AVFoundation

// Only the movie window may rise. No global overlay level or key-window loop.
enum Cover {
    static let movieLevel=NSWindow.Level(rawValue:NSWindow.Level.modalPanel.rawValue+1)
    static func protect(front:pid_t?,owner:pid_t,client:pid_t?,playing:Bool,phase:Flow.Phase)->Bool {
        guard let front,playing,phase != .live else{return false}
        return front==owner || front==client
    }
    static func apply(_ protect:Bool,to window:NSWindow,hiddenTest:Bool){
        if !protect {
            if window.isVisible {window.orderOut(nil)}
            if window.level != .normal {window.level = .normal}
        } else {
            if window.level != movieLevel {window.level=movieLevel}
            if !hiddenTest && !window.isVisible {window.orderFrontRegardless()}
        }
    }
}

struct Morph {
    static let duration=1.32
    static func smooth(_ value:Double)->Double {
        let x=max(0,min(1,value))
        return max(0,min(1,x*x*x*(10+x*(-15+6*x))))
    }
    static func blend(_ a:CGRect,_ b:CGRect,_ x:Double)->CGRect {
        if x<=0{return a}
        if x>=1{return b}
        return CGRect(x:a.minX+(b.minX-a.minX)*x,y:a.minY+(b.minY-a.minY)*x,
                      width:a.width+(b.width-a.width)*x,height:a.height+(b.height-a.height)*x)
    }
    static func portrait(_ s:CGSize)->CGRect {
        let h=min(s.height*1.05,s.width*0.80),w=h*16/9
        return CGRect(x:s.width-w,y:(s.height-h)/2,width:w,height:h)
    }
    var origin:CGRect
    var target:CGRect
    var start:Double=0
    var end=duration
    func frame(_ elapsed:Double)->CGRect {
        Self.blend(origin,target,Self.smooth((elapsed-start)/(end-start)))
    }
    mutating func retarget(_ next:CGRect,at t:Double) {
        guard next != target else{return}
        origin=frame(t);target=next;start=t;end=max(end,t+0.28)
    }
}

// CADisplayLink for visible windows. Hidden tests use the same stepping code on a timer.
final class Flight:NSObject {
    weak var owner:Launcher?
    var path:Morph
    var link:CADisplayLink?
    var clock:Timer?
    var then=CACurrentMediaTime()
    var elapsed=0.0, checkAt=0.0, missing=0.0
    var steps=0
    var progress=0.0
    var primed=false
    var targetID:Int
    var paused=false
    init(_ app:Launcher,_ target:CGRect){
        owner=app
        path=Morph(origin:app.surface.frame,target:target)
        targetID=app.lastTarget?.number ?? 0
        super.init()
    }
    func start(){
        guard let app=owner else{return}
        let w=app.surface!
        w.isOpaque=false
        w.backgroundColor = .clear
        w.animationBehavior = .none
        w.hasShadow=false
        app.stage.layer?.masksToBounds=true
        app.stage.layer?.cornerCurve = .continuous
        if (!app.test || app.bridge),let screen=w.screen ?? NSScreen.main {
            let dl=screen.displayLink(target:self,selector:#selector(step))
            link=dl;dl.add(to:.main,forMode:.common)
        } else {
            let t=Timer(timeInterval:1.0/60,repeats:true){[weak self] _ in self?.step()}
            clock=t;RunLoop.main.add(t,forMode:.common)
        }
        then=CACurrentMediaTime()
    }
    func stop(){link?.invalidate();link=nil;clock?.invalidate();clock=nil}
    @objc func step(){
        guard let a=owner,a.flight===self,a.session.playing,a.flow.phase == .entering,let win=a.surface else {stop();return}
        let now=CACurrentMediaTime(),dt=min(0.065,now-then)
        then=now
        if !a.test {
            guard a.coverAllowed else {
                if !paused {a.updateCover();paused=true}
                return
            }
            if paused {paused=false;a.updateCover();checkAt=0}
            guard let client=a.client else{return}
            if now>=checkAt || elapsed+dt>=path.end {
                guard let candidate=Windows.locate(client) else {
                    missing+=dt
                    if missing>0.45 {stop();a.act(.arrived)}
                    return
                }
                missing=0;checkAt=now+0.045
                if targetID != candidate.number || candidate.rect != path.target {
                    targetID=candidate.number
                    path.retarget(candidate.rect,at:elapsed)
                    a.wall.reset()
                }
            }
        }
        elapsed=min(path.end,elapsed+dt)
        steps+=1
        let f=path.frame(elapsed)
        progress=max(progress,elapsed/path.end)
        let u=progress
        let ease=Morph.smooth(u)
        let actual=a.real && (!a.test || a.bridge)
        let blend = u>=1 ? 1:Morph.smooth((u-0.56)/0.44)
        change {
            win.setFrame(f,display:false)
            a.stage.layoutSubtreeIfNeeded()
            a.stage.layer?.cornerRadius=radius*ease
            if actual {
                let bounds=a.stage.wallpaper.bounds
                // Use the same crop as the HEVC portrait near the end of the flight.
                a.playback.idle.frame=Morph.blend(bounds,Morph.portrait(bounds.size),Morph.smooth((u-0.07)/0.68))
                win.alphaValue=1-blend
            }
        }
        if actual && !a.legacy && !a.wall.blocked && !a.ambiguous {
            if !primed {
                primed=true
                if a.bridge {a.wall.align(path.target)}
                a.wall.prime(from:a.playback.loop)
            }
            // The panel is ordered immediately above ChatGPT but below the movie.
            if !a.test,u>=0.32,let client=a.client {a.wall.tick(client)}
        }
        if elapsed>=path.end {
            stop()
            if a.bridge {
                let delta=abs(a.playback.loop.currentTime().seconds-a.wall.art.player.currentTime().seconds)
                let phase=min(delta,abs(delta-720/121.0))
                Smoke.log("alpha ready=\(a.wall.art.video.isReadyForDisplay) phase difference seconds=\(phase) radius=\(a.wall.art.layer?.cornerRadius ?? -1)")
                Smoke.log("flight seconds=\(elapsed) steps=\(steps) rect=\(win.frame) radius=\(a.stage.layer?.cornerRadius ?? -1) alpha=\(win.alphaValue)")
                guard win.frame==path.target,win.alphaValue==0,a.stage.layer?.cornerRadius==radius,
                      a.wall.panel.frame==path.target,a.wall.art.layer?.cornerRadius==radius,
                      win.level==Cover.movieLevel,!win.isVisible,!a.wall.panel.isVisible,
                      a.wall.art.video.isReadyForDisplay else {Smoke.finish(false,"flight endpoint")}
                Smoke.log("OK flight endpoint, alpha video ready, protected at final frame")
            }
            a.act(.arrived)
        }
    }
}

extension Launcher {
    var coverAllowed:Bool {
        let front=NSWorkspace.shared.frontmostApplication
        let candidate=client?.processIdentifier ?? session.pid ?? (front?.bundleIdentifier==settings.clientID ? front?.processIdentifier:nil)
        return Cover.protect(front:front?.processIdentifier,owner:getpid(),client:candidate,playing:session.playing && !suspended,phase:flow.phase)
    }
    func updateCover(front:pid_t?=nil){
        guard !test,!probe,let w=surface,session.playing else{return}
        let yes=front.map {Cover.protect(front:$0,owner:getpid(),client:client?.processIdentifier ?? session.pid,playing:!suspended,phase:flow.phase)} ?? coverAllowed
        if !yes {wall.hide("leave movie")}
        Cover.apply(yes,to:w,hiddenTest:false)
    }
}
