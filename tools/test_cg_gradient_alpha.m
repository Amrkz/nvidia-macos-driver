/* test_cg_gradient_alpha.m - Core Graphics gradients on an accelerated IOSurface context never leave premultiplied colour above
   alpha (the yellow specks in Safari when a canvas gradient becomes a WebGL texture; see nvmtl_ca_shading_clamp).
   Build and run on a machine with the driver installed:
     clang -fobjc-arc -framework Foundation -framework CoreGraphics -framework IOSurface tools/test_cg_gradient_alpha.m -o /tmp/t && /tmp/t
   Exit status 0 when no pixel has colour above alpha. NVMTL_PROCESS_ENV=1 NVMTL_NO_SHADING_CLAMP=1 shows the unfixed count. */
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <IOSurface/IOSurface.h>
#include <stdio.h>
extern CGContextRef CGIOSurfaceContextCreate(IOSurfaceRef, size_t, size_t, size_t, size_t, CGColorSpaceRef, CGBitmapInfo);
extern void CGContextDrawConicGradient(CGContextRef, CGGradientRef, CGPoint, CGFloat) __attribute__((weak_import));
// usage: test [kind 0..3] : 14 overlapping clipped gradients of one kind on an accelerated IOSurface context; counts premultiplied colour above alpha
static void draw(CGContextRef c, CGColorSpaceRef cs, int kind) {
  for(int i=0;i<14;i++){ CGFloat x=44+((i*61)%168), y=52+((i*29)%58), r=22+((i*17)%32);
    CGFloat comps[]={1,1,1,.96, 246/255.,250/255.,1,.62, 236/255.,244/255.,252/255.,0}; CGFloat locs[]={0,.55,1};
    CGGradientRef g=CGGradientCreateWithColorComponents(cs,comps,locs,3);
    CGContextSaveGState(c); CGContextAddArc(c,x,y,r,0,2*M_PI,0); CGContextClip(c);
    if (kind == 0) CGContextDrawRadialGradient(c,g,CGPointMake(x,y),0,CGPointMake(x,y),r,0);
    else if (kind == 1) CGContextDrawLinearGradient(c,g,CGPointMake(x-r,y),CGPointMake(x+r,y),0);
    else if (kind == 2) CGContextDrawRadialGradient(c,g,CGPointMake(x-r/3,y-r/4),r/5,CGPointMake(x,y),r,0);
    else if (kind == 3 && CGContextDrawConicGradient) CGContextDrawConicGradient(c,g,CGPointMake(x,y),0.3);
    CGContextRestoreGState(c); CGGradientRelease(g); } }
int main(int argc, char **argv){ @autoreleasepool{ const char *names[] = {"radial","axial","radial (two circles)","conic"};
  CGColorSpaceRef cs=CGColorSpaceCreateWithName(kCGColorSpaceSRGB); int from = argc > 1 ? atoi(argv[1]) : 0, to = argc > 1 ? from : 3, total = 0;
  for(int k=from;k<=to;k++){
    IOSurfaceRef s=IOSurfaceCreate((__bridge CFDictionaryRef)@{(id)kIOSurfaceWidth:@256,(id)kIOSurfaceHeight:@160,(id)kIOSurfaceBytesPerElement:@4,(id)kIOSurfacePixelFormat:@((uint32_t)'BGRA')});
    CGContextRef c=CGIOSurfaceContextCreate(s,256,160,8,32,cs,kCGImageAlphaPremultipliedFirst|kCGBitmapByteOrder32Little);
    draw(c,cs,k); CGContextFlush(c);
    uint8_t *cpu=calloc(256*160,4); CGContextRef b=CGBitmapContextCreate(cpu,256,160,8,1024,cs,kCGImageAlphaPremultipliedFirst|kCGBitmapByteOrder32Little); draw(b,cs,k);
    IOSurfaceLock(s,kIOSurfaceLockReadOnly,NULL); const uint8_t*p=IOSurfaceGetBaseAddress(s); size_t rb=IOSurfaceGetBytesPerRow(s);
    int over=0, overCpu=0, drawn=0, maxo=0; long diff=0; int maxd=0;
    for(int y=0;y<160;y++)for(int x=0;x<256;x++){ const uint8_t*q=p+y*rb+x*4,*r=cpu+y*1024+x*4; if(q[3])drawn++;
      for(int ch=0;ch<3;ch++){ if(q[ch]>q[3]){over++; if(q[ch]-q[3]>maxo)maxo=q[ch]-q[3];} if(r[ch]>r[3])overCpu++; }
      for(int ch=0;ch<4;ch++){ int d=abs(q[ch]-r[ch]); diff+=d; if(d>maxd)maxd=d; } }
    IOSurfaceUnlock(s,kIOSurfaceLockReadOnly,NULL); total += over;
    printf("%-20s drawn %5d px; colour above alpha on the GPU surface: %4d (by at most %d); on a CPU bitmap: %d; GPU vs CPU: mean difference %.2f, largest %d\n",names[k],drawn,over,maxo,overCpu,(double)diff/(256*160*4),maxd);
    CGContextRelease(c); CGContextRelease(b); free(cpu); CFRelease(s); }
  return total ? 1 : 0; }}
