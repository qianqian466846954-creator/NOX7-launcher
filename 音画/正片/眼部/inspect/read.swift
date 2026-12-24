import Foundation
import CoreGraphics
import ImageIO
let src = CGImageSourceCreateWithURL(URL(fileURLWithPath:"inspect/eye.png") as CFURL,nil)!
let im = CGImageSourceCreateImageAtIndex(src,0,nil)!
let w = im.width,h = im.height
var p = [UInt8](repeating:0,count:w*h*4)
let color=CGColorSpace(name: CGColorSpace.sRGB)!
let ctx=CGContext(data:&p,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:color,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.draw(im,in:CGRect(x:0,y:0,width:w,height:h))
let data = Data(p)
try! data.write(to:URL(fileURLWithPath:"inspect/eye.rgba"))
for x in stride(from:0,to:w,by:20){
 for y in stride(from:0,to:h,by:1){
  if x % 100 == 0 || y%4==0 {
  let k = (w*y+x)*4
  p[k] = UInt8(Double(p[k])*0.6)
  p[k+1] = 246
  p[k+2] = 230
  }
 }
}
for y in stride(from:0,to:h,by:20){
 for x in stride(from:0,to:w,by:1){
  if y % 100 == 0 || x%4==0 {
  let k = (w*y+x)*4
  p[k] = UInt8(Double(p[k])*0.6)
  p[k+1] = 246
  p[k+2] = 230
  }
 }
}
let dest=CGImageDestinationCreateWithURL(URL(fileURLWithPath:"inspect/grid.png") as CFURL,"public.png" as CFString,1,nil)!
CGImageDestinationAddImage(dest,ctx.makeImage()!,nil)
CGImageDestinationFinalize(dest)
