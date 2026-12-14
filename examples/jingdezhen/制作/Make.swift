import AppKit
import CoreText
import Metal
import Foundation
let dev=MTLCreateSystemDefaultDevice()!,queue=dev.makeCommandQueue()!
let args=CommandLine.arguments,w=Int(args[1])!,h=w*9/16,step=Int(args[2])!
let lib=try dev.makeLibrary(source:String(contentsOfFile:"Porcelain.metal",encoding:.utf8),options:nil)
func pipeline(_ v:String,_ f:String,_ add:Bool=false) throws ->MTLRenderPipelineState{
 let p=MTLRenderPipelineDescriptor()
 p.vertexFunction=lib.makeFunction(name:v)
 p.fragmentFunction=lib.makeFunction(name:f)
 let c=p.colorAttachments[0]!
 c.pixelFormat = .bgra8Unorm
 if v != "full"{
 c.isBlendingEnabled=true;c.sourceRGBBlendFactor = .sourceAlpha
 c.destinationRGBBlendFactor = add ? .one:.oneMinusSourceAlpha
 c.destinationAlphaBlendFactor = .one;c.sourceAlphaBlendFactor = .zero
 }
 return try dev.makeRenderPipelineState(descriptor:p)
}
let scene=try pipeline("full","world"),bottle=try pipeline("meiping","glaze"),sparks=try pipeline("emit","firefly",true),caption=try pipeline("words","ink")
func tex(_ x:Int,_ y:Int,_ fmt:MTLPixelFormat = .bgra8Unorm)->MTLTexture{
 let d=MTLTextureDescriptor.texture2DDescriptor(pixelFormat:fmt,width:x,height:y,mipmapped:false)
 d.storageMode = .shared;d.usage=[.shaderRead,.renderTarget]
 return dev.makeTexture(descriptor:d)!
}
let space=CGColorSpace(name:CGColorSpace.sRGB)!
func paint(_ tx:MTLTexture, _ body:(CGContext)->Void){
 let x=tx.width,y=tx.height
 let c=CGContext(data:nil,width:x,height:y,bitsPerComponent:8,bytesPerRow:4*x,space:space,bitmapInfo:CGImageAlphaInfo.premultipliedFirst.rawValue|CGBitmapInfo.byteOrder32Little.rawValue)!
 c.clear(CGRect(x:0,y:0,width:x,height:y));body(c)
 tx.replace(region:MTLRegionMake2D(0,0,x,y),mipmapLevel:0,withBytes:c.data!,bytesPerRow:x*4)
}
let target=tex(w,h)
let dir="../4K无字底稿/"
var textures=[MTLTexture]()
for file in try FileManager.default.contentsOfDirectory(atPath:dir).filter({$0.hasSuffix(".png")}).sorted(){
 autoreleasepool{
 let img=CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath:dir+file) as CFURL,nil)!,0,nil)!
 let tx=tex(3840,2160)
 paint(tx){c in c.draw(img,in:CGRect(x:0,y:0,width:3840,height:2160))}
 textures.append(tx)
 }
}
let fontURL=URL(fileURLWithPath:"brush.ttf") as CFURL
let desc=(CTFontManagerCreateFontDescriptorsFromURL(fontURL) as! [CTFontDescriptor])[0]
let titles=[("青花 · 一滴入画","COBALT  ·  A SINGLE DROP"),("瑶里 · 桥影","YAOLI  ·  THE STONE ARCH"),("御窑 · 砖与光","IMPERIAL KILN MUSEUM"),("窑火 · 成瓷","PORCELAIN  ·  BORN OF FIRE"),("景德镇","J I N G D E Z H E N")]
for (i,pair) in titles.enumerated(){
 let title=tex(1920,600)
 paint(title){c in
  let last=i==4,dark=i==0
  func label(_ text:String,_ font:CTFont,_ spacing:CGFloat,_ y:CGFloat,_ color:CGColor){
   let line=CTLineCreateWithAttributedString(NSAttributedString(string:text,attributes:[.font:font,.foregroundColor:color,.kern:spacing]))
   let b=CTLineGetBoundsWithOptions(line,.useGlyphPathBounds)
   c.textPosition=CGPoint(x:960-b.midX,y:y-b.midY);CTLineDraw(line,c)
  }
  let white=CGColor(red:1,green:0.974,blue:0.893,alpha:1)
  let color=dark ? CGColor(red:0.028,green:0.133,blue:0.31,alpha:1) : white
  let gold=CGColor(red:1,green:0.826,blue:0.537,alpha:1)
  c.setShadow(offset:CGSize(width:0,height:-4),blur:14,color:CGColor(gray:dark ? 1:0,alpha:0.82))
  label(pair.0,last ? CTFontCreateWithFontDescriptor(desc,282,nil) : CTFontCreateWithName("SongtiSC-Bold" as CFString,105,nil),last ? 15:5,last ? 390:365,color)
  label(pair.1,CTFontCreateWithName("AvenirNext-Medium" as CFString,last ? 58:45,nil),last ? 9:10,last ? 168:223,last ? gold:color)
  if last{label("一   滴   青   花",CTFontCreateWithName("SongtiSC-Regular" as CFString,54,nil),7,51,white)}
 }
 textures.append(title)
}
let bytes=UnsafeMutableRawPointer.allocate(byteCount:w*h*4,alignment:4096)
let pass=MTLRenderPassDescriptor()
pass.colorAttachments[0].texture=target;pass.colorAttachments[0].loadAction = .clear;pass.colorAttachments[0].storeAction = .store
for k in stride(from:args.count>3 ? Int(args[3])!:0,to:390,by:step){
 autoreleasepool{
 let cmd=queue.makeCommandBuffer()!,enc=cmd.makeRenderCommandEncoder(descriptor:pass)!
 var t=Float(k)/30
 enc.setVertexBytes(&t,length:4,index:0);enc.setFragmentBytes(&t,length:4,index:0)
 for (j,m) in textures.enumerated(){enc.setFragmentTexture(m,index:j)}
 func draw(_ ps:MTLRenderPipelineState,_ nn:Int){
 enc.setRenderPipelineState(ps)
 enc.drawPrimitives(type:.triangle,vertexStart:0,vertexCount:nn)
 }
 draw(scene,3)
 if t>9.08 {draw(bottle,352*288*6)}
 if t>2.30 {draw(sparks,1100*6)}
 draw(caption,6*5)
 enc.endEncoding();cmd.commit();cmd.waitUntilCompleted()
 if let e=cmd.error{fatalError(e.localizedDescription)}
 target.getBytes(bytes,bytesPerRow:w*4,from:MTLRegionMake2D(0,0,w,h),mipmapLevel:0)
 fwrite(bytes,4,w*h,stdout)
 if k%30==0{fputs("sec \(k/30)\n",stderr)}
 }
}
