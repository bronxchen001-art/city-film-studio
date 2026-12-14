const fs=require('fs'),{chromium}=require('playwright-core');
(async()=>{
const b=await chromium.launch({executablePath:process.env.CHROME_PATH||'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',args:['--allow-file-access-from-files']})
const page=await b.newPage()
function url(p,m='image/png'){return 'data:'+m+';base64,'+fs.readFileSync(p).toString('base64')}
const pics=[3,1,2,4,5].map(i=>url('thumbs/'+('0'+i).slice(-2)+'.jpg','image/jpeg'))
pics.push(url('../4K无字底稿/03_青花长卷.png'))
await page.evaluate(async([pics,font,W])=>{
let f=new FontFace('Ink','url('+font+')');await f.load();document.fonts.add(f);
let imgs=await Promise.all(pics.map(async u=>{let im=new Image();im.src=u;await im.decode();return im})),canvas=document.createElement('canvas');canvas.width=W;canvas.height=W*9/16;
let c=canvas.getContext('2d',{alpha:false}),wh='#f7f7fa',mut='#aaaab0',K='#19191b',G='#28282b';
function box(x,y,w,h,r,color){c.beginPath();c.roundRect(x,y,w,h,r);if(color){c.fillStyle=color;c.fill()}}
function line(a,col=wh,w=3){c.strokeStyle=col;c.lineWidth=w;c.beginPath();for(let i=0;i<a.length;i+=2)c.lineTo(a[i],a[i+1]);c.stroke()}
function txt(a,x,y,s,col=wh,align='left',fam='"PingFang SC",sans-serif',wt=400){c.textAlign=align;c.fillStyle=col;c.font=wt+' '+s+'px '+fam;c.fillText(a,x,y);return c.measureText(a).width}
function logo(x,y,r){c.save();c.translate(x,y);c.scale(r/100,r/100);c.strokeStyle=wh;c.lineWidth=10;c.lineJoin='round'
for(let j=0;j<6;j++){c.rotate(Math.PI/3);c.beginPath();c.moveTo(-30,17.32);c.lineTo(-30,-52);c.bezierCurveTo(0,-74,46,-96,77,-56);c.bezierCurveTo(87,-43,90,-25,86,-11);c.stroke()}c.restore()}
function icon(x,y){line([x-17,y,x+17,y]);line([x,y-17,x,y+17])}
function mouse(x,y,z){c.save();c.translate(x,y);c.scale(z,z);c.shadowColor='#0009';c.shadowBlur=8;line([0,0,2,52,15,39,25,59,34,54,24,35,43,35,0,0],wh,3);c.fillStyle='#0f0f0f';c.fill();c.restore()}
const ease=(a,b,t)=>{let p=Math.min(1,Math.max(0,(t-a)/(b-a)));return p*p*(3-2*p)},mix=(a,b,p)=>a+(b-a)*p;
window.draw=k=>{
c.setTransform(W/1920,0,0,W/1920,0,0);c.lineCap='round';c.lineJoin='round';box(0,0,1920,1080,0,K)
let E=(a,b)=>ease(a,b,k),send=E(112,124),expand=E(145,178),sel=k>=24,lines=['用一滴青花，画出一座景德镇。','让瑶里的石桥连上御窑，','让窑火烧出一幅山水。','最后，整座城都在瓷上。'],typed=Math.floor(Math.max(0,k-27)*.68)
let extra=82*(E(45,49)+E(61,65)+E(76,80)),x=230,y=323-extra*.36+send*540,h=282+extra
if(expand<1){c.globalAlpha=1-E(145,156);
line([44,52,81,52]);line([44,66,69,66]);txt('ChatGPT',109,72,37,wh,'left','Arial',600);txt('⌄',278,64,31,mut);txt('临时聊天',1612,70,28,mut);line([1810,43,1788,43,1788,79,1824,79,1824,59]);line([1804,63,1831,36],wh,5);
c.save();c.translate(960,540);c.scale(1+.097*E(24,100)-.097*send,1+.097*E(24,100)-.097*send);c.translate(-960,-540)
c.globalAlpha=1-E(112,119);logo(960,y-122,79)
c.shadowColor='#0005';c.shadowBlur=28;box(x,y,1460,h,77,G);c.shadowBlur=0;
let cur=typed,X=x+70,Y=y+105;
if(typed===0)txt('有问题，尽管问',X,Y,61,mut)
for(let j=0;j<4&&cur>0;j++){let s=lines[j].slice(0,cur);Y=y+105+82*j;X=x+70+txt(s,x+70,Y,58);cur-=s.length}
if(k>=24&&k<108)line([X+5,Y-54,X+5,Y+10],wh,4)
let by=y+h-72;icon(x+84,by);
if(k>=6&&!sel)box(x+147,by-38,278,76,38,'#353538');
let end=x+181+txt(sel?'GPT-6.3 Astra':'选择模型',x+181,by+15,44,wh,'left','Arial,"PingFang SC"',500);line([end+22,by-4,end+33,by+7,end+44,by-4],mut)
box(1480,by-23,21,33,12,null);c.strokeStyle=wh;c.lineWidth=3;c.stroke();c.beginPath();c.arc(1490,by-1,20,0,Math.PI);c.stroke();line([1490,by+20,1490,by+28])
let r=49-6*E(108,111)*(1-E(111,114));box(1605-r,by-r,r*2,r*2,r,wh)
if(typed){line([1605,by+21,1605,by-20],K,6);line([1586,by-1,1605,by-20,1624,by-1],K,6)}
else [8,15,26,19,9].forEach((l,j)=>line([1581+12*j,by-l,1581+12*j,by+l],K,6))
if(k>=8&&k<24){c.save();c.globalAlpha=E(8,11);box(369,by+52,588,314,40,'#242427');box(388,by+161,550,91,20,k>=15?'#414144':'#333335');txt('✧   自动                         ✓',414,by+128,40);logo(449,by+207,30);txt('GPT-6.3 Astra',503,by+222,43,wh,'left','Arial',600);txt('···    更多模型',431,by+314,36,mut);c.restore()}
let mx=940-387*E(0,8)+65*E(9,20)+717*E(24,35)+270*E(89,109),my=850-321*E(0,8)+206*E(9,20)+94*E(24,35)-148*E(89,109);
if(k<112)mouse(mx,my,1-.2*[8,23,110].reduce((a,j)=>a+Math.max(0,1-Math.abs(j-k)/3),0))
c.restore()
if(send>0){c.save();c.globalAlpha=send*(1-E(145,155));let yy=112+(1-send)*230-expand*500;box(536,yy,1118,129,42,G);txt(lines[0]+lines[1],583,yy+51,34);txt(lines[2]+lines[3],583,yy+101,34)
logo(462,yy+177,25);txt('正在生成镜头 …',508,yy+190,34,'#d8d8dd');txt(Math.max(1,Math.min(5,Math.floor((k-116)/5)))+'  /  5',1483,yy+190,31,wh,'right','Arial')
box(271,955,1378,102,52,G);icon(338,1007);txt('GPT-6.3 Astra  ⌄',397,1020,35);box(1549,969,76,76,40,wh);box(1572,992,30,30,5,K);c.restore()}}
if(k>=118){c.save();c.globalAlpha=E(118,126);let w=mix(1040,1920,expand),h=w*9/16,cy=mix(628,540,expand)+120*(1-E(118,126));c.translate(960,cy);c.scale(w/1920,w/1920);box(-960,-540,1920,1080,35*(1-expand),'black');c.clip()

let z=1.30+.24*E(124,192);
box(-960,-540,1920,1080,0,'#f0f2ee');
c.globalAlpha=E(120,130);c.drawImage(imgs[5],-966*z,-540*z+421,1920*z,1080*z);
let mist=c.createLinearGradient(0,-333,0,274);mist.addColorStop(0,'#f6f6f1');mist.addColorStop(.39,'#f6f6f1ef');mist.addColorStop(.82,'#eff2f333');mist.addColorStop(1,'#eef1f000');c.fillStyle=mist;c.fillRect(-960,-540,1920,1080);
for(let j=0;j<5;j++){c.save();c.globalAlpha=E(119+j*5,124+j*5)*(1-E(145,155));let xx=-918+j*369;box(xx,322,352,194,13,null);c.clip();c.drawImage(imgs[j],xx,322,352,194);c.restore()}
c.save();c.translate(-10,-200);c.rotate(-.05);c.transform(1,0,-.08,1,0,0);
Array.from('景德镇').forEach((a,j)=>{let e=E(142+j*4,156+j*4);c.globalAlpha=e*(1-E(183,194));txt(a,[-290,0,298][j]+18*(1-e),[78,119,106][j],310,'#0a316b','center','Ink')});c.restore()
c.globalAlpha=E(151,169)*(1-E(183,194));txt('J I N G D E Z H E N',0,-21,33,'#093364','center','Georgia');
c.restore();let a=E(181,195);c.globalAlpha=a;box(0,0,1920,1080,0,'#e8e9e6');c.globalAlpha=1}
return canvas.toDataURL('image/jpeg',.964).split(',')[1]}
},[pics,url('brush.ttf','font/ttf'),Number(process.argv[2])])
for(let i=0;i<195;i+=Number(process.argv[3]||1)){let data=Buffer.from(await page.evaluate(i=>draw(i),i),'base64');if(!process.stdout.write(data))await new Promise(r=>process.stdout.once('drain',r))}
await b.close()})().catch(e=>{console.error(e);process.exit(1)})
