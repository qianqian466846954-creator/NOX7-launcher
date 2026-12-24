import AppKit
import AVFoundation
extension Launcher {
    func runBridge(){
        func check(_ yes:Bool,_ s:String){if !yes {Smoke.finish(false,s)};Smoke.log("OK "+s)}
        func cold(_ pid:Int32){if session.handle(.appeared(pid)) == .start {beginMovie()}}
        for phase in [Flow.Phase.opening,.waiting,.entering,.live] {
            for pid in [Int32(1),Int32(2),Int32(3),nil] {
                let allowed=Cover.protect(front:pid,owner:1,client:2,playing:true,phase:phase)
                check(allowed == ((pid==1 || pid==2) && phase != .live),"cover phase=\(phase) front=\(pid ?? 0) raised=\(allowed)")
            }
        }
        check(!Cover.protect(front:2,owner:1,client:2,playing:false,phase:.opening),"inactive session never raised")
        var morph=Morph(origin:CGRect(x:0,y:0,width:2240,height:1260),target:CGRect(x:366,y:277,width:1318,height:835))
        let samples=(0...132).map{morph.frame(Double($0)/100).width}
        check(zip(samples,samples.dropFirst()).allSatisfy{$0 >= $1} && samples.first==2240 && samples.last==1318,"monotonic exact width 2240 to 1318")
        check(samples[120]-samples[132] < 10 && samples[60]-samples[72] > 120,"smooth late braking")
        let box=morph.frame(1.18)
        let second=CGRect(x:-1280,y:260,width:1000,height:800)
        morph.retarget(second,at:1.18)
        check(morph.frame(1.18)==box && morph.frame(morph.end)==second,"continuous retarget and exact second display endpoint")
        let delay=DispatchQueue.main
        cold(9101)
        let first=externalToken
        check(surface.level==Cover.movieLevel && surface.level.rawValue>NSWindow.Level.floating.rawValue,"movie above loading and floating levels")
        Cover.apply(false,to:surface,hiddenTest:true)
        check(surface.level == .normal && !surface.isVisible,"yield to unrelated application")
        Cover.apply(true,to:surface,hiddenTest:true)
        check(surface.level==Cover.movieLevel,"return on ChatGPT activation")
        cold(9101)
        check(first==externalToken && playback.bed.volume==0 && !surface.isVisible,"cold creates one hidden muted real player")
        delay.asyncAfter(deadline:.now()+0.56){ [self] in
            departed(9101)
            check(playback==nil && surface==nil && !session.playing,"crash mid-film releases video and audio")
            cold(9102)
            check(session.generation==2 && externalToken != first,"fresh PID restarts exactly once")
        }
        delay.asyncAfter(deadline:.now()+1.3){ [self] in
            stage.skip.performClick(nil)
            check(playback.musicStarts==1 && flow.phase == .waiting,"skip to actual waiting UI")
        }
        delay.asyncAfter(deadline:.now()+2.7){ [self] in
            check(surface.level==Cover.movieLevel,"wait stays above GPT until ENTER")
            stage.enter.performClick(nil);enter()
            check(flow.phase == .entering && !sample(nil),"double ENTER + missing window")
            act(.retry)
            check(flow.phase == .waiting && !stage.enter.isHidden && playback.bed.isPlaying,"timeout restores ENTER with music")
        }
        delay.asyncAfter(deadline:.now()+4.0){ [self] in
            stage.enter.performClick(nil)
            let a=Candidate(number:12,rect:CGRect(x:10,y:22,width:680,height:500))
            let b=Candidate(number:16,rect:CGRect(x:82,y:42,width:700,height:490))
            check(!sample(a) && !sample(nil) && !sample(b) && !sample(b) && sample(b),"wait for 3 stable samples after window switch")
            check(playback.musicStarts==1 && !wall.panel.isVisible,"single music through retry and shrink")
        }
        delay.asyncAfter(deadline:.now()+4.85){ [self] in
            Smoke.log("mid: step=\(flight?.steps ?? -1) level=\(surface.level.rawValue) expected=\(Cover.movieLevel.rawValue) t=\(flight?.elapsed ?? -1) rect=\(surface.frame) alpha=\(surface.alphaValue)")
            check(flight != nil && surface.level==Cover.movieLevel && surface.alphaValue>0.5 && surface.frame.width>700 && surface.frame.width<960,"0.85 s still shrinking above GPT")
        }
        delay.asyncAfter(deadline:.now()+5.95){ [self] in
            check(!session.playing && flow.phase == .live && playback==nil,"real shrink completion releases music and film")
            cold(9102)
            check(!session.playing && session.generation==2,"same client activation cannot replay")
            check(!NSApp.isActive && !wall.panel.isVisible && !wall.panel.canBecomeKey && wall.panel.ignoresMouseEvents,"no activation, no screen output")
            Smoke.finish(true,"hidden client bridge")
        }
    }
}
