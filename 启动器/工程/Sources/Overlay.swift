import AppKit
import AVFoundation

let radius:CGFloat=22
func change(_ block:()->Void) {
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    block()
    CATransaction.commit()
}
func clip(_ l:CALayer) {
    l.cornerRadius=radius
    l.cornerCurve = .continuous
    l.masksToBounds=true
}
struct Gate {
    var enabled=true, active=true, key=true, visible=true, minimized=false
    var occluded=false, hidden=false, onSpace=true, sheet=false, closing=false
    var allowed:Bool { enabled && active && key && visible && !minimized && !occluded && !hidden && onSpace && !sheet && !closing }
}
final class GlassPanel:NSPanel {
    override var canBecomeKey:Bool {false}
    override var canBecomeMain:Bool {false}
    init(_ rect:CGRect) {
        super.init(contentRect:rect,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
        ignoresMouseEvents=true
        isMovable=false
        isMovableByWindowBackground=false
        isOpaque=false
        backgroundColor = .clear
        hasShadow=false
        isFloatingPanel=false
        level = .normal
        hidesOnDeactivate=true
        isReleasedWhenClosed=false
        isRestorable=false
        animationBehavior = .none
        collectionBehavior=[.transient,.ignoresCycle]
        setAccessibilityElement(false)
    }
}

final class Art:NSView {
    static let url=Bundle.main.resourceURL!.appendingPathComponent("portrait.mov")
    private let tint=PortraitInk()
    let player=AVQueuePlayer()
    let looper:AVPlayerLooper
    let video:AVPlayerLayer
    let image=CALayer()
    let body=CALayer(),face=CALayer(),code=CALayer()
    private let editor=EditorFeed()
    private let codeFade=CAGradientLayer()
    var dark=false
    override func hitTest(_ p:NSPoint)->NSView? { nil }
    override var acceptsFirstResponder:Bool {false}
    override func becomeFirstResponder()->Bool {false}
    override var isOpaque:Bool {false}
    override init(frame:NSRect) {
        player.isMuted=true
        let item=AVPlayerItem(url:Self.url)
        let tone=tint
        item.videoComposition=AVVideoComposition(asset:item.asset) { request in
            request.finish(with:tone.apply(request.sourceImage),context:nil)
        }
        looper=AVPlayerLooper(player:player,templateItem:item)
        video=AVPlayerLayer(player:player)
        super.init(frame:frame)
        wantsLayer=true
        setAccessibilityElement(false)
        clip(layer!)
        layer!.addSublayer(body)
        // Composite code first, then the source-alpha portrait at full sharpness.
        body.addSublayer(code)
        body.addSublayer(face)
        face.addSublayer(video)
        face.addSublayer(image)
        video.videoGravity = .resizeAspect
        code.masksToBounds=true
        code.addSublayer(editor.layer)
        codeFade.startPoint=CGPoint(x:0,y:0.5)
        codeFade.endPoint=CGPoint(x:1,y:0.5)
        codeFade.colors=[1.0,0.92,0.69,0.42,0.24,0.20].map { NSColor.black.withAlphaComponent($0).cgColor }
        code.mask=codeFade
        style()
    }
    required init?(coder:NSCoder){fatalError()}
    var preferences=UserDefaults.standard
    private let faceKey="overlay.portraitPercent", codeKey="overlay.codePercent"
    private func level(_ key:String,_ fallback:Int)->Int {
        min(100,max(0,(preferences.object(forKey:key) as? Int) ?? fallback))
    }
    var faceLevel:Int {level(faceKey,dark ? 13:31)}
    var codeLevel:Int {level(codeKey,50)}
    var hasInk:Bool {face.opacity>0 || code.opacity>0}
    func setOpacity(_ value:Int,portrait:Bool){
        let n=min(100,max(0,value))
        preferences.set(n,forKey:portrait ? faceKey:codeKey)
        change { (portrait ? face:code).opacity=Float(n)/100 }
    }
    func style() {
        change {
            // Reading protection affects only the sharp portrait.
            body.opacity=1
            tint.select(dark)
            face.opacity=Float(faceLevel)/100
            code.opacity=Float(codeLevel)/100
            editor.style(dark)
        }
    }
    override func layout() {
        super.layout()
        change {
            let w=bounds.width,h=bounds.height
            guard w>500,h>400 else{return}
            body.frame=bounds
            face.frame=bounds
            let vh=min(h*1.05,w*0.80),vw=vh*16/9
            let rect=CGRect(x:w-vw,y:(h-vh)/2,width:vw,height:vh)
            image.frame=rect;video.frame=rect
            code.frame=bounds
            codeFade.frame=code.bounds
            editor.layout(code.bounds)
        }
    }
    func scroll(_ t:Double) {
        guard code.opacity>0 else{return}
        change { editor.advance(31*t+4*sin(t*2.2),clock:t) }
    }
    func playing(_ on:Bool) {
        if on {if player.rate==0 {player.play()}}
        else {player.pause()}
    }
}

// Decorative data only. A page always regenerates identically after resize.
private struct Fiction {
    var seed:UInt64
    init(_ session:UInt64,_ column:Int,_ page:Int) {
        seed=session &+ UInt64(column) &* 0xD1B54A32D192ED03 &+ UInt64(truncatingIfNeeded:page) &* 0x9E3779B97F4A7C15
        _=pick(1)
    }
    mutating func pick(_ count:Int)->Int {
        seed=seed &* 6364136223846793005 &+ 1442695040888963407
        return Int(seed >> 32) % count
    }
    mutating func one(_ words:String)->String {
        let a=words.split(separator:" ")
        return String(a[pick(a.count)])
    }
    mutating func hex(_ n:Int)->String {
        String(format:"%0*X",Int32(n),UInt32(pick(1 << (4*n))))
    }
    mutating func value()->String {String(format:"%.3f",Double(pick(1901)-950)/1000)}
    // Local display strings only. Each block is a self-contained function.
    mutating func block(_ variant:Int, index:Int)->[String] {
        let subject=one("Aurora Orbit Spectral Prism Vertex Ribbon Photon Transit Sensor Kernel Vector Signal Raster")
        let noun=one("surface signal field lattice sample vertex filter atlas pulse slice packet trace")
        let family=one("Fusion Cascade Sweep Mapper Pass Resolver Lens Basis Frame Integrator Stream")
        let name=subject+family+hex(3)
        let key=hex(6), a=pick(179)+29, b=pick(24)+2, q=value()
        let gain=String(format:"%.4f",Double(pick(8400)+1300)/10000)
        let tag=one("flux aperture projection transfer response impulse horizon cadence coherence radiance")
        let argument=one("input source channel buffer origin frame")
        let header="// \(name)   /   \(tag)    ·    0x\(key)    [\(a) samples]"
        let head="    const auto& \(noun) = \(argument).\(tag)(\(b));"
        let mark=one("linear cubic optical angular quadratic normalized")
        let f="    constexpr float \(mark)Gain = \(gain)f;"
        var r=[String]()
        switch variant {
        case 0:
            r=["Vec3 shade\(name)(const Layer& \(argument), Vec2 uv) noexcept {",head,
               "    const Vec3 normal = normalize(cross(dFdx(\(noun).position), dFdy(\(noun).position)));",
               "    const auto halfDir = normalize(camera.view(uv) + light[\(b)].direction);",f,
               "    float density = pow(saturate(dot(normal, halfDir)), \(a).0f) * sampleVisibility(shadowAtlas, camera.project(\(noun).position), \(gain)f);",
               "    return mix(\(noun).tint, spectrum.lookup(density), \(mark)Gain);"]
        case 1:
            r=["template <typename T, size_t N = \(a)>","auto project\(name)(const Matrix<T,N>& \(argument)) {",head,
               "    const auto basis = qr(\(noun).transpose() * \(noun));",
               "    auto weights = diagonal<N>(T(\(gain)));",
               "    weights[\(b)] += clamp(T(\(q)), T(-1), T(1));",
               "    return basis.Q * weights * adjoint(basis.Q);"]
        case 2:
            r=["void integrate\(name)(const Field& \(argument), float dt, State& next) {",head,f,
               "    for (auto& p : next.particles.subspan(\(b), \(a))) {",
               "        const Vec3 dv = \(noun).gradient(p.position) * dt;",
               "        p.velocity = fma(dv, \(mark)Gain, p.velocity);",
               "        p.position += p.velocity * dt;", "    }"]
        case 3:
            r=["auto pack\(name)(const Bus& \(argument), TimePoint tick) -> Frame {",head,
               "    Header h { .slot = \(b), .sequence = \(index), .stamp = tick };",
               "    auto samples = quantize(\(noun).take(\(a)), \(gain)f);",
               "    h.length = static_cast<uint16_t>(samples.size_bytes());",
               "    return Frame::compose(h, samples, Tag{0x\(key)}, TransportOptions{ .format = Format::F16, .clock = Clock::Frame, .lanes = \(b) });"]
        case 4:
            r=["struct \(name) final : SignalStage {","    float evaluate(const Spectrum& \(argument)) const override {",
               "        const auto range = \(argument).bins().subspan(\(b), \(a));",
               "        const auto power = transform_reduce(range, 0.0f, plus{}, square{});",
               "        const float rms = sqrt(power / range.size());",
               "        return log1p(rms * \(gain)f);","    }"]
        case 5:
            r=["auto align\(name)(const Optics& \(argument), const Pose& previous) {",head,
               "    const auto ray = unproject(\(noun).origin, calibration.inverse());",
               "    auto [axis, angle] = shortestRotation(previous.normal, ray);",
               "    const auto pose = quaternion(axis, angle * \(gain)f);",
               "    return Pose { pose * previous.normal, \(noun).center };"]
        case 6:
            r=["[[nodiscard]] Curve fit\(name)(const Series& \(argument)) {",head,
               "    Curve result { .tension = \(gain)f };",
               "    for (auto [lo, hi] : adjacent_pairs(\(noun).knots())) {",
               "        result.push(cubic(lo, hi, \(q)f, \(noun).slopeAt(hi)));",
               "    }","    return result.normalized(\(a));"]
        case 7:
            r=["void dispatch\(name)(const Device& \(argument), RenderGraph& graph) {",head,
               "    graph.enqueue(\"\(tag).\(key)\", [=](ComputePass& pass) {",
               "        pass.bind(\(b), \(noun).image());",
               "        pass.setUniform(Exposure { .scale = \(gain)f, .bias = \(q)f, .reference = toneMap(\(noun).average(), Curve::Filmic) });",
               "        pass.dispatch(ceilDiv(\(noun).extent(), Tile{\(a), \(b)}));",
               "    });"]
        case 8:
            r=["auto resample\(name)(const Wave& \(argument), double phase) {",head,
               "    const auto width = \(noun).size();",
               "    const auto cursor = wrap(phase * width + \(q), width);",
               "    const auto i = static_cast<size_t>(cursor);",
               "    return lerp(\(noun)[i], \(noun)[(i + 1) % width], fract(cursor));"]
        case 9:
            r=["auto predict\(name)(const Model& \(argument), Vector x, Matrix P) {",head,
               "    const Matrix F = \(noun).jacobian(x, \(gain));",
               "    const Matrix Q = diagonal(P.rows(), \(gain)e-3);",
               "    Vector y = \(argument).observe(x) - F * x;",
               "    return Prediction { F * x + y, F * P * transpose(F) + Q };"]
        case 10:
            r=["std::optional<Hit> trace\(name)(const Scene& \(argument), Ray ray) {",head,
               "    auto interval = intersect(ray, \(noun).bounds());",
               "    if (!interval || interval->length() < \(gain)f) return std::nullopt;",
               "    const auto depth = march(ray, *interval, MarchConfig{ .steps = \(a), .epsilon = \(gain)e-4f, .policy = Sampling::Adaptive });",
               "    return Hit { ray.at(depth), \(noun).normalAt(ray.at(depth)) };"]
        default:
            r=["void update\(name)(const Telemetry& \(argument), Timeline& chart) {",head,
               "    const auto median = percentile(\(noun), 0.50);",
               "    const auto spread = percentile(\(noun), \(gain)) - median;",
               "    chart.append(\(index), {median, spread}, Metric::\(subject), PlotOptions{ .interval = \(b)ms, .decay = \(gain)f, .mode = Plot::Windowed });",
               "    chart.trimTo(\(a));"]
        }
        if index % 33 == 1 {
            let metadata = "   //  \(tag) / sample[\(b)]  ·  \(subject).\(family)   ·   t+\(a).\(pick(900)+100) ms"
            if let i=r.indices.filter({r[$0].count<85 && r[$0].hasSuffix(";")}).max(by:{r[$0].count<r[$1].count}) {r[i]+=metadata}
        }
        // Vary paragraph lengths. Keep the same total number of lines per page.
        return [header]+r+[(variant==4 ? "};" : "}")+"  // \(name)",""]
    }
}

// One continuous editor surface shared by the live overlay and the waiting stage.
// Numbers and source order are absolute. Only pages leaving the viewport are recycled.
final class EditorFeed {
    let layer=CALayer()
    private let seed=UInt64.random(in:0...UInt64.max)
    private let font=NSFont.monospacedSystemFont(ofSize:10.5,weight:.regular)
    private var pages=[EditorPage]()
    private var lastSize=CGSize.zero
    private var night=false
    private var position=0.0, time=0.0
    private var ink=[NSColor]()
    init(){layer.masksToBounds=true;style(false)}
    func style(_ dark:Bool) {
        guard ink.isEmpty || dark != night else{return}
        night=dark
        ink=dark
          ? [NSColor(srgbRed:0.79,green:0.56,blue:1,alpha:1),NSColor(srgbRed:0.25,green:0.96,blue:0.60,alpha:1)]
          : [NSColor(srgbRed:0.36,green:0.03,blue:0.69,alpha:1),NSColor(srgbRed:0.00,green:0.40,blue:0.19,alpha:1)]
        for page in pages {page.serial = -1}
        advance(position,clock:time)
    }
    func layout(_ bounds:CGRect) {
        guard bounds.width>0,bounds.height>0,bounds.size != lastSize else{return}
        lastSize=bounds.size
        layer.frame=bounds
        let count=Int(ceil(bounds.height/EditorPage.height))+1
        while pages.count>count {pages.removeLast().removeFromSuperlayer()}
        while pages.count<count {
            let p=EditorPage();pages.append(p);layer.addSublayer(p)
        }
        for p in pages {p.serial = -1}
        advance(position,clock:time)
    }
    func advance(_ distance:Double,clock:Double) {
        position=max(0,distance);time=clock
        guard !pages.isEmpty else{return}
        let pitch=EditorPage.height,first=Int(floor(position/pitch))
        let shift=position-Double(first)*pitch
        for slot in pages.indices {
            let serial=first+slot, page=pages[serial%pages.count]
            let y=lastSize.height+shift-CGFloat(slot+1)*pitch
            page.frame=CGRect(x:0,y:y,width:lastSize.width,height:pitch)
            if page.serial != serial { page.configure(serial,seed:seed,font:font,palette:ink) }
            if page.instrument.frame.offsetBy(dx:0,dy:y).intersects(layer.bounds) {
                page.instrument.tick(time)
            }
        }
    }
}

private final class EditorPage:CALayer {
    static let height=594.0
    var serial = -1
    let instrument=Scope()
    private var lines=[CATextLayer]()
    func configure(_ n:Int,seed:UInt64,font:NSFont,palette:[NSColor]) {
        serial=n
        if lines.isEmpty {
            for _ in 0..<33 {
                let text=CATextLayer()
                text.contentsScale=2; text.isWrapped=false
                addSublayer(text);lines.append(text)
            }
            addSublayer(instrument)
        }
        var rng=Fiction(seed,0,n)
        var source=[String](),deck=Array(0..<12)
        var cut=0
        let breakAfter=1+rng.pick(2)
        for block in 0..<3 {
            let kind=deck.remove(at:rng.pick(deck.count))
            source+=rng.block(kind,index:n*33+source.count+1)
            if block+1==breakAfter {cut=source.count}
        }
        if source.count<32 {
            source.append("// t+\(n*937+151).\(rng.hex(3))   buffer[\(rng.pick(64))]   \(rng.one("residual projection flux variance")) = \(rng.value())    |    batch 0x\(rng.hex(6))")
        }
        while source.count<33 {source.append("")}
        let small=bounds.width<520
        let face=small ? NSFont.monospacedSystemFont(ofSize:9,weight:.regular):font
        var stripe=n
        for (i,line) in lines.enumerated() {
            let row=source[i]
            let y=Self.height-Double(i+1)*14-(i>=cut ? 132:0)
            line.frame=CGRect(x:small ? 3:12,y:y,width:min(1180,bounds.width-(small ? 3:12)),height:14)
            let num=String(format:"%5d  ",Int32((n*33+i)%99999+1))
            let s=NSMutableAttributedString(string:num,attributes:[.font:face,.foregroundColor:palette[0].withAlphaComponent(0.65)])
            if !row.isEmpty {
                s.append(NSAttributedString(string:row,attributes:[.font:face,.foregroundColor:palette[stripe%2]]))
                stripe+=1
            }
            line.string=s
        }
        let x:CGFloat=small ? 41:56
        instrument.frame=CGRect(x:x,y:Self.height-Double(cut)*14-125,width:min(970,max(160,bounds.width-x-18)*0.89),height:116)
        instrument.configure(n,stamp:rng.hex(4),palette:palette)
    }
}


// Thin vector traces; only visible scopes need a new path, at most twelve times/sec.
private final class Scope:CALayer {
    private let grid=CAShapeLayer(),trace=CAShapeLayer(),secondary=CAShapeLayer()
    private let fill=CAShapeLayer(),progress=CAShapeLayer(),dot=CAShapeLayer()
    private let title=CATextLayer(),value=CATextLayer(),formula=CATextLayer(),command=CATextLayer()
    private var mode=0, serial=0, lastTick = -1
    private var channel="",unit="",label="",expression=""
    private var plot:CGRect {CGRect(x:0,y:34,width:bounds.width-2,height:61)}
    func configure(_ n:Int,stamp:String,palette:[NSColor]) {
        serial=n; mode=n%4;lastTick = -1
        let w=bounds.width
        if sublayers==nil || sublayers!.isEmpty {
            for s in [grid,fill,secondary,trace,progress,dot] {
                s.contentsScale=2;s.fillColor=nil;s.lineJoin = .round;s.lineWidth=1.15
                addSublayer(s)
            }
            for t in [title,value,formula,command] {
                t.contentsScale=2;t.font=NSFont.monospacedSystemFont(ofSize:10,weight:.medium);t.fontSize=10
                addSublayer(t)
            }
        }
        for s in [grid,fill,secondary,trace,progress,dot] {s.frame=bounds}
        let purple=palette[0].cgColor,green=palette[1].cgColor
        trace.strokeColor=green;secondary.strokeColor=purple;secondary.opacity=0.78
        fill.fillColor=green;fill.opacity=mode==1 ? 0.80:0.12
        grid.strokeColor=purple;grid.opacity=0.46;grid.lineWidth=0.6
        progress.strokeColor=green;progress.lineWidth=2.4
        dot.fillColor=purple
        title.foregroundColor=purple;value.foregroundColor=green
        command.foregroundColor=purple;formula.foregroundColor=green
        value.alignmentMode = .right
        let cols=max(5,Int(w/46))
        let p=CGMutablePath()
        func segment(_ x:CGFloat,_ y:CGFloat,_ xx:CGFloat,_ yy:CGFloat){
            p.move(to:CGPoint(x:x,y:y));p.addLine(to:CGPoint(x:xx,y:yy))
        }
        for i in 0...cols {
            let x=plot.width*CGFloat(i)/CGFloat(cols)
            segment(x,plot.minY,x,i%3==0 ? plot.maxY:plot.minY+4)
            segment(x,plot.midY-2,x,plot.midY+2)
        }
        for i in 0...4 {
            let y=plot.minY+plot.height*CGFloat(i)/4
            segment(0,y,i%2==0 ? plot.width:5,y)
        }
        segment(0,6,plot.width,6);grid.path=p
        title.frame=CGRect(x:0,y:99,width:w-102,height:15)
        value.frame=CGRect(x:w-102,y:99,width:100,height:15)
        formula.frame=CGRect(x:0,y:12,width:w,height:15)
        command.frame=CGRect(x:max(0,w-190),y:12,width:188,height:15)
        command.alignmentMode = .right
        command.isHidden=w<505
        let names=["OSC / PHASE","FFT / BANDS","STATE / DRIFT","PULSE / DELTA"]
        channel=names[mode]
        title.string="▸ \(channel)   ∕   CH.\(stamp)   ·   \(cols*8) samples"
        label=["phase.lock","spectrum.bin","state.predict","pulse.align"][mode]+"("+stamp+")"
        expression=["x(t) = A sin(ωt + φ)","Sₖ = |Σ xₙ exp(−iωₖ n)|²","x̂ = F x + K(y − Hx)","Δp = ∫ a(τ) dτ"][mode]
        unit=["rad","dB","μm","ms"][mode]
    }
    func tick(_ time:Double) {
        let tick=Int(time*12)
        guard tick != lastTick else{return}
        lastTick=tick
        let t=Double(tick)/12+Double(serial)*1.87
        let box=plot, w=box.width
        let path=CGMutablePath(),aux=CGMutablePath(),area=CGMutablePath()
        let count=mode==1 ? max(21,Int(w/9)):mode==2 ? max(10,Int(w/35)):max(65,Int(w/3))
        var peak=CGPoint.zero,metric=0.0
        for j in 0...count {
            let u=Double(j)/Double(count),x=u*w
            let z=2*Double.pi*u
            var a=0.0,b=0.0
            switch mode {
            case 0:
                let envelope=0.58+0.34*sin(1.8*z-0.9*t)
                a=sin(5*z+t*2.2)*envelope+0.07*cos(17*z+t)
                b=0.46*cos(3*z-1.55*t)
            case 1:
                let energy=0.55*exp(-pow((u-0.25-0.12*sin(t))*6,2))+0.27*exp(-pow((u-0.70)*9,2))
                let h=0.09+energy*(0.81+0.30*sin(z*13+t*3.4))+0.11*abs(sin(z*7+t))
                let dx=w/Double(count+1)
                area.addRect(CGRect(x:Double(j)*dx+1,y:box.minY,width:dx-2,height:h*box.height))
                a=2*h-1;b=2*energy-0.43
            case 2:
                a=0.39*sin(z*1.7+t)+0.33*cos(z*3.4-0.7*t)+0.22*sin(z*7.3+t*1.3)
                b=0.4*sin(z*1.7+t)
            default:
                let phase=(u*3+t*0.37).truncatingRemainder(dividingBy:1)
                a=0.77*exp(-pow((phase-0.41)*23,2))-0.48*exp(-pow((phase-0.47)*19,2))+0.14*sin(z*6+t)
                b=0.35*cos(z*2-0.74*t)+0.11*sin(z*9+t)
            }
            let p=CGPoint(x:x,y:box.midY+a*box.height*0.46)
            let q=CGPoint(x:x,y:box.midY+b*box.height*0.46)
            if j==0 {path.move(to:p);aux.move(to:q)}
            else {path.addLine(to:p);aux.addLine(to:q)}
            if p.y>peak.y {peak=p}
            metric+=a*a
        }
        if mode != 1 {
            area.addPath(path)
            area.addLine(to:CGPoint(x:w,y:box.minY));area.addLine(to:CGPoint(x:0,y:box.minY));area.closeSubpath()
        }
        trace.path=mode==1 ? nil:path;secondary.path=aux;fill.path=area
        dot.path=CGPath(ellipseIn:CGRect(x:peak.x-2.5,y:peak.y-2.5,width:5,height:5),transform:nil)
        let fraction=min(1,t.truncatingRemainder(dividingBy:11.5)/10.5)
        let bar=CGMutablePath();bar.move(to:CGPoint(x:0,y:6));bar.addLine(to:CGPoint(x:w*fraction,y:6))
        progress.path=bar
        value.string=String(format:"%05.2f  %3d%%",sqrt(metric/Double(count+1))*10,Int32(fraction*100))
        formula.string=expression+String(format:"   ·   RMS %.4f ",sqrt(metric/Double(count+1)))+unit
        let cmd="› "+label
        let typed=String(cmd.prefix(Int(fraction*110)))
        if command.string as? String != typed {command.string=typed}
    }
}

// Only the decoded HEVC frame is used. No access to the window behind us.
private final class PortraitInk {
    private let lock=NSLock()
    private var dark=false
    func select(_ mode:Bool) { lock.lock();dark=mode;lock.unlock() }
    func apply(_ frame:CIImage)->CIImage {
        lock.lock();let night=dark;lock.unlock()
        // Scale alpha with linear luminance, then restore the native edge coverage.
        let gain:CGFloat = night ? 0.88 : -0.98
        let bias:CGFloat = night ? 0.12 : 1
        let ink=frame.applyingFilter("CIColorMatrix",parameters:[
            "inputAVector":CIVector(x:0.2126*gain,y:0.7152*gain,z:0.0722*gain,w:0),
            "inputBiasVector":CIVector(x:0,y:0,z:0,w:bias)])
        return ink.applyingFilter("CISourceInCompositing",parameters:[kCIInputBackgroundImageKey:frame]).cropped(to:frame.extent)
    }
}

// NSMenu owns the tracking loop. Keep pointer events on this slider, including
// when a drag leaves its row. Keyboard and accessibility remain NSSlider actions.
final class MenuOpacitySlider:NSSlider {
    override func acceptsFirstMouse(for event:NSEvent?)->Bool { true }
    override func hitTest(_ point:NSPoint)->NSView? {
        guard isEnabled, !isHiddenOrHasHiddenAncestor, let parent=superview,
              bounds.contains(convert(point,from:parent)) else { return nil }
        return self
    }
    override func mouseDown(with down:NSEvent) {
        guard isEnabled, let host=window, let cell=cell as? NSSliderCell else {return}
        let thumb=cell.knobRect(flipped:isFlipped)
        let travel=max(1,bounds.width-thumb.width)
        let start=convert(down.locationInWindow,from:nil)
        let grab=thumb.contains(start) ? start.x-thumb.midX : 0
        func move(_ event:NSEvent) {
            let x=convert(event.locationInWindow,from:nil).x-grab
            let unit=min(1,max(0,(x-bounds.minX-thumb.width/2)/travel))
            let fraction=userInterfaceLayoutDirection == .rightToLeft ? 1-unit:unit
            let amount=(minValue+fraction*(maxValue-minValue)).rounded()
            guard amount != doubleValue else{return}
            doubleValue=amount
            sendAction(action,to:target)
        }
        move(down)
        while window === host && isEnabled {
            guard let e=host.nextEvent(matching:[.leftMouseDragged,.leftMouseUp],
                  until:Date(timeIntervalSinceNow:0.12),inMode:.eventTracking,dequeue:true) else {
                if NSEvent.pressedMouseButtons & 1 == 0 {break}
                continue
            }
            guard window === host else{break}
            move(e)
            if e.type == .leftMouseUp {break}
        }
    }
}

final class OpacityRow:NSView {
    override func acceptsFirstMouse(for event:NSEvent?)->Bool { true }
    let control=MenuOpacitySlider(value:0,minValue:0,maxValue:100,target:nil,action:nil)
    let valueLabel=NSTextField(labelWithString:"")
    private let onChange:(Int)->Void
    init(_ name:String,value:Int,apply:@escaping (Int)->Void) {
        onChange=apply
        super.init(frame:NSRect(x:0,y:0,width:248,height:53))
        let label=NSTextField(labelWithString:name)
        label.frame=NSRect(x:16,y:29,width:154,height:19)
        label.font=NSFont.menuFont(ofSize:13)
        valueLabel.frame=NSRect(x:175,y:29,width:56,height:19)
        valueLabel.font=NSFont.monospacedDigitSystemFont(ofSize:12,weight:.medium)
        valueLabel.alignment = .right
        control.frame=NSRect(x:13,y:5,width:222,height:22)
        control.setAccessibilityLabel(name)
        control.target=self
        control.action = #selector(moved)
        control.isContinuous=true
        for item in [label,valueLabel,control] as [NSView] {addSubview(item)}
        refresh(value)
    }
    required init?(coder:NSCoder){fatalError()}
    func refresh(_ value:Int){
        control.integerValue=value
        valueLabel.stringValue="\(value)%"
    }
    @objc private func moved(){
        let value=Int(control.doubleValue.rounded())
        valueLabel.stringValue="\(value)%"
        onChange(value)
    }
    func append(to menu:NSMenu) {
        let item=NSMenuItem()
        item.view=self
        menu.addItem(item)
    }
}

