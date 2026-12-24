import AppKit

final class Surface: NSWindow {
    var passThrough = false
    override var canBecomeKey: Bool { !passThrough }
    override var canBecomeMain: Bool { !passThrough }
    override func cancelOperation(_ sender: Any?) { (NSApp.delegate as? Launcher)?.cancel() }
}

enum Windows {
    static func locate(_ app: NSRunningApplication, requireActive: Bool = true) -> Candidate? {
        guard !app.isHidden, !app.isTerminated, !requireActive || app.isActive,
              let top = NSScreen.screens.first?.frame.maxY else { return nil }
        let rows = CGWindowListCopyWindowInfo([.optionOnScreenOnly,.excludeDesktopElements],kCGNullWindowID)
            as? [[String:Any]] ?? []
        let windows: [Candidate] = rows.compactMap { r in
            guard r[kCGWindowOwnerPID as String] as? pid_t == app.processIdentifier,
                  r[kCGWindowLayer as String] as? Int == 0,
                  let n = r[kCGWindowNumber as String] as? Int,
                  let raw = r[kCGWindowBounds as String] as? NSDictionary,
                  let rect = CGRect(dictionaryRepresentation:raw),
                  (r[kCGWindowAlpha as String] as? Double ?? 1) > 0.01,
                  rect.width > 80, rect.height > 80 else { return nil }
            return Candidate(number:n,rect:Candidate.appKit(rect,primaryTop:top))
        }
        return Candidate.choose(windows,screens:NSScreen.screens.map(\.frame),active:true)
    }
    static func demoFrame(_ rect: NSRect) -> NSRect {
        let width = min(1320,rect.width*0.82), height = min(860,rect.height*0.84)
        return NSRect(x:rect.midX-width/2,y:rect.midY-height/2,width:width,height:height).integral
    }
}

