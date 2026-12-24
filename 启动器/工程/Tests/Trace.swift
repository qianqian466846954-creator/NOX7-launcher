import AppKit
import AVFoundation

final class Trace {
    let id:String
    static func file(_ tag:String)->URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("\(Bundle.main.bundleIdentifier!).\(tag)")
    }
    var rows = ["host_s,phase,film_s,node_s,projected_s,source_s,video_s,video_rate,loops,phase_error_ms,voice,sfx,opening_ready,idle_ready,title,code,enter,logo_deg,stroke,letters,inverse,scroll_pt"]
    var timer:Timer?
    var blinkCaptured=false
    unowned let app:Launcher
    init(_ app:Launcher, _ id:String) {
        self.id=id
        self.app=app
    }
    func start() {
        do { try app.playback.bed.record(Self.file(id+".wav")) } catch { Smoke.finish(false,error.localizedDescription) }
        timer=Timer.scheduledTimer(withTimeInterval:0.05,repeats:true) { [weak self] _ in self?.tick() }
    }
    func tick() {
        let p=app.playback!, s=app.stage!
        guard let epoch=p.epoch else { return }
        let t = CMTimeSubtract(CMClockGetTime(CMClockGetHostTimeClock()),epoch).seconds
        let video=p.loop.currentTime().seconds, elapsed=p.bed.phaseClock
        let d = 1000*p.settings.phaseError(elapsed,video)
        let line = "\(t),\(app.flow.phase),\(p.film.currentTime().seconds),\(p.bed.elapsed),\(elapsed),\(p.bed.currentTime),\(video),\(p.loop.rate),\(p.looper.loopCount),\(d),\(p.once[0].currentFrame),\(p.once[1].currentFrame),\(p.opening.isReadyForDisplay),\(p.idle.isReadyForDisplay),\(s.wallpaper.titles.opacity),\(s.wallpaper.code.opacity),\(!s.enter.isHidden)"
        let m=s.wallpaper.lastMotion
        rows.append(line+",\(s.wallpaper.angle),\(m.outline),\(m.letters),\(m.inverse),\(m.displacement(1))")
        if id=="natural", !blinkCaptured, app.flow.phase == .waiting, video>=83.0/(p.settings.idleFPS ?? 30), video<85.0/(p.settings.idleFPS ?? 30) {
            blinkCaptured=true
            image("closed")
        }
    }
    func end() {
        timer?.invalidate()
        try? rows.joined(separator:"\n").write(to:Self.file(id+".csv"),atomically:true,encoding:.utf8)
    }
    func image(_ tag:String) {
        let p=app.playback!, frame=p.loop.currentTime()
        let gen=AVAssetImageGenerator(asset:AVURLAsset(url:Settings.directory.appendingPathComponent(p.settings.idle)))
        gen.maximumSize=CGSize(width:1920,height:1080)
        gen.requestedTimeToleranceBefore=CMTime(value:1,timescale:30)
        gen.requestedTimeToleranceAfter=CMTime(value:1,timescale:30)
        Task { @MainActor [weak self] in
            guard let (sample,_)=try? await gen.image(at:frame), let self, self.app.flow.phase == .waiting else { return }
            let stage=self.app.stage!, wall=stage.wallpaper
            stage.layoutSubtreeIfNeeded()
            let w=Int(stage.bounds.width),h=Int(stage.bounds.height)
            guard let c=CGContext(data:nil,width:w*2,height:h*2,bitsPerComponent:8,bytesPerRow:w*8,
                                  space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            c.scaleBy(x:2,y:2)
            // The AVPlayerLayer is not captured by CALayer.render. Supply its timed
            // sample underneath the actual stage chrome only in this hidden test.
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            wall.poster.contents=sample
            let hidden=wall.titles.isHidden
            wall.titles.isHidden=false
            p.idle.isHidden=true
            stage.displayIfNeeded()
            stage.layer?.render(in:c)
            p.idle.isHidden=false
            wall.poster.contents=nil
            wall.titles.isHidden=hidden
            CATransaction.commit()
            if let cg=c.makeImage(),let data=NSBitmapImageRep(cgImage:cg).representation(using:.png,properties:[:]) {
                try? data.write(to:Self.file(self.id+"-"+tag+".png"))
                Smoke.log("offscreen layout \(tag) video=\(frame.seconds) bounds=\(stage.bounds) button=\(stage.enter.frame)")
            }
        }
    }
    deinit { timer?.invalidate() }
}
