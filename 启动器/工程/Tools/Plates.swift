import AppKit
// A soft-edged holdout follows the actual F749 player. Only the static text is
// retained. The logo, portrait, and background use separate time-aligned layers.
let dir=URL(fileURLWithPath:"Media",isDirectory:true)
let src=CGImageSourceCreateWithURL(dir.appendingPathComponent("type.png") as CFURL,nil)!
let image=CGImageSourceCreateImageAtIndex(src,0,nil)!
let w=1920,h=2160
precondition(image.width==3840 && image.height==h)
let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.draw(image,in:CGRect(x:0,y:0,width:3840,height:h))
let ptr=c.data!.assumingMemoryBound(to:UInt8.self)
var hold=[UInt8](repeating:0,count:w*h*4)
for y in 4..<(h-4) {
    for x in 4..<(w-4) {
        let i=4*(y*w+x)
        guard ptr[i+3]>12 else {continue}
        for dy in -4...4 {for dx in -4...4 {
            let q=i+3+4*(dy*w+dx)
            hold[q]=max(hold[q],max(abs(dy),abs(dx))==4 ? 128:255)
        }}
    }
}
try hold.withUnsafeMutableBytes { b in
    let out=CGContext(data:b.baseAddress,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    let data=NSBitmapImageRep(cgImage:out.makeImage()!).representation(using:.png,properties:[:])!
    try data.write(to:dir.appendingPathComponent("hold.png"))
}
