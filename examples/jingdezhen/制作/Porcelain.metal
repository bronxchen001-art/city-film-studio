#include <metal_stdlib>
using namespace metal;
constant float pi=3.14159265;
constant float2 asp=float2(1.77777778,1.);
constant float3 gold=float3(1.,.549,.148);
constant float3 deep=float3(.009,.074,.263);
constant float2 cornerXY[6]={{0,0},{1,0},{0,1},{0,1},{1,0},{1,1}};
constexpr sampler S(coord::normalized,address::clamp_to_edge,filter::linear);
float hash(float2 q){float3 p=fract(q.xyx*float3(.1031,.103,.0973));p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);}
float noise(float2 p){float2 i=floor(p),u=fract(p);u=u*u*(3.-2.*u);return mix(mix(hash(i),hash(i+float2(1,0)),u.x),mix(hash(i+float2(0,1)),hash(i+1.),u.x),u.y);}
float fb(float2 p){float a=0.,s=.51;for(int k=0;k<6;k++){a+=noise(p)*s;p=float2(1.79*p.x-1.131*p.y,1.131*p.x+1.79*p.y)+1.86;s*=.5;}return a;}
float G(float x){return exp(-x*x);}
float B(float2 q){return exp(-dot(q,q));}
float E(float a,float b,float t){return smoothstep(a,b,t);}
float4 screen(float2 p){return float4(p*float2(2,-2)+float2(-1,1),0,1);}
struct Q{float4 pos [[position]];float2 uv;};
vertex Q full(uint n[[vertex_id]]){float2 p=float2(n==1?2:0,n==2?2:0);return {screen(p),p};}
float3 sampleImg(texture2d<float> img,float2 uv){return img.sample(S,uv).rgb;}
float3 bead(float2 p,float3 c,float t){
 // the tip retracts, its liquid neck thins, then gravity accelerates the drop
 float tip=.247-.46*E(.18,.79,t);
 float x=p.x-.5;float b=tip-p.y;
 float wid=.001+.147*max(0.,b)+.031*E(0.,.28,b);
 float br=abs(x*asp.x)/wid;
 float hair=noise(float2(br*104.+b*2.,b*2.8));
 float3 bristles=mix(deep*.44,float3(.368,.281,.176),E(.036,.22,b))*(.47+.7*hair)+G((br-.61)*10.)*.17;
 c=mix(c,bristles,(1.-E(.94,1.014,br))*E(-.01,.004,b));
 float q=saturate((t-.28)/.58),fall=.295+.362*q*q;
 float rad=.039+.022*E(0.,.31,t);
 float2 d=(p-float2(.50,fall))*asp/rad;
 d.y/=(1.12+.17*sin(14.*t));
 float n=length(d);
 if(p.y<fall&&p.y>tip-.001&&t<.44){
  float g=(fall-p.y)/(fall-tip+.0001);
  float w=.79*pow(1.-g,2.)+.041+.09*G((g-.5)*3.);
  n=min(n,abs(d.x)/(w*(1.-E(.23,.44,t))+.0001)+.086);}
 float3 ink=mix(float3(.005,.018,.063),float3(.009,.236,.641),saturate(.33+.55*d.y+.22*d.x));
 ink+=float3(.36,.63,.93)*(.6*G((n-.884)*20.)*E(-.2,1.,d.y)+.49*G((n-.974)*26.));
 ink+=B((d+float2(.34,.49))*float2(3.86,8.3))*1.47+B((d-float2(.66,-.13))*float2(15.,3.3))*.45;
 c*=1.-.32*B((p-float2(.504,.669))*float2(13.,72.))*E(.36,.9,t);
 return mix(c,ink,(1.-E(.98,1.01,n))*(1.-E(.804,.878,t)));
}
float2 drift(float2 p,float t,float level){
 float w=E(level,level+.08,p.y),z=p.y-level;
 if(w==0.)return 0.;
 float2 q=p*float2(34,214);
 float n=noise(q+float2(-.91,t*1.09));
 float h=sin(p.y*227.+5.1*noise(q*.14+t*.39)-3.85*t)+.78*sin(p.y*393.+p.x*29.+3.6*t)+.41*n;
 return w*float2(.0015*sin(h*2.),.0037*h)*(.36+2.77*z);}
float2 rim(float p){return float2(.494+.400*sin((p-.5)*pi),.679-.510*cos((p-.5)*pi));}
float2 bridge(float p){return float2(.5+.109*sin((p-.5)*pi),.648-.174*cos((p-.5)*pi));}
float2 moving(float t,float side){
 float2 u=bridge(E(3.98,4.94,t));
 float z=E(4.37,5.25,t);u=(u-float2(.50,.647))*(1.+1.36*z)+float2(.50,.647);
 float a=E(5.12,6.55,t);
 return mix(u,rim(side<0?.5*a:1.-.5*a),E(4.85,5.18,t));}
float3 archLight(float2 uv,float3 color,float t){
 if(t<3.91||t>7.42)return color;
 float v=E(3.91,4.18,t)*(1.-E(6.55,7.32,t));
 float2 p=moving(t,-1),q=moving(t,1);float2 a=(uv-p)*asp,b=(uv-q)*asp;
 float lum=(B(a*15.)+B(b*15.))*.54+(B(a*90.)+B(b*90.))*2.6;
 lum+=.55*(B(a*float2(9,385))+B(b*float2(9,385)));
 if(t<5.2){
 float2 r=(uv-float2(.5,.647))/(1.+1.36*E(4.37,5.25,t))/float2(.109,.174);
 float phi=atan2(r.x,-r.y)/pi+.5;
 float dt=E(3.98,4.94,t)-phi;
 lum+=E(0.,.035,dt)*(1.-E(.08,.48,dt))*G((length(r)-1.)*48.)*(1.-E(.642,.655,uv.y))*(1.-E(4.9,5.14,t));
 }
 if(t>5.05){
  float2 r=(uv-float2(.494,.679))/float2(.40,.51);
  float dist=abs(length(r)-1.);
  float angle=atan2(max(0.,-r.y),abs(r.x));
  float lit=1.-E(-.024,.065,angle-E(5.12,6.55,t)*1.57);
  lum+=lit*E(5.1,5.38,t)*(G(dist*286.)*1.08+G(dist*23.)*.3)*(1.-E(.675,.695,uv.y));}
 return color+gold*lum*v;}
float4 fire(float2 p,float t){
 float2 a=p*float2(7.,3.6);a.y+=t*2.25;
 float s=fb(a*.77+1.);
 a.x+=1.58*(s-.5)+.46*sin(a.y*1.49);a.y+=s*.95;
 float k=fb(a*1.6)+.30*fb(a*3.3);
 float f=k+.64*(p.y-.5);
 float3 c=mix(float3(.75,.066,.004),float3(1.,.521,.019),E(.51,.81,f));
 c=mix(c,float3(1.,.967,.48),E(.845,1.2,f));
 return float4(c,f);}
float3 pose(float t){
 float k=E(9.77,11.89,t);
 return float3(mix(.495,.333,k),mix(.836,.879,k),mix(.56,.799,k));}
float wipe(float2 uv,float t){
 return E(-.024,.046,(t-9.28)*1.46-uv.y+.071*sin(8.*uv.x+1.)+.037*noise(uv*21.));}
fragment half4 world(Q in[[stage_in]],constant float &t[[buffer(0)]],texture2d<float> yaoli[[texture(0)]],texture2d<float> museum[[texture(1)]],texture2d<float> art[[texture(2)]],texture2d<float> kiln[[texture(3)]],texture2d<float> room[[texture(4)]]){
 float2 uv=in.uv;float3 c=0.;
 if(t<5.32){
 float zoom=1.+1.36*E(4.37,5.25,t);
 float2 r=(uv-float2(.5,.647))/zoom+float2(.5,.647);
 float2 D=(r-float2(.5,.655))*asp;
 float rad=length(D);
 float angle=atan2(D.y,D.x);
 float noiseField=fb(r*float2(18.,11.)+1.77);
 float jag=.19*(noiseField-.49)+.022*(noise(r*237.)-.5);
 float wave=rad+jag*(1.-G(rad*12.));
 float2 h=drift(r,t,.655);
 float2 q=r+h;float3 river=sampleImg(yaoli,q);
 if(t>2.41){
 float dist=length((r-float2(.50,.821))*float2(1.,3.85));
 float rr=dist-sqrt(max(0.,t-2.49))*.278;
 float w=G(rr*19.)*sin(rr*183.)*E(2.49,2.68,t)*(1.-E(3.,4.06,t))*E(.65,.72,q.y);
 river=mix(river,sampleImg(yaoli,q+float2(.001,w*.010)),abs(w))+gold*.28*max(w,0.);
 river+=float3(.075,.061,.04)*B((q-float2(.48,.176))*float2(5.,10.))*fb(q*float2(14,53)+float2(-t*.48,0.));}
 c=river;
 if(t<3.68){
 float3 paper=float3(.958,.961,.952)*(.989-.111*dot(uv-.42,uv-.42))+.016*(noiseField-.5)+.012*(hash(in.pos.xy)-.5);
 float a=max(t-.815,0.);
 float radius=.067+1.19*pow(a,.82);
 float spread=1.-E(radius-.036,radius+.025,wave);
 float fill=E(.79,.905,t)*spread;
 float3 base=sampleImg(yaoli,r);
 float l=dot(base,float3(.27,.57,.16));
 float edge=abs(sampleImg(yaoli,r+float2(.001,0.)).g-base.g)*9.;
 float density=saturate(pow(1.-l,1.63)*1.04+.049*min(1.,edge)+.125*(noiseField-.5));
 float3 dye=mix(float3(.045,.26,.69),deep,E(.18,.70,density));
 float3 painting=mix(paper,dye,density);
 float pool=1.-E(.01,.32,a);
 float drop=G((wave-radius+.021)*36.)+.35*G((wave-radius+.075)*16.);
 painting=mix(painting,deep,saturate(.71*drop+.78*pool));
 float ripple=G((rad-radius+.037)*53.);
 c=mix(paper,painting,fill)+.13*ripple*fill;
 if(t<.88)c=bead(uv,c,t);
 if(t>.81&&t<1.83){
  float2 cell=(r-float2(.50,.655))*float2(41.,25.);
  float disp=hash(floor(cell));float size=.052+.198*pow(disp,8.);
  float hit=(1.-E(size-.027,size,length(fract(cell)-.5)))*E(.68,.92,disp)*G((wave-radius-.079)*10.);
  c=mix(c,deep,hit*.91*E(.815,.98,t));
 }
 float chroma=E(2.15,3.65,t);
 float p=E(.0,.22,1.63*chroma-wave-.068+.056*sin(angle*4.));
 c=mix(c,river,p);}
 if(t>4.58){
 float2 v=uv+drift(uv,t,.707);
 float3 night=sampleImg(museum,v);
 float2 d=(uv-float2(.50,.647))/float2(.109,.174)/zoom;
 float mask=E(-.12,.095,1.14*E(4.63,5.28,t)+.52*E(4.99,5.31,t)-length(d)*.57);
 c=mix(c,night*float3(.68,.63,.76),mask);}
 }else if(t<7.91){
 float2 q=uv+drift(uv,t,.707);
 c=sampleImg(museum,q);
 float2 a=(q-float2(.494,.679))/float2(.40,.51);
 float p=atan2(abs(a.y),abs(a.x));
 float lit=E(-.16,.21,E(5.12,6.55,t)*1.65-p+.14);
 c*=mix(float3(.68,.63,.76),float3(1.04,1.02,1.),lit);
 float mask=E(.02,.31,c.r-c.b);
 c+=mask*gold*.14*lit;
 }
 if(t>3.9&&t<7.5)c=archLight(uv,c,t);
 if(t>6.49&&t<10.20){
 float4 f=fire(uv,t);
 float2 j=(uv-float2(.494,.516))*float2(1.75,1.);
 float edge=(t-6.67)*1.42-length(j)+.134*(f.w-.63);
 float front=E(-.035,.06,edge);
 float flare=G(edge*11.);
 float3 orange=sampleImg(kiln,uv)*float3(.975,.884,.86);
 float heat=saturate((orange.g-.14)*1.27);
 orange+=float3(.16,.21,.08)*heat*(f.w-.60);
 float h=E(.72,1.13,f.w)*E(.38,.91,uv.y);
 orange=mix(orange,f.rgb,h*.86);
 orange+=gold*(.62*G((uv.y-.846+.058*(f.w-.51))*18.))*.57;
 c=mix(c,orange,front)+gold*flare*.79;
 }
 if(t>9.10){
 float3 d=pose(t);float2 loc=uv-d.xy;
 float3 back=sampleImg(room,uv);
 back*=1.-.68*B(loc*float2(8.,49.))-.21*B((loc-float2(.074,.008))*float2(6.,18.));
 back+=float3(.018,.042,.061)*B((loc-float2(0.,.067))*float2(12.,16.));
 float k=t>=10.15?1.:wipe(uv,t);
 float2 lip=(uv-(d.xy-float2(0,d.z)))*asp/(d.z*.127);
 lip.y/=.114;
 float edge=length(lip);
 float3 rimColor=mix(float3(.22,.208,.19),float3(.97,.96,.91),E(.74,.83,edge))+.19*lip.y;
 back=mix(back,rimColor,1.-E(.927,1.,edge));
 c=mix(c,back,k);c+=gold*1.24*k*(1.-k);}
 c*=1.01-.1*dot(uv-.5,uv-.5);
 return half4(half3(c),1);}
struct V{float4 pos[[position]];float2 uv;float3 normal;float2 screen;};
constant float2 profile[19]={{0.,.127},{.016,.131},{.035,.125},{.055,.10},{.067,.096},{.093,.103},{.125,.20},{.171,.264},{.242,.305},{.313,.320},{.41,.314},{.545,.283},{.69,.236},{.79,.213},{.911,.197},{.954,.192},{.978,.199},{.994,.193},{1.,.176}};
float radius(float y){
 int i=0;for(int j=1;j<18;j++)if(y>profile[j].x)i=j;
 float2 a=profile[max(0,i-1)],b=profile[i],c=profile[i+1],d=profile[min(i+2,18)];
 float s=saturate((y-b.x)/(c.x-b.x));
 float m=(c.y-a.y)/(c.x-a.x),n=(d.y-b.y)/(d.x-b.x);
 return mix(b.y,c.y,s*s*(3.-2.*s))+s*(1.-s)*(c.x-b.x)*((1.-s)*m-s*n);}
vertex V meiping(uint n[[vertex_id]],constant float&t[[buffer(0)]]){
 uint j=n/6;float2 q=(float2(j%352,j/352)+cornerXY[n%6])/float2(352,288);
 float a=(q.x-.5)*pi;float r=radius(q.y),z=cos(a)*r;
 float m=(radius(q.y+.0006)-radius(q.y-.0006))/.0012;
 float3 v=normalize(float3(sin(a),m,cos(a)));
 float3 p=pose(t);
 float2 xy=p.xy+float2(sin(a)*r,q.y-1.+z*(.085-.045*q.y))*p.z/asp;
 return {screen(xy),float2(a,q.y),v,xy};}
fragment half4 glaze(V in[[stage_in]],constant float&t[[buffer(0)]],texture2d<float> art[[texture(2)]]){
 float k=wipe(in.screen,t);float y=in.uv.y;float3 N=normalize(in.normal);
 float turn=-.88+1.079*E(9.27,11.82,t)+.19*(t-11.8);
 float u=.465+(in.uv.x+turn)*.266;
 float v=clamp((y-.106)*1.159,0.,1.);
 float3 glaze=sampleImg(art,float2(1.-abs(fract(u*.5)*2.-1.),v));
 glaze=mix(float3(.995,.983,.943),glaze,E(.107,.114,y)*(1.-E(.963,.967,y)));
 float line=G((y-.036)*410.)+G((y-.081)*560.)+G((y-.983)*497.)+G((y-.218)*482.);
 glaze=mix(glaze,deep,.93*line);
 float3 diffuse=float3(.615,.635,.68)+float3(.423,.415,.40)*max(0.,dot(N,normalize(float3(-.6,.84,.72))));
 diffuse+=float3(.316,.192,.075)*max(0.,dot(N,normalize(float3(.88,.26,.28))));
 float3 rgb=glaze*diffuse*(.65+.337*E(.08,.84,N.z));
 float3 R=reflect(float3(0,0,-1),N);
 float f=pow(1.-saturate(N.z),3.);
 rgb+=f*float3(.1,.19,.28);
 rgb+=float3(.35,.58,.77)*G((N.x+.871)*12.)*.52+float3(1.,.654,.29)*G((N.x-.92)*17.)*.65;
 float3 q=normalize(float3(-.68,.53,.49));
 float win=G((R.x-q.x)*11.)*G((R.y-q.y)*3.2)*E(-.15,.17,R.z);
 rgb+=win*float3(.67,.79,.98)*(.76+.24*E(-.18,.14,sin(164.*R.x)));
 rgb+=B((R.xy-float2(.72,.39))*float2(12.,5.))*E(-.03,.15,R.z)*float3(.81,.64,.43);
 rgb+=float3(.17,.22,.33)*G((R.x+.81)*24.)*E(-.5,.55,R.z);
 rgb*=.63+.37*(1.-E(.968,1.,y));
 rgb+=gold*(1.-k)*1.31;
 return half4(half3(rgb),half(k));}
struct A{float4 pos[[position]];float2 q;float4 c;};
vertex A emit(uint n[[vertex_id]],constant float &t[[buffer(0)]]){
 int j=n/6;float r=hash(float2(j,1.36)),b=hash(float2(j,2.33)),d=hash(float2(j,3.12)),e=hash(float2(j,5.17));float2 q=2.*cornerXY[n%6]-1.,p=0.;
 float size=.003;float2 axis=1.;float3 col=gold;float alpha=0.;float angle=0.;
 if(t<1.7){
  float s=(t-.827-.047*r);float a=b*2.*pi;
  p=float2(.5,.66)+float2(cos(a)*s*.84*r,sin(a)*s*.75*r+1.03*s*s);
  alpha=E(.0,.043,s)*(1.-E(.091,.39,s))*step(.73,d);size=.001+.005*e;col=deep;
 }else if(t<4.5){
  float age=t-2.3;
  p=float2(.238+age*(.26+.063*b)-.1*r,.864+.037*sin(age*5.+33.*d)+.039*b-.109*age);
  alpha=E(2.41,2.72,t)*(1.-E(3.72,4.20,t))*.82*step(.63,r);size=.001+.003*d;axis=float2(1.75,.57);col=float3(1.,.86,.56);
 }else if(t<6.96&&j<460){
  float age=.68*r,tt=t-age;
  p=moving(tt,j%2==0?1.:-1.)+age*float2((b-.5)*.1,(d-.55)*.28+.05*age);
  size=.0014+.0049*e*e;alpha=pow(1.-r,2.)*E(4.43,4.57,t)*(1.-E(6.54,6.92,t));col=gold*1.6;
 }else if(t>6.54&&t<10.62){
  float life=fract(d+(t-6.6)*(.41+.62*r));
  p=float2(.032+.938*b+.085*sin(life*4.+b*14.)*life,.997-life*(.36+1.01*e));
  size=.0012+.0053*r*r;alpha=sin(life*pi)*E(6.55,7.37,t)*(1.-E(9.54,10.60,t));
  axis=float2(.62,1.52+4.*e);angle=.31*cos(life*6.+b*8.);
  col=float3(1.52,.29+.54*r,.032);
 }else if(t>=10.62){
  p=float2(r+.028*sin(.6*t+14.*b),e-.018*(t-10.62));
  size=.0014+.004*e;
  alpha=step(.75,b)*E(10.62,11.28,t)*.39*G((p.x-.27)*4.)*(.53+.45*sin(r*61.+t*2.));col=float3(.83,.85,1.);
 }
 float2 v=q*axis*size;
 float2 xy=p+float2(v.x*cos(angle)-v.y*sin(angle),v.x*sin(angle)+v.y*cos(angle))/asp;
 return {screen(xy),q,float4(col,alpha)};}
fragment half4 firefly(A in[[stage_in]]){return half4(half3(in.c.rgb),half(in.c.a*B(in.q*1.73)));}
constant float4 spec[5]={{.715,.298,.00,1.189},{.5,.234,2.93,4.51},{.50,.837,5.37,6.94},{.5,.87,7.48,9.15},{.704,.493,10.70,13.7}};
vertex A words(uint n[[vertex_id]],constant float &t[[buffer(0)]]){
 int i=n/6;float2 u=cornerXY[n%6];float4 s=spec[i];
 float a=E(s.z,s.z+(i==4?.71:.26),t)*(1.-E(s.w-.26,s.w,t));
 float2 p=s.xy+(u-.5)*float2(.50,.2777778)+float2(0,.012*(1.-a));
 return {screen(p),u,float4(float(i),a,0,0)};}
fragment half4 ink(A in[[stage_in]],array<texture2d<float>,5> font[[texture(5)]]){
 int i=int(round(in.c.x));float2 u=in.q;float4 clr=font[i].sample(S,u);
 float shadow=i==3?.83*B((u-.5)*float2(3.94,3.21)):((i==1||i==2)?.62*B((u-.5)*float2(4.67,3.9)):0.);
 float a=clr.a+shadow*(1.-clr.a);
 return half4(half3(clr.rgb/max(.001,a)),half(a*in.c.y));}
