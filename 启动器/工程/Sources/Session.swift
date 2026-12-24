import Foundation

// NSWorkspace notifications may arrive twice, or activation may precede launch.
// Only a new process or an explicit command can create a playback session.
struct Session {
    enum Request { case baseline(Int32), appeared(Int32), ended(Int32), manual, finish }
    enum Effect: Equatable { case start, cancel, none }
    private(set) var pid:Int32?
    private(set) var playing=false
    private(set) var generation=0
    mutating func handle(_ e:Request) -> Effect {
        switch e {
        case .baseline(let id):
            if pid == nil {pid=id}
            return .none
        case .appeared(let id):
            guard pid == nil else {return .none}
            pid=id
            if playing {return .none}
        case .ended(let id):
            guard pid == id else {return .none}
            pid=nil
            let cancel=playing
            playing=false
            return cancel ? .cancel:.none
        case .manual:
            guard !playing else{return .none}
        case .finish:
            playing=false
            return .none
        }
        generation += 1
        playing=true
        return .start
    }
}
