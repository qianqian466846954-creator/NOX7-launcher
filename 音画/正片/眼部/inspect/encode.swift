import Foundation
import CoreGraphics
import ImageIO
let w=920, h=760
let space=CGColorSpace(name:CGColorSpace.sRGB)!
for path in CommandLine.arguments.dropFirst() {
 let d=try! Data(contentsOf: URL(fileURLWithPath:path))
 let p=CGDataProvider(data:d as CFData)!
 let im=CGImage(width:w,height:h,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:w*4,space:space,bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.last.rawValue),provider:p,decode:nil,shouldInterpolate:true,intent:.defaultIntent)!
 let out=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path.replacingOccurrences(of:".raw",with:".png")) as CFURL,"public.png" as CFString,1,nil)!
 CGImageDestinationAddImage(out,im,nil);CGImageDestinationFinalize(out)
}
