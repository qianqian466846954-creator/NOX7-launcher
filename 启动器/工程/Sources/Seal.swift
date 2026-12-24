import Foundation

// Uniform angular samples over the half-open 12-beat loop plus its endpoint.
// The first entry is the original orientation. The input is clockwise, unwrapped.
struct SealMap:Decodable {
    let degrees:[Double]
    let samples:Double
    let source:String
    static func read(_ url:URL)throws->SealMap {
        let curve=try JSONDecoder().decode(SealMap.self,from:Data(contentsOf:url))
        let d=curve.degrees
        guard abs(curve.samples-48000*720/121.0)<0.01,d.count>=181,abs(d[0])<0.001,
              let last=d.last, last>0, abs(last/60-(last/60).rounded())<0.0001,
              zip(d,d.dropFirst()).allSatisfy({$1 >= $0 && ($1-$0)*Double(d.count-1)/5.950414<620})
              else {throw Issue("Logo 曲线必须按 12 拍顺时针采样且含闭合终点")}
        return curve
    }
    func angle(_ elapsed:Double)->Double {
        let t=elapsed*48000/samples
        let turn=floor(t), f=t-turn
        let n=degrees.count-1
        let x=f*Double(n)
        let i=min(n-1,Int(x)),u=x-Double(i)
        let d=degrees[i+1]-degrees[i]
        let w:Double
        if i==0 { w = u*u*(2-u) }
        else if i==n-1 { w = 1-(1-u)*(1-u)*(1+u) }
        else { w=u }
        return turn*degrees[n]+degrees[i]+w*d
    }
}
