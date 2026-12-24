import AppKit
import AVFoundation
final class Wall {
 let ws=NSWorkspace.shared
 let me=Int(getpid())
 let panel=GlassPanel(.init(x:0,y:0,width:900,height:680))
 lazy var art=Art(frame:panel.contentView!.bounds)
 var repairs=0,valid=0,checks=0
 var blocked=false
 var locked:Int?
 var last=CGRect.zero
 let started=CACurrentMediaTime()
 init(){
  panel.hidesOnDeactivate=false
  panel.contentView=art
  art.dark=NSApp.effectiveAppearance.bestMatch(from:[.aqua,.darkAqua]) == .darkAqua
  art.style()
 }
 func log(_ s:String){}
 func align(_ f:CGRect) {
  panel.setFrame(f,display:false)
  art.frame=CGRect(origin:.zero,size:f.size)
  art.needsLayout=true
  art.layoutSubtreeIfNeeded()
 }
 func hide(_ why:String){
  valid=0
  if panel.isVisible {panel.orderOut(nil);art.playing(false)}
 }
 func prime(from idle:AVPlayer){
  let time=idle.currentTime().seconds
  guard time.isFinite else{return}
  let lead=0.16
  let target=(time+lead).truncatingRemainder(dividingBy:720.0/121)
  let host=CMTimeAdd(CMClockGetTime(CMClockGetHostTimeClock()),CMTime(seconds:lead,preferredTimescale:60000))
  guard art.player.status == .readyToPlay,art.player.currentItem?.status == .readyToPlay else {
   art.playing(true);return
  }
  art.player.automaticallyWaitsToMinimizeStalling=false
  art.player.setRate(1,time:CMTime(seconds:target,preferredTimescale:60000),atHostTime:host)
 }
 func cancelPrime(){if !panel.isVisible {art.playing(false)}}
 func reset(){ hide("reset");cancelPrime();locked=nil;repairs=0;last = .zero }
 func tick(_ client:NSRunningApplication){
 let pid=client.processIdentifier,t=CACurrentMediaTime()-started
 guard !blocked,client.isActive,!client.isHidden,ws.frontmostApplication?.processIdentifier==pid,let base=NSScreen.screens.first,
 let list=CGWindowListCopyWindowInfo([.optionOnScreenOnly,.excludeDesktopElements],0) as? [[String:Any]] else {hide("inactive");return}
 var ahead=[CGRect](),own:CGRect?
 for info in list {
  guard let owner=info["kCGWindowOwnerPID"] as? Int,let id=info["kCGWindowNumber"] as? Int,let layer=info["kCGWindowLayer"] as? Int, layer==0,
  let raw=info["kCGWindowBounds"] as? NSDictionary,let rect=CGRect(dictionaryRepresentation:raw),rect.width>1,rect.height>1,(info["kCGWindowAlpha"] as? Double ?? 1)>0 else{continue}
  if owner==me && id==panel.windowNumber { own=rect;continue }
  if owner==pid && layer==0 {
   guard rect.width>=650 && rect.height>=475 else {hide("small");return}
   guard !ahead.contains(where:{$0.intersects(rect)}),client.isActive else { hide("occluded");return }
   if locked != id {hide("changed window");locked=id;repairs=0}
   let f=Candidate.appKit(rect,primaryTop:base.frame.maxY)
   if last != rect {
    if panel.isVisible {hide("moving")}
    last=rect;valid=0
    align(f)
    log("align \(rect) matches=\(panel.frame==f && art.bounds.size==f.size)")
   }
   valid+=1
   guard valid>=3, panel.frame==f, !panel.isKeyWindow, !panel.isMainWindow, panel.ignoresMouseEvents, !NSApp.isActive else {hideIfBad();return}
   if !panel.isVisible {
    panel.order(.above,relativeTo:id);art.playing(true)
    log("show id=\(id) panel=\(panel.windowNumber) dark=\(art.dark) radius=\(art.layer!.cornerRadius)")
   } else if own==rect {
    repairs=0
    checks+=1
    if checks%30==1 { log("above matched=\(checks) ready=\(art.video.isReadyForDisplay) key=\(panel.isKeyWindow) pass=\(panel.ignoresMouseEvents) active=\(client.isActive)") }
   } else if valid>5 {
    if own == nil && repairs < 2 && ws.frontmostApplication?.processIdentifier==pid {
     repairs+=1
     panel.order(.above,relativeTo:id)
     log("reorder without hiding")
    } else { hide("order mismatch");blocked=true;return }
   }
   art.scroll(t);return
  }
  ahead.append(rect)
 }
 hide("not visible")
}
func hideIfBad(){if panel.isVisible {hide("invalid")}}
}
