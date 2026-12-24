import AppKit
// Time is always the position of the uninterrupted stereo score, never a repeating video PTS.
struct Rhythm {
    static let period = 1523306.0/(64*48000)
    static let transient = 1691.0/48000
    static let handoff = 424000.0/48000
    static func unit(_ x:Double) -> Double { min(1,max(0,x)) }
    static func smooth(_ x:Double) -> Double { let u=unit(x);return u*u*(3-2*u) }
    let score, start, beats, age, fillAt:Double
    let welcome:Bool
    init(_ t:Double,_ origin:Double,welcome:Bool=false) {
        self.welcome=welcome
        start=origin; score=max(origin,t)
        age=score-origin
        beats=(score-Self.transient)/Self.period
        let startBeat=(origin-Self.transient)/Self.period
        fillAt=(ceil(startBeat+1.86)-startBeat)*Self.period
    }
    // Integrate one continuous monotone kick profile. AE ends at rest on beat 17.
    // Pulses overlap a slow glide; the derivative peaks at the measured drum peak.
    func distance(_ b:Double,_ track:Int) -> Double {
        let gains:[[Double]]=[[54,20,26,20],[50,8,34,16],[21,44,6,27],[56,15,20,8],[34,5,38,33]]
        let g=gains[track], n=Int(floor(b+0.5)), group=Int(floor(Double(n)/4))
        let i=n-4*group
        let travel=Double(group)*g.reduce(0,+)+g.prefix(i).reduce(0,+)
        let u=b-Double(n)
        let pulse=Self.smooth((u+0.255)/0.510)
        // 120 degrees per bar. A periodic eased glide with zero tangent at
        // the exact F749/idle boundary matches the AE hold after the last kick.
        let x=b-(Self.handoff-Self.transient)/Self.period
        let drift=b+0.5-(track==0 ? sin(2*Double.pi*x)/(2*Double.pi):0)
        let glide=track==0 ? 0.061 : [0,0.14,0.08,0.21,0.06][track]
        return (1-glide)*(travel+g[i]*pulse)+glide*drift*g.reduce(0,+)/4
    }
    func displacement(_ track:Int) -> Double {
        let b0=(start-Self.transient)/Self.period
        let offset=distance(beats,track)-distance(b0,track)
        return track==0 ? offset : offset*Self.smooth(age/0.055)
    }
    var degrees:Double { displacement(0) }
    // Start both marks on the first settled video frame. Preserve the old
    // stroke/type completion points and the score-locked inversion.
    var outline:Double { welcome ? Self.smooth((age+1.0/30)/(fillAt-0.110+1.0/30)) : Self.smooth((age-0.035)/(fillAt-0.145)) }
    var letters:Double { welcome ? Self.unit((age+1.0/30)/(fillAt-0.145+1.0/30))*5 : Self.unit((age-0.115)/(fillAt-0.26))*5 }
    var inverse:Double { Self.smooth((age-fillAt+0.065)/0.13) }
    // The unprinted paper attenuates the DNA below the type and the character.
    // Stop on the second kick. Code comes in slightly later, never in a separate cut.
    var paperOpacity:Float {Float(Self.smooth(age/(1.25*Self.period)))}
    var codeOpacity:Float {Float(Self.smooth((age-0.055)/(1.14*Self.period)))}
    func highlight(_ i:Int)->Float {
        let beat=Int(floor(beats+0.5)), u=beats-Double(beat)
        let p=exp(-u*u*33)
        return Float(0.68+p*((beat+i)%4==0 ? 0.32:0.14))
    }
}

final class EntryButton: NSButton {
    var motion=Rhythm(Rhythm.handoff,Rhythm.handoff)
    func welcomeFrame(_ time:Double, origin:Double) {
        guard motion.inverse < 1 else{return}
        isHidden=false
        update(Rhythm(time,origin,welcome:true))
    }
    func update(_ tick:Rhythm,score:Double?=nil) {
        // Once visible, carry progress through Skip, EOF and window retries.
        let r = motion.welcome ? Rhythm(max(score ?? tick.score,motion.score),motion.start,welcome:true) : tick
        if motion.inverse<1 || r.inverse<1 { needsDisplay=true }
        motion=r
    }
    override func draw(_ dirtyRect:NSRect) {
        let r=motion
        guard let c=NSGraphicsContext.current?.cgContext,r.outline>0 else { return }
        c.saveGState()
        defer { c.restoreGState() }
        let box=bounds.insetBy(dx:3.5,dy:3.5)
        let radius=box.height*0.205, perimeter=2*(box.width+box.height-4*radius)+2*CGFloat.pi*radius
        let path=CGMutablePath()
        let a=box.minX,b=box.maxX,y=box.minY,z=box.maxY
        path.move(to:CGPoint(x:a+radius,y:y))
        for (x1,y1,x2,y2) in [(b,y,b,z),(b,z,a,z),(a,z,a,y),(a,y,b,y)] {
            path.addArc(tangent1End:CGPoint(x:x1,y:y1),tangent2End:CGPoint(x:x2,y:y2),radius:radius)
        }
        path.closeSubpath()
        let k=r.inverse
        let wipe=CGRect(x:box.minX-1,y:box.minY-1,width:(box.width+2)*k,height:box.height+2)
        c.saveGState()
        c.clip(to:wipe)
        c.setFillColor(NSColor(white:isHighlighted ? 0.16:0,alpha:1).cgColor)
        c.addPath(path); c.fillPath()
        c.restoreGState()
        c.setLineCap(.round); c.setLineWidth(1.35)
        c.setStrokeColor(NSColor.black.cgColor)
        if r.outline<1 {c.setLineDash(phase:0,lengths:[perimeter*r.outline,perimeter+1])}
        c.addPath(path); c.strokePath()
        let font=NSFont.systemFont(ofSize:box.height*0.408,weight:.semibold)
        let chars=Array("ENTER").map{String($0) as NSString}
        let widths=chars.map{$0.size(withAttributes:[.font:font]).width}
        let spacing=box.height*0.092
        var x=box.midX-(widths.reduce(0,+)+4*spacing)/2
        for i in 0..<5 {
            let p=Rhythm.smooth((r.letters-Double(i))*1.3)
            let h=chars[i].size(withAttributes:[.font:font]).height
            let origin=CGPoint(x:x,y:box.midY-h/2-0.5)
            if k<1 {chars[i].draw(at:origin,withAttributes:[.font:font,.foregroundColor:NSColor(white:0,alpha:p)])}
            if k>0 {
                c.saveGState()
                c.clip(to:wipe)
                chars[i].draw(at:origin,withAttributes:[.font:font,.foregroundColor:NSColor(white:1,alpha:p)])
                c.restoreGState()
            }
            x+=widths[i]+spacing
        }
    }
}
