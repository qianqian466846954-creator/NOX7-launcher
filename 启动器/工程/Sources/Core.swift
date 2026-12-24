import Foundation
import CoreGraphics

struct Settings: Decodable {
    let fixture: Bool, intro: String, idle: String, once: [String], music: String
    let voiceWindows: [[Int]]
    let loopSpec: String?
    let frames:Int, idleFrames:Int, gain:Double, phase:Int, beatPeriodSamples:Double, epoch:Double
    var duration:Double { Double(frames)/Double(fps) }
    let idleFPS:Double?
    var idleDuration:Double { Double(idleFrames)/(idleFPS ?? Double(fps)) }
    var cycle:Double { beatPeriodSamples/48000 }
    var rate:Double { idleFPS==nil ? idleDuration/cycle : 1 }
    func target(_ elapsed:Double) -> Double {
        let t = ((elapsed - epoch/48000)*rate).truncatingRemainder(dividingBy:idleDuration)
        return t < 0 ? t+idleDuration : t
    }
    func phaseError(_ elapsed:Double,_ video:Double) -> Double {
        let d = target(elapsed)-video
        return d - (d/idleDuration).rounded()*idleDuration
    }
    let fps: Int, musicFrame: Int, gravity: String, wallOpacity: Double
    let clientID: String, experimentalUnderlay: Bool
    var cue: Double { Double(musicFrame) / Double(fps) }
    static let directory = Bundle.main.resourceURL!.appendingPathComponent("Media")
    static func read(from directory: URL = directory) throws -> Settings {
        let s = try JSONDecoder().decode(Settings.self, from: Data(contentsOf:directory.appendingPathComponent("manifest.json")))
        guard (1...240).contains(s.fps), s.musicFrame >= 0, s.cue < s.duration, ["fit","fill"].contains(s.gravity),
              (0...0.35).contains(s.wallOpacity), ["com.openai.codex","com.openai.chat"].contains(s.clientID) else {
            throw Issue("检查 fps、musicFrame、gravity、wallOpacity 和 clientID")
        }
        guard s.once == ["03_VO.wav","01_SFX.wav"], s.music == "Wait_121.wav", s.fps == 30, s.musicFrame == 485,
              s.loopSpec == "loop.json", s.frames == 750, s.idleFrames == 180, s.gain == 1.15, s.phase == 424000,
              abs(s.cycle-720/121.0)<0.00001, s.voiceWindows.count == 7,
              s.voiceWindows.allSatisfy({ $0.count == 2 && $0[0] >= 0 && $0[0] < $0[1] && $0[1] <= 912000 }),
              zip(s.voiceWindows,s.voiceWindows.dropFirst()).allSatisfy({ $0[1] <= $1[0] }) else {
            throw Issue("音频 v04 配置不符")
        }
        for name in [s.intro, s.idle, s.music] + s.once + [s.loopSpec].compactMap({$0}) {
            let file = directory.appendingPathComponent(name).resolvingSymlinksInPath()
            guard file.path.hasPrefix(directory.resolvingSymlinksInPath().path + "/"),
                  FileManager.default.isReadableFile(atPath:file.path) else { throw Issue("找不到媒体 " + name) }
        }
        return s
    }
}
struct Issue: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}

struct Flow {
    enum Phase { case opening, waiting, entering, live }
    enum Event { case cue, skip, end, enter, retry, arrived }
    enum Action: Equatable { case stopOnce, music, showIdle, handoff, restore, finish }
    private(set) var phase: Phase = .opening
    private(set) var hasMusic = false
    mutating func accept(_ event: Event) -> [Action] {
        switch (phase,event) {
        case (.opening,.cue) where !hasMusic:
            hasMusic = true
            return [.music]
        case (.opening,.skip), (.opening,.end):
            phase = .waiting
            defer { hasMusic = true }
            return [.stopOnce] + (hasMusic ? [] : [.music]) + [.showIdle]
        case (.waiting,.enter):
            phase = .entering
            return [.handoff]
        case (.entering,.retry):
            phase = .waiting
            return [.restore]
        case (.entering,.arrived):
            phase = .live
            return [.finish]
        default: return []
        }
    }
}

struct Candidate {
    let number: Int, rect: CGRect
    static func appKit(_ r: CGRect, primaryTop: CGFloat) -> CGRect {
        CGRect(x:r.minX,y:primaryTop-r.maxY,width:r.width,height:r.height)
    }
    static func choose(_ list: [Candidate], screens: [CGRect], active: Bool) -> Candidate? {
        guard active else { return nil }
        // A small sheet or helper in front makes the target ambiguous. Hide instead of guessing.
        guard let front = list.first, front.rect.width >= 650, front.rect.height >= 475,
              screens.contains(where: { $0.intersects(front.rect) }) else { return nil }
        return front
    }
}
