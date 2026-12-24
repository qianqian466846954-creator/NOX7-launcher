import AppKit
import AVFoundation

final class Playback {
    let settings:Settings
    private var lock:Timer?
    private var handoff:DispatchSourceTimer?
    private var idleScheduled = false
    private(set) var idleRevealed = false
    private(set) var entryVideoTime = 0.0
    private(set) var entryScoreTime = 0.0
    private(set) var epoch:CMTime?
    private(set) var revealDelay = 0.0
    private var waitingAt = 0.0
    let film: AVPlayer
    let loop = AVQueuePlayer()
    let looper: AVPlayerLooper
    let opening: AVPlayerLayer, idle: AVPlayerLayer
    let once: [Voice]
    let bed: Score
    var send: ((Flow.Event) -> Void)?
    var fail: ((String) -> Void)?
    private var endToken: NSObjectProtocol?, cueToken: Any?
    private var status: NSKeyValueObservation?, loopStatus: NSKeyValueObservation?
    private var clock: Any?, welcomeToken: Any?
    var welcomeTick: ((Double,Double)->Void)?
    private(set) var resolvingSkip=false
    var afterSkip: (()->Void)?
    // UI/ui.jsx: the last welcome position key and the inverse bar both settle on F546.
    static let welcomeFrame = 546
    private func advanceEntry(_ time:CMTime) {
        guard !ended, let welcomeTick, time.isNumeric else{return}
        let landing=Double(Self.welcomeFrame)/Double(settings.fps)
        guard time.seconds >= landing else{return}
        welcomeTick(time.seconds-cue,landing-cue)
    }
    private var ended = false
    private let windows: [[Int]]
    private(set) var voiceLimit: Int?
    var stoppedAt:Double? { once.first?.currentTime }
    private(set) var startSample: Int?
    private var scheduled = false
    private(set) var scheduledOffset: Int?
    private(set) var musicStarts = 0
    private(set) var audioStarts = 0
    private(set) var cueObserved: Double?
    private let cue: Double

    init(_ s: Settings, muted: Bool) throws {
        func url(_ name: String) -> URL { Settings.directory.appendingPathComponent(name) }
        settings = s
        windows = s.voiceWindows
        cue = s.cue
        once = try s.once.map { try Voice(url($0),muted:muted) }
        bed = try Score(s,muted:muted)
        film = AVPlayer(url:url(s.intro))
        film.automaticallyWaitsToMinimizeStalling = false
        film.isMuted = true  // always isolate VO/SFX and music from picture
        film.actionAtItemEnd = .pause
        loop.isMuted = true
        loop.automaticallyWaitsToMinimizeStalling = false
        looper = AVPlayerLooper(player:loop,templateItem:AVPlayerItem(url:url(s.idle)))
        opening = AVPlayerLayer(player:film)
        idle = AVPlayerLayer(player:loop)
        for l in [idle,opening] {
            l.videoGravity = s.gravity == "fill" ? .resizeAspectFill : .resizeAspect
            l.backgroundColor = NSColor.clear.cgColor
            l.autoresizingMask = [.layerWidthSizable,.layerHeightSizable]
        }
        // Keep last opening frame above the preloaded waiting frame until it can render.
        endToken = NotificationCenter.default.addObserver(forName:AVPlayerItem.didPlayToEndTimeNotification,
            object:film.currentItem,queue:.main) { [weak self] _ in self?.send?(.end) }
        cueToken = film.addBoundaryTimeObserver(forTimes:[NSValue(time:CMTime(value:Int64(s.musicFrame),
            timescale:Int32(s.fps)))],queue:.main) { [weak self] in self?.send?(.cue) }
        let welcome=CMTime(value:Int64(Self.welcomeFrame),timescale:Int32(s.fps))
        welcomeToken=film.addBoundaryTimeObserver(forTimes:[NSValue(time:welcome)],queue:.main) { [weak self] in
            self?.advanceEntry(welcome)
        }
        clock = film.addPeriodicTimeObserver(forInterval:CMTime(value:1,timescale:60),queue:.main) { [weak self] t in
            guard let self, !self.ended, t.seconds.isFinite, self.film.timeControlStatus == .playing else { return }
            self.advanceEntry(t)
            if !self.idleScheduled && t.seconds > self.settings.duration-0.75 && t.seconds < self.settings.duration-0.10,
               let epoch=self.epoch, self.idle.isReadyForDisplay {
                self.idleScheduled = true
                let when = CMTimeAdd(epoch,CMTime(value:Int64(self.settings.frames),timescale:Int32(self.settings.fps)))
                self.loop.setRate(Float(self.settings.rate),time:.zero,atHostTime:when)
                let timer = DispatchSource.makeTimerSource(flags:.strict,queue:.main)
                self.handoff = timer
                timer.setEventHandler { [weak self] in
                    guard let self, !self.ended, self.film.currentTime().seconds >= self.settings.duration - 1/Double(self.settings.fps) else { return }
                    self.send?(.end)
                }
                timer.schedule(deadline:.now()+max(0,CMTimeSubtract(when,CMClockGetTime(CMClockGetHostTimeClock())).seconds))
                timer.resume()
            }
            if self.cueObserved == nil && t.seconds >= self.cue { self.send?(.cue) }
        }
    }
    func play() {
        loopStatus = looper.observe(\.status,options:[.initial,.new]) { [weak self] l,_ in
            if l.status == .failed { DispatchQueue.main.async { self?.fail?("等待视频无法循环") } }
        }
        // Avoid losing samples to the first periodic video callback. Preroll the
        // local video, then schedule the file from sample zero against the same host deadline.
        status = film.observe(\.status,options:[.initial,.new]) { [weak self] player,_ in
            DispatchQueue.main.async {
                guard let self, !self.scheduled, !self.ended else { return }
                if player.status == .failed { self.fail?("开场视频无法解码"); return }
                guard player.status == .readyToPlay else { return }
                self.scheduled = true
                player.preroll(atRate:1) { [weak self] ok in
                    DispatchQueue.main.async {
                        guard let self, !self.ended else { return }
                        guard ok else { self.fail?("开场视频无法预载"); return }
                        let a = self.once[0]
                        self.startSample = Int(a.currentTime*48000)
                        let clock = CMClockGetHostTimeClock()
                        let deadline = CMTimeAdd(CMClockGetTime(clock),CMTime(value:100,timescale:1000))
                        self.epoch = deadline
                        for track in self.once { track.play(at:deadline) }
                        self.audioStarts += 1
                        let scoreDeadline = CMTimeAdd(deadline,CMTime(value:776000,timescale:48000))
                        self.scheduledOffset = Int(CMTimeConvertScale(CMTimeSubtract(scoreDeadline,deadline),timescale:48000,method:.default).value)
                        self.bed.reserve(scoreDeadline)
                        self.film.setRate(1,time:.zero,atHostTime:deadline)
                    }
                }
            }
        }
    }
    func startMusic() {
        let time = film.currentTime().seconds
        cueObserved = time
        bed.confirm(skipped:ended)
        if bed.isPlaying { musicStarts += 1 }
        else { fail?("音乐无法播放") }
    }
    // Let only the already audible phrase finish. The same player continues
    // across waiting and local entry. Never reschedule a one-shot or a later phrase.
    func leaveOpening() {
        ended = true
        film.pause()
        once[1].stop()
        let a = once[0]
        let frame = a.currentFrame
        guard a.isPlaying, let interval = windows.first(where: { $0[0] <= frame && frame < $0[1] }) else {
            a.stop()
            return
        }
        voiceLimit = interval[1]
        a.finish(at:interval[1])
    }
    private func stopOnce() {
        ended = true
        film.pause()
        once.forEach { $0.stop() }
    }
    var keepLast=false
    func startIdle(skipped:Bool) {
        resolvingSkip=skipped
        keepLast = !skipped
        handoff?.cancel()
        waitingAt = CACurrentMediaTime()
        entryScoreTime = bed.phaseClock
        let late = skipped && bed.sampleBase == 0
        let lead = 0.185
        let from = late ? settings.target(entryScoreTime+lead) : 0
        entryVideoTime = from
        func begin() {
            if !late && (!idleScheduled || skipped || loop.rate == 0) { loop.playImmediately(atRate:Float(settings.rate)) }
            revealIdle()
            if settings.idleFPS != nil {return}
            lock = Timer.scheduledTimer(withTimeInterval:0.125,repeats:true) { [weak self] _ in
                guard let self, self.bed.isPlaying else { return }
                let t = self.loop.currentTime().seconds
                guard t.isFinite, self.loop.timeControlStatus == .playing else { return }
                // Phase lock only the silent picture, never seek the running score.
                let delta = self.settings.phaseError(self.bed.phaseClock,t)
                // The first and last poses are identical. Ease into the duplicate frame
                // by slightly less than one frame to absorb queue handover latency.
                let lead = max(0,min(1,t-(self.settings.idleDuration-1.10))) * 0.032
                let trim = abs(delta+lead)<0.003 ? 0 : max(-0.050,min(0.05,(delta+lead)*1.9))
                let rate = Float(self.settings.rate+trim)
                if abs(self.loop.rate-rate) > 0.002 { self.loop.rate = rate }
            }
        }
        if late {
            // Target a future presentation time, not the stale phase at seek request.
            // Retain the opening frame until the decoder has a timed picture.
            let targetHost = CMTime(seconds:waitingAt+lead,preferredTimescale:1000000000)
            loop.setRate(Float(settings.rate),time:CMTime(seconds:from,preferredTimescale:60000),atHostTime:targetHost)
            DispatchQueue.main.asyncAfter(deadline:.now()+lead) { begin() }
        } else { begin() }
    }
    private func revealIdle() {
        guard idle.isReadyForDisplay else {
            DispatchQueue.main.asyncAfter(deadline:.now()+0.04) { [weak self] in self?.revealIdle() }
            return
        }
        revealDelay = CACurrentMediaTime()-waitingAt
        idleRevealed = true
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        if keepLast {
            // Idle F0 replaces the corresponding clean plate, ink is preloaded.
            // No frame-wide opacity ramp or duplicated face.
            // Keep the exact paused video surface only inside the type cutout.
            // showWait attaches it atomically in the same transaction.
            CATransaction.commit()
            return
        }
        let dissolve=CABasicAnimation(keyPath:"opacity")
        dissolve.fromValue=1; dissolve.toValue=0; dissolve.duration=0.135
        opening.opacity=0
        opening.add(dissolve,forKey:"skipDissolve")
        CATransaction.commit()
        DispatchQueue.main.asyncAfter(deadline:.now()+0.2) { [weak self] in
            self?.opening.removeFromSuperlayer()
            self?.film.replaceCurrentItem(with:nil)
            self?.resolvingSkip=false
            let action=self?.afterSkip
            self?.afterSkip=nil
            action?()
        }
    }
    func finishAudio() {
        lock?.invalidate()
        lock = nil
        bed.fadeOut()
    }
    func stop() {
        handoff?.cancel()
        lock?.invalidate()
        lock = nil
        stopOnce()
        loop.pause()
        bed.stop()
        if let endToken { NotificationCenter.default.removeObserver(endToken); self.endToken = nil }
        if let cueToken { film.removeTimeObserver(cueToken); self.cueToken = nil }
        if let clock { film.removeTimeObserver(clock); self.clock = nil }
        if let welcomeToken { film.removeTimeObserver(welcomeToken); self.welcomeToken=nil }
        welcomeTick=nil; afterSkip=nil
        status = nil
        loopStatus = nil
    }
    deinit { stop() }
}
