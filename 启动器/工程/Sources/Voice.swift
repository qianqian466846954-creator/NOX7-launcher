import AVFoundation
import Foundation

private final class VoiceStorage {
    let samples: AVAudioPCMBuffer
    let state: UnsafeMutableRawPointer
    init(_ url:URL, _ muted:Bool) throws {
        let file = try AVAudioFile(forReading:url)
        let format = file.processingFormat
        guard format.sampleRate == 48000,format.channelCount == 2,file.length > 0, file.length <= 48000*60,
              let all = AVAudioPCMBuffer(pcmFormat:format,frameCapacity:AVAudioFrameCount(file.length)),
              let chunk = AVAudioPCMBuffer(pcmFormat:format,frameCapacity:16384),
              let dst = all.floatChannelData, let src = chunk.floatChannelData else { throw Issue("需要 48 kHz 双声道 WAV") }
        var pos = 0
        while pos < Int(file.length) {
            try file.read(into:chunk,frameCount:AVAudioFrameCount(min(16384,Int(file.length)-pos)))
            let n = Int(chunk.frameLength)
            guard n > 0 else { throw Issue("语音分轨提前结束") }
            for ch in 0..<2 { dst[ch].advanced(by:pos).update(from:src[ch],count:n) }
            pos += n
        }
        all.frameLength = AVAudioFrameCount(pos)
        samples = all
        guard let p = arkCreate(dst[0],dst[1],all.frameLength,muted) else { throw Issue("语音缓冲区不可用") }
        state = p
    }
    deinit { free(state) }
}

final class Voice {
    private let storage: VoiceStorage
    private let engine = AVAudioEngine()
    private let source: AVAudioSourceNode
    let url: URL?
    let volume: Float
    var currentFrame: Int { Int(arkCursor(storage.state)) }
    var currentTime:Double { Double(currentFrame)/48000 }
    var isPlaying:Bool { arkActive(storage.state) }
    init(_ file:URL,muted:Bool) throws {
        let memory = try VoiceStorage(file,muted)
        url = file
        storage = memory
        volume = muted ? 0 : 1
        source = AVAudioSourceNode(format:memory.samples.format) { _,ts,n,out in
            arkRender(memory.state,ts,n,out)
        }
        engine.attach(source)
        engine.connect(source,to:engine.mainMixerNode,format:memory.samples.format)
        engine.prepare()
        try engine.start()
    }
    func play(at time:CMTime) { arkArm(storage.state,CMClockConvertHostTimeToSystemUnits(time)) }
    func finish(at frame:Int) {
        arkCut(storage.state,UInt32(frame))
        // Only turn off the now-silent engine here. The audio thread enforces the limiter.
        let delay = Double(max(0,frame-currentFrame))/48000 + 0.25
        DispatchQueue.main.asyncAfter(deadline:.now()+delay) { [weak self] in self?.stop() }
    }
    func stop() { arkStop(storage.state); engine.stop() }
    deinit { stop() }
}
