import Foundation
@main
struct StateTests {
    static func main() throws {
        var count = 0
        func expect(_ success: Bool, _ name:String) {
            precondition(success,name)
            count += 1
        }
        for end in [Flow.Event.skip,.end] {
            for cue in [true,false] {
                var f = Flow()
                expect(f.accept(.enter) == [],"No opening entry")
                if cue {
                    expect(f.accept(.cue) == [.music],"first cue")
                    expect(f.accept(.cue).isEmpty,"single cue")
                }
                expect(f.accept(end) == (cue ? [.stopOnce,.showIdle] : [.stopOnce,.music,.showIdle]),"idle")
                for e in [Flow.Event.end,.cue,.skip,.arrived] {
                    expect(f.accept(e).isEmpty && f.phase == .waiting,"late callback")
                }
                expect(f.accept(.enter) == [.handoff],"manual entry")
                expect(f.accept(.enter).isEmpty,"ignore double entry")
                expect(f.accept(.retry) == [.restore] && f.phase == .waiting,"recover")
                expect(f.accept(.enter) == [.handoff] && f.accept(.arrived) == [.finish],"complete")
                expect(f.accept(.arrived).isEmpty,"single completion")
            }
        }
        let primary = CGRect(x:0,y:0,width:2240,height:1260)
        let second = CGRect(x:-1280,y:260,width:1280,height:1024)
        let r = Candidate.appKit(CGRect(x:-840,y:-24,width:1100,height:900),primaryTop:1260)
        expect(r == CGRect(x:-840,y:384,width:1100,height:900),"quartz conversion")
        let a = Candidate(number:4,rect:r), b = Candidate(number:9,rect:primary)
        func pick(_ list:[Candidate],_ active:Bool=true) -> Int? {
            Candidate.choose(list,screens:[primary,second],active:active)?.number
        }
        expect(pick([a,b]) == 4 && pick([b,a]) == 9,"frontmost")
        expect(pick([a],false) == nil,"background")
        expect(pick([]) == nil,"minimized/exited")
        expect(pick([Candidate(number:1,rect:CGRect(x:4000,y:0,width:660,height:660))]) == nil,"offscreen")
        expect(pick([Candidate(number:2,rect:CGRect(x:0,y:0,width:100,height:100)),b]) == nil,"sheet")
        expect(pick([Candidate(number:5,rect:second)]) == 5,"secondary")
        print("PASS",count,"flow and geometry checks")
    }
}
