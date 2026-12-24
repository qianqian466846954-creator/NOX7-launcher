import Foundation
import AVFoundation
for name in CommandLine.arguments.dropFirst() {
    let url=URL(fileURLWithPath:"交付/"+name)
    let a=AVURLAsset(url:url,options:[AVURLAssetPreferPreciseDurationAndTimingKey:true])
    let t=a.tracks(withMediaType:.video).first!
    let n:Int64=name=="dna.mov" ? 48:180
    print(name,t.naturalSize,t.nominalFrameRate,a.duration,t.minFrameDuration,t.hasMediaCharacteristic(.containsAlphaChannel))
    precondition(CMTimeCompare(a.duration, CMTime(value:4*n,timescale:121))==0)
    if name.hasSuffix("mov") {precondition(t.hasMediaCharacteristic(.containsAlphaChannel))}
    let generator=AVAssetImageGenerator(asset:a)
    generator.requestedTimeToleranceAfter = .zero
    generator.requestedTimeToleranceBefore = .zero
    var now=CMTime.zero
    for i in [0,n-1] {
        let time=CMTime(value:i*4,timescale:121)
        let img=try generator.copyCGImage(at:time,actualTime:&now)
        print(i,img.width,img.height,img.alphaInfo.rawValue,now)
        precondition(now==time)
    }
}
