import AppKit
import AVFoundation

// The same app binary, with no activation, windows ordered on screen, or audible output.
final class Smoke {
    unowned let app: Launcher
    static let report = FileManager.default.temporaryDirectory
        .appendingPathComponent("\(Bundle.main.bundleIdentifier ?? "unknown").log")
    static var lines = [String]()
    static func log(_ line:String) {
        lines.append(line)
        try? (lines.joined(separator:"\n")+"\n").write(to:report,atomically:true,encoding:.utf8)
        print(line)
    }
    static func finish(_ ok: Bool,_ line:String) -> Never {
        log((ok ? "PASS " : "FAIL ") + line)
        exit(ok ? 0 : 1)
    }
    let line = CommandLine.arguments.contains("--skip-line")
    let last = CommandLine.arguments.contains("--skip-last")
    var trace:Trace?
    var natural = false
    var observedWait = false
    var started = Date()
    init(_ app:Launcher) { self.app = app }
    func check(_ ok:Bool,_ line:String) {
        guard ok else { Self.finish(false,line) }
        Self.log("OK " + line)
    }
    let landingCheck=CommandLine.arguments.contains("--welcome-check")
    func checkLanding() {
        let p=app.playback!, s=app.stage!, b=s.enter as! EntryButton
        let immediate=CommandLine.arguments.contains("--welcome-enter")
        let skip=CommandLine.arguments.contains("--welcome-skip")
        let original=p.welcomeTick!
        var seen=false,complete=false,clicked=false
        var last=0.0
        p.welcomeTick={ [weak self] time,origin in
            guard let self else{return}
            original(time,origin)
            if !seen {
                seen=true
                let t=p.film.currentTime().seconds
                self.check(!b.isHidden && b.motion.outline>0 && b.motion.letters>0 && b.motion.inverse==0 && abs(origin-61.0/30)<1e-6 && abs(t-18.2)<0.034,"F546 start player=\(t) stroke=\(b.motion.outline) letters=\(b.motion.letters)")
            }
        }
        let timer=Timer(timeInterval:1.0/120,repeats:true){ [self] timer in
            guard let epoch=p.epoch else{return}
            let t=CMTimeSubtract(CMClockGetTime(CMClockGetHostTimeClock()),epoch).seconds
            if t>30 {Self.finish(false,"welcome timeout")}
            if t<18.15 && !b.isHidden {Self.finish(false,"early appearance")}
            if !seen {return}
            if b.motion.outline<last {Self.finish(false,"button restarted")}
            last=b.motion.outline
            if !clicked && t>=18.45 && (immediate || skip) {
                clicked=true
                check(app.flow.phase == .opening && !b.isHidden && b.motion.inverse==0 && s.hitTest(NSPoint(x:b.frame.midX,y:b.frame.midY))===b,"interactive during outline")
                if immediate { b.performClick(nil); app.enter() } else { s.skip.performClick(nil) }
                check(app.flow.phase == .waiting && p.musicStarts==1 && p.voiceLimit==912000,"phase-preserving skip with active VO")
            }
            if immediate && app.flow.phase == .entering {
                timer.invalidate()
                check(p.idleRevealed && !p.resolvingSkip && p.musicStarts==1 && p.loop.rate>0,"early entry after decode + dissolve")
                return
            }
            if !complete && b.motion.inverse==1 {
                complete=true
                check(b.motion.outline==1 && b.motion.letters==5 && t<20,"inversion finished host=\(t)")
            }
            if t>(skip ? 20.3 : 25.55) {
                timer.invalidate()
                check(complete && !b.isHidden && b.motion.inverse==1 && app.flow.phase == .waiting && p.idleRevealed && p.musicStarts==1 && p.bed.isPlaying && p.audioStarts==1 && p.once[0].currentFrame==912000,"wait retains completed button and one score")
                b.performClick(nil)
            }
        }
        RunLoop.main.add(timer,forMode:.common)
        app.playback.play()
        DispatchQueue.main.asyncAfter(deadline:.now()+35) { Self.finish(false,"welcome check timeout") }
    }

    func start() {
        Self.log("Begin \(Date())  \(Bundle.main.bundleIdentifier ?? "-")")
        check(!NSApp.isActive && !app.surface.isVisible && NSApp.activationPolicy() == .prohibited,"background only")
        check(app.playback.bed.volume == 0 && app.playback.once.allSatisfy{$0.volume == 0},"mute")
        check(app.session.playing && app.session.generation==1,"cold PID starts one session")
        check(app.session.handle(.appeared(701)) == .none && app.session.handle(.manual) == .none,"duplicate open and focus ignored")
        check(!app.wall.panel.isVisible && app.wall.art.player.rate==0,"overlay disabled during film")
        check(app.settings.cue == 485.0/30,"F485 @ 30")
        check(!app.stage.skip.isHidden && app.stage.enter.isHidden,"opening controls")
        check(app.playback.film.isMuted && app.playback.loop.isMuted, "both embedded audio tracks disabled")
        if landingCheck { checkLanding();return }
        check(app.playback.bed.pickup?.frameLength == 380826 && app.playback.bed.body.frameLength == 1523306,"PCM pickup 380826, loop [380826,1904132)")
        check(app.playback.once.map{$0.url!.lastPathComponent} == ["03_VO.wav","01_SFX.wav"], "isolated original VO and SFX")
        trace = Trace(app,natural ? "natural" : last ? "late" : line ? "phrase" : "early")
        trace?.start()
        app.playback.play()
        DispatchQueue.main.asyncAfter(deadline:.now()+(last ? 17.1 : line ? 1.55 : 0.65)) {
            self.app.stage.skip.performClick(nil)
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+105) { Self.finish(false,"timeout phase \(self.app.flow.phase)") }
    }
    func observe(_ event:Flow.Event) {
        if landingCheck {return}
        if event == .cue, natural, !Self.lines.contains(where: { $0.hasPrefix("observed cue") }) { Self.log("observed cue \(app.playback.cueObserved ?? -1)") }
        if event == .skip || event == .end {
            guard !observedWait else { return }
            observedWait = true
            let elapsed = Date().timeIntervalSince(started)
            let p = app.playback!
            check(p.startSample == 0 && p.audioStarts == 1, "one F0 start, sample zero")
            check(p.film.isMuted && p.loop.isMuted, "video player mute retained through skip or EOF")
            check(p.scheduledOffset == 776000 && p.bed.reservations == 1, "one host-clock reservation at F485 / 776000 audio frames")
            check(p.bed.immediateStarts == (natural || last ? 0 : 1),"only early skip replaces the unplayed reservation")
            if natural {
                check(event == .end && abs(elapsed-app.settings.duration)<2,"real EOF after \(elapsed) s")
                check(abs((p.cueObserved ?? 0)-app.settings.cue) < 0.10,"video observer within 100 ms of scheduled music cue")
                check(abs(p.bed.currentTime - (app.settings.duration-app.settings.cue)) < 0.16,"music continues at EOF, position \(p.bed.currentTime)")
            } else { check(event == .skip,"skip button") }
            check(app.flow.phase == .waiting && app.stage.skip.isHidden && !app.stage.enter.isHidden,"waiting controls")
            if line || last {
                check(p.voiceLimit == (last ? 912000 : 143040) && p.once[0].isPlaying, "skip preserves active phrase at \(p.once[0].currentTime) s")
                if last { check(abs((p.cueObserved ?? 0)-app.settings.cue) < 0.1,"late skip preserves existing score") }
            } else if !natural { check(!p.once[0].isPlaying,"skip outside speech stops one-shot") }
            Self.log("idle entry video=\(p.entryVideoTime) score=\(p.entryScoreTime) PCM base=\(p.bed.sampleBase)")
            check(p.bed.sampleBase == (natural || last ? 0 : app.settings.phase), "correct early and late skip phase")
            check(!p.once[1].isPlaying, "SFX stopped")
            trace?.tick()
            if natural || (!line && !last) {
                DispatchQueue.main.asyncAfter(deadline:.now()+0.75) { self.trace?.image("wait") }
                if natural {
                    DispatchQueue.main.asyncAfter(deadline:.now()+2.74) { self.trace?.image("blink") }
                    DispatchQueue.main.asyncAfter(deadline:.now()+32.5) { self.trace?.image("loop") }
                }
            }
            check(app.session.handle(.appeared(natural ? 702:701)) == .none && app.session.handle(.manual) == .none,"duplicate ignored during wait")
            check(p.musicStarts == 1 && p.bed.isPlaying,"one music start")
            DispatchQueue.main.asyncAfter(deadline:.now()+(natural ? 39.0 : (line || last ? 0.29 : 7.3))) {
                self.check(self.app.flow.phase == .waiting && self.app.host == nil && self.app.client == nil,"no automatic entry")
                self.check(p.loop.rate > 0 && p.loop.isMuted,"muted picture loop")
                let stage = self.app.stage!
                self.check(stage.wallpaper.waiting && stage.wallpaper.titles.contents != nil && stage.wallpaper.code.opacity > 0 && !stage.enter.isHidden, "welcome + code + enter visible")
                let center = NSPoint(x:stage.enter.frame.midX,y:stage.enter.frame.midY)
                self.check(stage.hitTest(center) === stage.enter,"enter hit testing")
                Self.log("idle ready in \(p.revealDelay) s")
                if self.natural {
                    self.check(p.once.allSatisfy{$0.currentFrame == self.app.settings.voiceWindows.last![1]}, "all VO/SFX frames consumed exactly once")
                    self.check(!p.once[0].isPlaying && p.audioStarts == 1 && p.musicStarts == 1, "no voice replay after crossing score loop")
                    self.check(p.bed.elapsed > p.bed.duration,"score passed repeat boundary, elapsed \(p.bed.elapsed) s")
                    Self.log("looped position \(p.bed.currentTime) s, picture loops \(p.looper.loopCount)")
                    self.check(p.looper.loopCount >= 1 && p.musicStarts == 1 && p.bed.isPlaying,"video and audio cross loop seam without replaying VO")
                }
                self.check(p.idle.isReadyForDisplay && p.idleRevealed,"waiting layer ready offscreen")
                if self.last {
                    let lag = p.settings.phaseError(p.bed.phaseClock,p.loop.currentTime().seconds)
                    Self.log("Late skip after reveal: phase error \(lag*1000) ms")
                    self.check(abs(lag)<0.09,"late skip aligned without restarting score")
                }
                self.trace?.end()
                self.app.stage.enter.performClick(nil)
            }
        }
    }
    func inspect() {
        guard let host = app.host,let demo = app.demo,let root = host.contentView else { Self.finish(false,"no demo") }
        check(!host.isVisible && !app.surface.isVisible && !NSApp.isActive,"neither window was presented")
        check(app.flow.phase == .live && !app.playback.bed.isPlaying && app.client == nil,"enter via NSButton and stop music")
        check(root.subviews.first === app.stage.wallpaper && root.subviews.last === demo,"wallpaper below UI")
        check(app.stage.wallpaper.hitTest(.zero) == nil && !app.stage.wallpaper.acceptsFirstResponder,"no background input")
        check(host.frame == Windows.demoFrame(app.frameBeforeEntry),"target frame")
        host.setContentSize(NSSize(width:724,height:432))
        root.layoutSubtreeIfNeeded()
        check(root.bounds == app.stage.wallpaper.frame && root.bounds == demo.frame,"resize follows host")
        let mid = demo.submit.convert(NSPoint(x:demo.submit.bounds.midX,y:demo.submit.bounds.midY),to:root)
        check(root.hitTest(mid) === demo.submit,"native button receives hit")
        demo.work.performClick(nil)
        check(demo.title.stringValue.hasSuffix("Work"),"sidebar Work")
        demo.input.stringValue = "Local 77"
        demo.submit.performClick(nil)
        check(demo.result.stringValue == "Local 77" && demo.input.stringValue.isEmpty,"input action")
        let w=app.wall
        w.align(host.frame)
        check(w.panel.frame==host.frame && w.art.bounds.size==host.frame.size && w.panel.ignoresMouseEvents && w.art.hitTest(.zero)==nil && !w.panel.canBecomeKey && w.panel.level == .normal,"overlay geometry + nonactivating click-through")
        check(w.art.player.isMuted && FileManager.default.fileExists(atPath:Art.url.path),"embedded alpha movie")
        w.art.playing(true)
        _=app.session.handle(.finish)
        check(app.session.handle(.appeared(natural ? 702:701)) == .none && !app.session.playing,"focus after ENTER does not replay")
        w.art.playing(false)
        if landingCheck {
            check(app.playback.musicStarts==1 && app.playback.once[0].currentFrame==912000 && !NSApp.isActive && !app.surface.isVisible,"one score, last phrase and silent focus")
            Self.finish(true,"welcome and handoff")
        }
        if line || last {
            let p = app.playback!
            check((p.once[0].isPlaying || p.once[0].currentFrame == (last ? 912000 : 143040)) && p.audioStarts == 1, "enter does not cut or replay phrase")
            DispatchQueue.main.asyncAfter(deadline:.now()+2.4) {
                self.check(!p.once[0].isPlaying && p.audioStarts == 1 && p.musicStarts == 1,"phrase finished, no following phrase")
                self.check(p.once[0].currentFrame == (self.last ? 912000 : 143040), "exact phrase boundary frame \(p.once[0].currentFrame)")
                p.stop()
                Self.finish(true,"skip during speech")
            }
            return
        }
        app.playback.stop()
        if natural {
            app.wall.art.playing(true)
            DispatchQueue.main.asyncAfter(deadline:.now()+6.65) {
                self.check(self.app.wall.art.looper.loopCount>0 && self.app.wall.art.player.isMuted,"actual silent overlay loop after ENTER")
                self.app.wall.art.playing(false)
                self.check(!NSApp.isActive && !self.app.wall.panel.isVisible && !self.app.surface.isVisible,"hidden through completion")
                Self.finish(true,"silent entry point smoke")
            }
            return
        }
        check(app.session.handle(.ended(701)) == .none && app.session.handle(.appeared(702)) == .start && app.session.generation==2,"close and reopen new PID")
        app.releaseMovie()
        natural = true
        observedWait = false
        app.host?.delegate = nil
        app.host = nil
        app.demo = nil
        do { try app.prepare() } catch { Self.finish(false,error.localizedDescription) }
        started = Date()
        trace = Trace(app,natural ? "natural" : last ? "late" : line ? "phrase" : "early")
        trace?.start()
        app.playback.play()
    }
}
