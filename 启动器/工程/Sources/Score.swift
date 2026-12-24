import AVFoundation
import Foundation

struct LoopSpec: Decodable {
    let sampleRate: Int, enterFrame: Int, framerate: Int, timelineOffsetSamples: Int
    let loopStartSample: Int, loopEndSampleExclusive: Int
    func check(_ s:Settings, _ file:AVAudioFile) throws {
        guard sampleRate == 48000, loopStartSample == 380826, loopEndSampleExclusive == 1904132,
              sampleRate == Int(file.processingFormat.sampleRate), enterFrame == s.musicFrame,
              framerate == s.fps, timelineOffsetSamples == Int((s.cue * Double(sampleRate)).rounded()),
              loopStartSample >= 0, loopStartSample < loopEndSampleExclusive,
              loopEndSampleExclusive <= file.length else { throw Issue("loop.json 与音频或时间线不一致") }
    }
}

// Queue the pickup once and the repeating body on a single render clock.
// No timers, JS or AVPlayer seek callbacks at the sample boundary.
final class Score {
    let engine = AVAudioEngine()
    let node = AVAudioPlayerNode()
    let pickup: AVAudioPCMBuffer?
    let body: AVAudioPCMBuffer
    let rate: Double
    let muted: Bool
    var fade: Timer?
    let skipFrame: Int
    private var skippedIntro: AVAudioPCMBuffer!
    private var tapped = false
    private(set) var sampleBase = 0
    var volume: Float { engine.mainMixerNode.outputVolume }
    var phaseClock: Double {
        guard let t = node.lastRenderTime, t.isHostTimeValid,
              let pos = node.playerTime(forNodeTime:t) else { return elapsed }
        let age = CMClockGetTime(CMClockGetHostTimeClock()).seconds - AVAudioTime.seconds(forHostTime:t.hostTime)
        return Double(sampleBase)/rate + max(0,Double(pos.sampleTime)/pos.sampleRate + max(-0.1,min(0.15,age)))
    }
    func record(_ url: URL) throws {
        guard muted else { return }
        let format = body.format
        let sink = try AVAudioFile(forWriting:url,settings:format.settings)
        node.installTap(onBus:0,bufferSize:2048,format:nil) { buffer,_ in
            do { try sink.write(from:buffer) } catch { NSLog("capture error %@",error.localizedDescription) }
        }
        tapped = true
    }
    var isPlaying: Bool { node.isPlaying }
    var duration: Double { Double((pickup?.frameLength ?? 0)+body.frameLength)/rate }
    private(set) var scheduledCue: CMTime?
    private(set) var immediateStarts = 0
    private(set) var reservations = 0
    var elapsed: Double {
        guard let time = node.lastRenderTime,let pos = node.playerTime(forNodeTime:time) else { return 0 }
        return Double(sampleBase)/rate + max(0,Double(pos.sampleTime)/pos.sampleRate)
    }
    var currentTime: Double {
        let t = elapsed
        let start = Double(pickup?.frameLength ?? 0)/rate
        return t < duration ? t : start + (t-start).truncatingRemainder(dividingBy:duration-start)
    }
    init(_ s: Settings, muted: Bool) throws {
        self.muted = muted
        skipFrame = s.phase
        let file = try AVAudioFile(forReading:Settings.directory.appendingPathComponent(s.music))
        let format = file.processingFormat
        rate = format.sampleRate
        let start: Int, end: Int
        if let name = s.loopSpec {
            let spec = try JSONDecoder().decode(LoopSpec.self,from:Data(contentsOf:Settings.directory.appendingPathComponent(name)))
            try spec.check(s,file)
            start = spec.loopStartSample
            end = spec.loopEndSampleExclusive
        } else { start = 0; end = Int(file.length) }
        func read(_ count: Int) throws -> AVAudioPCMBuffer {
            guard count > 0, count <= Int(format.sampleRate)*300,
                  let buffer = AVAudioPCMBuffer(pcmFormat:format,frameCapacity:AVAudioFrameCount(count)) else {
                throw Issue("配乐分段长度无效")
            }
            // A successful AVAudioFile.read may return fewer frames than requested.
            guard let chunk = AVAudioPCMBuffer(pcmFormat:format,frameCapacity:32768),
                  let output = buffer.floatChannelData, let input = chunk.floatChannelData else {
                throw Issue("配乐应解码为非交错浮点 PCM")
            }
            var written = 0
            while written < count {
                let n = min(count-written,Int(chunk.frameCapacity))
                try file.read(into:chunk,frameCount:AVAudioFrameCount(n))
                let got = Int(chunk.frameLength)
                guard got > 0 else { throw Issue("配乐未完整读取") }
                for channel in 0..<Int(format.channelCount) {
                    for i in 0..<got { output[channel][written+i] = input[channel][i]*Float(s.gain) }
                }
                written += got
            }
            buffer.frameLength = AVAudioFrameCount(written)
            return buffer
        }
        pickup = start > 0 ? try read(start) : nil
        body = try read(end-start)
        let begin = s.phase-start
        guard begin >= 0, s.phase < end, let jump = AVAudioPCMBuffer(pcmFormat:format,frameCapacity:AVAudioFrameCount(end-s.phase)) else { throw Issue("等待音乐相位无效") }
        jump.frameLength = jump.frameCapacity
        for ch in 0..<Int(format.channelCount) {
            let out = jump.floatChannelData![ch]
            out.update(from:body.floatChannelData![ch].advanced(by:begin),count:Int(jump.frameLength))
            for i in 0..<min(576,Int(jump.frameLength)) { out[i] *= Float(i)/576 }
        }
        skippedIntro = jump
        engine.attach(node)
        engine.connect(node,to:engine.mainMixerNode,format:format)
        engine.mainMixerNode.outputVolume = muted ? 0 : 1
        engine.prepare()
        try engine.start()
    }
    private func queue() {
        if let pickup { node.scheduleBuffer(pickup) }
        node.scheduleBuffer(body,at:nil,options:.loops)
    }
    // Host-clock playback is reserved at F0. A video observer only confirms
    // the state transition and never starts another copy of the music.
    func reserve(_ deadline: CMTime) {
        scheduledCue = deadline
        reservations += 1
        queue()
        node.play(at: AVAudioTime(hostTime:CMClockConvertHostTimeToSystemUnits(deadline)))
    }
    func confirm(skipped: Bool) {
        if let t = scheduledCue {
            if !skipped || CMClockGetTime(CMClockGetHostTimeClock()) >= t { return }
            // Only a future, not-yet-rendering reservation can be replaced on early skip.
            node.stop()
            scheduledCue = nil
        }
        immediateStarts += 1
        sampleBase = skipFrame
        node.scheduleBuffer(skippedIntro)
        node.scheduleBuffer(body,at:nil,options:.loops)
        node.play()
    }
    func fadeOut() {
        guard !muted else { return }
        let then = ProcessInfo.processInfo.systemUptime
        fade = Timer.scheduledTimer(withTimeInterval:0.012,repeats:true) { [weak self] t in
            let gain = max(0,1-(ProcessInfo.processInfo.systemUptime-then)/0.18)
            self?.node.volume = Float(gain)
            if gain == 0 || self == nil { t.invalidate() }
        }
    }
    func stop() {
        fade?.invalidate()
        if tapped { node.removeTap(onBus:0); tapped = false }
        node.stop()
        engine.stop()
    }
    deinit { stop() }
}
