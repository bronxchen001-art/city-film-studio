#import <Foundation/Foundation.h>
#import <VideoToolbox/VideoToolbox.h>
static CVPixelBufferRef buf(int w,int h) {
 CVPixelBufferRef p=NULL;int r=CVPixelBufferCreate(kCFAllocatorDefault,w,h,kCVPixelFormatType_64RGBAHalf,(__bridge CFDictionaryRef)@{(id)kCVPixelBufferIOSurfacePropertiesKey:@{},(id)kCVPixelBufferMetalCompatibilityKey:@YES},&p);
 if(r)exit(8);return p;
}
static void io(CVPixelBufferRef p,int out){
 int w=CVPixelBufferGetWidth(p),h=CVPixelBufferGetHeight(p);
 CVPixelBufferLockBaseAddress(p,0);unsigned char *b=CVPixelBufferGetBaseAddress(p);int pitch=CVPixelBufferGetBytesPerRow(p);
 for(int y=0;y<h;y++){
  __fp16 *a=(__fp16*)(b+pitch*y);unsigned char row[w*4];
  if(!out&&fread(row,4,w,stdin)!=w)exit(9);
  for(int i=0;i<w*4;i++)if(out)row[i]=(unsigned char)fmaxf(0,fminf(255,a[i]*255.f+.5f));else a[i]=row[i]/255.f;
  if(out)fwrite(row,4,w,stdout);
 }
 CVPixelBufferUnlockBaseAddress(p,0);
}
static VTFrameProcessorFrame *frame(CVPixelBufferRef p){return [[VTFrameProcessorFrame alloc]initWithBuffer:p presentationTimeStamp:CMTimeMake(0,24)];}
int main(){@autoreleasepool{
VTSuperResolutionScalerConfiguration *cfg=[[VTSuperResolutionScalerConfiguration alloc]initWithFrameWidth:1672 frameHeight:940 scaleFactor:4 inputType:2 usePrecomputedFlow:NO qualityPrioritization:1 revision:1];
if(cfg.configurationModelStatus!=2){NSLog(@"pending %.2f",cfg.configurationModelPercentageAvailable);return 2;}
VTFrameProcessor *proc=[VTFrameProcessor new]; NSError *err=nil;
if(![proc startSessionWithConfiguration:cfg error:&err]){NSLog(@"%@",err);return 3;}
CVPixelBufferRef a=buf(1672,940),b=buf(6688,3760);io(a,0);
VTSuperResolutionScalerParameters *params=[[VTSuperResolutionScalerParameters alloc]initWithSourceFrame:frame(a) previousFrame:nil previousOutputFrame:nil opticalFlow:nil submissionMode:1 destinationFrame:frame(b)];
if(![proc processWithParameters:params error:&err]){NSLog(@"%@",err);return 4;}
io(b,1);[proc endSession];CVPixelBufferRelease(a);CVPixelBufferRelease(b);
}}
