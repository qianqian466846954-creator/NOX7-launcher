// Direct AE authoring. This file expects an empty, clean project.
// The project is self contained apart from the source painting and the eye plates.
(function(){
var root=File($.fileName).parent.parent.fsName, folder=root+'/工程/',check=root+'/核对/';
var out=File(folder+'CODEX_BAILI_v04.aep'),P=app.project;
if(P.numItems || P.file || P.dirty || out.exists)throw Error("Use a clean project and an unused output path");
var logFile=File(check+'build.log');logFile.encoding='UTF-8';logFile.open('w');
function log(s){logFile.writeln(s);logFile.close();logFile.open('a')}
function read(p){var f=File(p);if(!f.exists||!f.open('r'))throw Error('Missing '+p);f.encoding='UTF-8';var s=f.read();f.close();return s}
function json(p){return eval('('+read(p)+')')}
function k(p,arr,step){
 for(var i=0;i<arr.length;i++)p.setValueAtTime(arr[i][0]/30,arr[i][1]);
 for(var i=1;i<=p.numKeys;i++){
 if(p.propertyValueType==PropertyValueType.TwoD_SPATIAL||p.propertyValueType==PropertyValueType.ThreeD_SPATIAL){p.setSpatialAutoBezierAtKey(i,false);p.setSpatialTangentsAtKey(i,[0,0,0],[0,0,0])}
 if(step)p.setInterpolationTypeAtKey(i,KeyframeInterpolationType.HOLD,KeyframeInterpolationType.HOLD);
 }}
function comp(name,w,h,group){
 var c=P.items.addComp(name,w,h,1,25,30);c.displayStartTime=0;c.bgColor=[.906,.902,.89];
 if(group)c.parentFolder=group;return c}
function marker(c,i,s){c.markerProperty.setValueAtTime(i/30,new MarkerValue(s))}
function xy(l,x,y){l.transform.position.setValue([x,y]);}
function solid(c,s,color){var l=c.layers.addSolid(color,s,c.width,c.height,1,25);return l}
function bg(c){
 var base=solid(c,'Warm white • soft radial light',[.91,.91,.90]);
 var r=base.property('ADBE Effect Parade').addProperty('ADBE Ramp');
 r.property(1).setValue([2130,910]);r.property(2).setValue([.930,.928,.918]);
 r.property(3).setValue([50,15]);r.property(4).setValue([.882,.871,.852]);r.property(5).setValue(2);
 r.property(6).setValue(2);
 var g=comp('Paper  |  DNA · 双螺旋',3840,2160,bgFolder);
 function helix(name,x,y,angle,h,r,w,strength){
  var axis=g.layers.addNull(25);axis.name=name+'   •  axis';axis.transform.anchorPoint.setValue([0,0]);xy(axis,x,y);
  axis.transform.rotation.setValue(angle);axis.guideLayer=true;
  function strand(nm,weight,intensity){
   var l=g.layers.addShape();l.name=name+'   •   '+nm;l.parent=axis;
   l.transform.rotation.setValue(0);l.transform.anchorPoint.setValue([0,0]);l.transform.opacity.setValue(intensity);
   var offset=-2*h*570/179;
   k(l.transform.position,[[0,[0,0]],[570,[0,offset]],[749,[0,offset-2*h]]],false);
   return l.property('ADBE Root Vectors Group');
  }
  function stroke(v,th){
   var st=v.addProperty("ADBE Vector Graphic - Stroke");st.property("ADBE Vector Stroke Color").setValue([1,1,1]);
   st.property("ADBE Vector Stroke Width").setValue(th);st.property("ADBE Vector Stroke Line Cap").setValue(2);
  }
  function curve(v,pts,cIn,cOut) {
   var s=new Shape();s.vertices=pts;s.closed=false;
   if(cIn){s.inTangents=cIn;s.outTangents=cOut}
   v.addProperty('ADBE Vector Shape - Group').property('ADBE Vector Shape').setValue(s);
  }
  for(var arm=-1;arm<=1;arm+=2){
   var v=strand(arm===1?'A':'B',w,strength),pts=[],vec=[],inv=[];
   for(var q=-12;q<=28;q++){
    var a=q*Math.PI/2,dx=arm*r*Math.PI/6*Math.cos(a);
    pts.push([Math.round(arm*r*Math.sin(a)),q*h/2]);vec.push([dx,h/6]);inv.push([-dx,-h/6]);
   }
   curve(v,pts,inv,vec);stroke(v,w);
  }
  var bridges=strand('Base pairs',w*.69,strength*.74);
  for(var j=-5;j<14;j++){
   for(var t=-1;t<=1;t++){
    var cy=(j+.5+t*.183)*h,span=r*(t===0?.43:.22);
    curve(bridges,[[-span,cy],[span,cy]],null,null);
   }
  }
  stroke(bridges,w*.72);
 }
 helix('DNA 01',3042,336,0,550,184,42,19);
 helix('DNA 02',730,770,45,762,242,53,14);
 var b=c.layers.add(g);b.name='Ambient linework';
 var blur=b.property('ADBE Effect Parade').addProperty('ADBE Gaussian Blur 2');blur.property(1).setValue(20);
 var dark=solid(c,'00  •  Initial fade',[.091,.091,.091]);dark.outPoint=17/30;
 var a=[24,24,47,69,90,111,129,129,148,165,183,183,210,210,210,226,228],arr=[];
 for(var i=0;i<a.length;i++)arr.push([i,(228-a[i])/204*100]);k(dark.transform.opacity,arr,true);
}
function addPlate(c){
 var source=File(root+'/原稿/4K白璃.JPG');var pic=P.importFile(new ImportOptions(source));pic.parentFolder=art;
 var layer=c.layers.add(pic);layer.name='4K 白璃   |   未改原稿 + 星背景遮罩';
 var paths=json(folder+'silhouette.json');
 for(var j=0;j<paths.length;j++){
 var m=layer.property('ADBE Mask Parade').addProperty('ADBE Mask Atom');m.name=j?'Flyaway • '+j:'Silhouette';
 m.maskMode=j?MaskMode.SUBTRACT:MaskMode.ADD;
 var s=new Shape();s.vertices=paths[j];s.closed=true;m.property('ADBE Mask Shape').setValue(s);
 m.property('ADBE Mask Feather').setValue([1.6,1.6]);m.property('ADBE Mask Offset').setValue(j?1.15:-1.15);
 }
}
function draw(c,data){
 var groups={},counts={};
 for(var i=0;i<data.length;i++){
 var t=data[i],nm=t.name||'Contours';
 if(!groups[nm]){var l=c.layers.addShape();l.name=nm;l.inPoint=399/30;l.transform.anchorPoint.setValue([0,0]);xy(l,0,0);groups[nm]=l;counts[nm]=0;}
 var l=groups[nm];var g=l.property('ADBE Root Vectors Group').addProperty('ADBE Vector Group');g.name=nm+'   '+(++counts[nm]);
 var v=g.property('ADBE Vectors Group');var s=new Shape();s.vertices=t.vertices||t.points;s.closed=!!t.closed;
 if(t.inTangents&&t.vertices){s.inTangents=t.inTangents;s.outTangents=t.outTangents;}
 var pa=v.addProperty('ADBE Vector Shape - Group');pa.property("ADBE Vector Shape").setValue(s);
 var st=v.addProperty('ADBE Vector Graphic - Stroke');st.property('ADBE Vector Stroke Color').setValue(t.width<2.3?[.215,.20,.248]:[.068,.056,.096]);
 st.property('ADBE Vector Stroke Width').setValue(t.width);st.property('ADBE Vector Stroke Line Cap').setValue(2);st.property('ADBE Vector Stroke Line Join').setValue(2);
 var trim=v.addProperty('ADBE Vector Filter - Trim');var a=t.start,b=t.end;
 k(trim.property('ADBE Vector Trim End'),[[a-1,0],[a,1.7],[Math.round(a+(b-a)*.47),57],[b,100]],false);
 }
 log('Paths '+data.length+' shape layers '+c.numLayers)
}
// Hair-only displacement. No motion effect is applied to the face, eye or ear plate.
function hairRig(portrait,plate){
 var m=comp('04a   |   Hair · 位移分区',1024,1024,art);
 solid(m,'Neutral',[.5,.5,.5]);
 function zone(name,pts,soft,ax,ay,phase,alt){
  var l=solid(m,name,[.5,.5,.5]);
  var sh=new Shape(),vv=[];for(var j=0;j<pts.length;j++)vv.push([pts[j][0]/4,pts[j][1]/4]);
  sh.vertices=vv;sh.closed=true;
  var mask=l.property('ADBE Mask Parade').addProperty('ADBE Mask Atom');
  mask.property("ADBE Mask Shape").setValue(sh);mask.property("ADBE Mask Feather").setValue([soft/4,soft/4]);
  var fc=l.property('ADBE Effect Parade').addProperty('ADBE Fill').property(3),cues=[];
  function add(fr){
   var t=2*Math.PI*(fr-570)/179,fade=Math.min(1,Math.max(0,(fr-497)/32));
   fade=fade*fade*(3-2*fade);
   var vx=(.68*Math.sin(t+phase)+.26*Math.sin(2*t+alt)+.06*Math.sin(3*t+1.7+phase))*fade;
   var vy=(.75*Math.cos(t+phase-.42)+.25*Math.sin(2*t+alt+.2))*fade;
   cues.push([fr,[.5+vx*ax/96,.5+vy*ay/96,.5,1]]);
  }
  for(var frame=497;frame<570;frame+=4)add(frame);
  for(var frame=570;frame<749;frame+=4)add(frame);add(749);
  k(fc,cues,false);
 }
 // Six anchored locks. Protect the entire ear triangle and stop flow well before facial features.
 zone('01  耳上挑发',[[45,1850],[536,1830],[696,1800],[587,1981],[455,2088],[47,2133]],66,16,20,.43,-.4);
 zone('02  耳下长发',[[12,2435],[470,2480],[824,2630],[1090,3190],[1275,3730],[-60,3970]],175,46,11,-.4,.6);
 zone('03  近侧发梢',[[882,2620],[1160,2620],[1375,2900],[1515,3020],[1632,3155],[1475,3380],[1210,3200],[1055,2910]],113,28,13,.67,1.4);
 zone('04  脸颊外侧碎发',[[1035,2305],[1195,2340],[1290,2490],[1390,2610],[1290,2650],[1120,2500]],65,13,10,1.3,2.1);
 zone('05  刘海高光',[[1200,1400],[1450,1350],[1340,1730],[1210,2000],[1120,1840]],77,11,3,.86,2.1);
 zone('06  前额发束',[[1730,1480],[1940,1540],[2060,1950],[2190,2120],[2090,2215],[1860,1970]],95,14,9,1.7,.3);
 var map=comp('04b   |   Hair · 4096',4096,4096,art);
 var expanded=map.layers.add(m);expanded.transform.scale.setValue([400,400]);
 var anim=comp('04    白璃  |  微风与眼部',4096,4096,art);
 var regions=[
  ['01 / 耳上挑发',[[15,1720],[700,1650],[787,1760],[743,2133],[490,2134],[310,2120],[82,2120],[15,2040]]],
  ['02 / 耳下与侧发',[[-120,2340],[354,2340],[520,2400],[832,2512],[1060,2605],[1145,2595],[1240,2630],[1345,2750],[1460,2895],[1610,3000],[1666,3130],[1612,3350],[1560,3690],[-120,3940]]],
  ['03 / 侧边高光',[[1032,2240],[1145,2238],[1220,2310],[1290,2410],[1340,2510],[1415,2616],[1410,2660],[1310,2620],[1200,2580],[1090,2470]]],
  ['04 / 外刘海',[[1030,1290],[1506,1150],[1470,1530],[1380,1750],[1270,1945],[1210,2030],[1110,2070],[1020,1850]]],
  ['05 / 内刘海',[[1705,1360],[1980,1410],[2110,1750],[2210,1940],[2178,2145],[2100,2215],[2035,2140],[1915,1990],[1825,1850],[1725,1640]]]
 ];
 function pad(layer,name,pts,sub,f,amount){
  var shape=new Shape();shape.vertices=pts;shape.closed=true;
  var mask=layer.property('ADBE Mask Parade').addProperty('ADBE Mask Atom');mask.name=name;
  mask.maskMode=sub?MaskMode.SUBTRACT:MaskMode.ADD;mask.property('ADBE Mask Shape').setValue(shape);
  mask.property("ADBE Mask Feather").setValue([f,f]);mask.property("ADBE Mask Offset").setValue(amount);
 }
 var fixed=anim.layers.add(portrait);fixed.name='01  固定原画 · 耳鼻眼角 / 独立眼睑和虹膜';
 var isolated=comp('04c   |   仅发丝 · 独立取样',4096,4096,art);
 var pure=isolated.layers.add(plate);pure.name='五组发区  /  不含眼部、耳朵和鼻尖';
 for(var ii=0;ii<regions.length;ii++){
  var z=regions[ii];pad(pure,z[0],z[1],false,2,0);
 }
 // Remove the underlying silhouette where the outer locks move into the transparent area.
 pad(fixed,'耳上挑发 · 留空',[[0,1800],[420,1780],[489,1890],[480,2118],[85,2120],[0,2070]],true,5,0);
 pad(fixed,'耳下发尾 · 留空',[[-20,2365],[355,2365],[479,2420],[735,2540],[790,3080],[760,3580],[-20,3720]],true,7,0);
 fixed.locked=true;
 var moving=comp('04d   |   发丝形变 · 独立底片',4096,4096,art);
 var control=moving.layers.add(map);control.enabled=false;
 var ar=moving.layers.add(isolated),eff=ar.property('ADBE Effect Parade').addProperty('ADBE Displacement Map');
 eff.property(1).setValue(control.index);eff.property(2).setValue(1);eff.property(4).setValue(2);
 eff.property(8).setValue(0);
 k(eff.property(3),[[497,0],[513,48]],false);k(eff.property(5),[[497,0],[513,48]],false);
 var wisps=anim.layers.add(moving);wisps.name='02  发丝 · 限定活动区';
 for(var ii=0;ii<regions.length;ii++){
  var z=regions[ii];pad(wisps,z[0],z[1],false,ii<2?9:24,ii<2?-3:-20);
 }
 // A hard stop outside each facial landmark protects against deformation and recapture.
 pad(wisps,'保护 · 耳廓',[[180,2127],[490,2149],[950,2160],[1048,2542],[850,2490],[535,2355],[204,2190]],true,2,2);
 pad(wisps,'保护 · 眼睛与眉骨',[[1155,2097],[1460,1810],[1650,1800],[1850,2000],[1950,2190],[1890,2400],[1365,2400],[1170,2220]],true,2,2);
 pad(wisps,'保护 · 鼻尖与鼻梁',[[1820,2300],[2260,2270],[2220,2600],[1810,2650]],true,2,2);
 marker(anim,570,'循环起点');marker(anim,749,'循环末帧');
 return anim;
}
function iris(c,eyelids){
 var disc=comp('03a   |   虹膜 · 独立弧线',320,320,art);
 var rad=Math.PI/180,beats=json(folder+'beats.json');
 var score=[[.80,.15,1.15,.4,1.35,0,.65,1.22,0,1.03,.48,1.52],[.2,1.05,.5,1.13,0,1.26,.18,1.5,.27,.91,1.05,.35],[1.35,0,.8,1,.65,.28,1.18,.85,1.2,0,.5,1.7]];
 function spin(layer,idx,start,turn,alpha){
  var w=score[idx],sum=0,rot=[],op=[];
  for(var z=0;z<w.length;z++)sum+=w[z];
  for(var f=497;f<=749;f++){
   var u=(f-570)/179,change=0,hit=0;
   for(var j=1;j<beats.length;j++){
    var t=f-beats[j],w0=w[(j+6)%12],s=Math.max(0,Math.min(1,(t+2)/6));
    change+=w0*(s*s*(3-2*s)-(j<6?1:0));
    if(t>=-2&&t<=6)hit+=w0*Math.exp(-Math.pow(t/2.2,2));
   }
   var deg=start+turn*(.17*u+.83*change/sum);
   if(f===570||f===749)deg=start+(f===570?0:turn);
   rot.push([f,deg]);op.push([f,alpha*(1+hit*.33)]);
  }
  k(layer.transform.rotation,rot,false);k(layer.transform.opacity,op,false);
 }
 function ring(title,idx,offset,turn,alpha){
  var l=disc.layers.addShape();l.name=title;l.transform.anchorPoint.setValue([0,0]);xy(l,160,160);
  spin(l,idx,offset,turn,alpha);return l.property('ADBE Root Vectors Group');
 }
 function pt(r,deg){return [r*Math.cos(deg*rad),r*Math.sin(deg*rad)]}
 function bundle(layer,nm,color,width,alpha,arcs,ticks){
  var g=layer.addProperty('ADBE Vector Group');g.name=nm;var v=g.property('ADBE Vectors Group');
  function path(a){var s=new Shape();s.vertices=a;s.closed=false;v.addProperty('ADBE Vector Shape - Group').property('ADBE Vector Shape').setValue(s)}
  for(var j=0;j<arcs.length;j++){
   var item=arcs[j],n=Math.ceil((item[2]-item[1])/4),p=[];
   for(var h=0;h<=n;h++)p.push(pt(item[0],item[1]+(item[2]-item[1])*h/n));
   path(p);
  }
  if(ticks)for(var j=0;j<ticks;j++){
   if(j%12==11)continue;
   path([pt(98,j*360/ticks),pt(j%6===0?106:101.5,j*360/ticks)]);
  }
  var st=v.addProperty('ADBE Vector Graphic - Stroke');
  st.property('ADBE Vector Stroke Color').setValue(color);st.property('ADBE Vector Stroke Width').setValue(width);
  st.property('ADBE Vector Stroke Opacity').setValue(alpha);st.property('ADBE Vector Stroke Line Cap').setValue(2);
 }
 var milk=[.97,.909,1],lilac=[.835,.67,1],deep=[.46,.22,.84];
 var outer=ring('01  径向刻度 · 顺时针',0,18,360,34);
 bundle(outer,'短刻度',milk,1.45,95,[],72);
 bundle(outer,'外轨',deep,1.3,68,[[95,13,140],[95,150,227],[95,249,348]]);
 bundle(outer,'外圈弧',milk,1.8,97,[[93,12,98],[93,136,190],[93,203,249],[93,275,321]]);
 var mid=ring('02  双轨 · 逆时针',1,102,-360,28);
 bundle(mid,'浅紫切片',lilac,3.9,84,[[77,4,34],[77,68,76],[77,157,221],[77,226,239],[77,286,307]]);
 bundle(mid,'分段轨道',milk,1.75,100,[[82,4,46],[82,51,124],[82,129,159],[82,183,224],[82,231,318],[82,339,356]]);
 bundle(mid,'内缘',deep,1.25,75,[[72,20,176],[72,208,280],[72,286,338]]);
 var beam=ring('03  掠光 · 双速与跳拍',2,251,720,36);
 bundle(beam,'扫光',milk,3.0,100,[[85,1,18],[85,20,24],[85,27,29],[94,166,181],[61,62,86],[61,245,259]]);
 bundle(beam,'拖尾',lilac,1.9,82,[[85,-38,-2],[94,128,164],[61,192,243],[61,7,60]]);
 var dial=comp('03b   |   轻光与光阑',320,320,art);
 var halo=dial.layers.add(disc);halo.name='漫射辉光';halo.transform.opacity.setValue(46);halo.blendingMode=BlendingMode.ADD;
 var blur=halo.property('ADBE Effect Parade').addProperty('ADBE Gaussian Blur 2');blur.property(1).setValue(8);
 var edges=dial.layers.add(disc);edges.name='刻度与游标';
 var iris=c.layers.add(dial);iris.name='白璃 · 虹膜光圈 / 眼睑联动遮罩';xy(iris,1663,2228);iris.moveAfter(eyelids[1]);iris.inPoint=497/30;
 function shape(pts){
  var s=new Shape(),v=[];for(var n=0;n<pts.length;n++)v.push([pts[n][0]-423,pts[n][1]-248]);
  s.vertices=v;s.closed=true;return s;
 }
 function mask(name,mode,soft){
  var m=iris.property("ADBE Mask Parade").addProperty("ADBE Mask Atom");m.name=name;m.maskMode=mode;
  m.property("ADBE Mask Feather").setValue([soft,soft]);return m.property("ADBE Mask Shape");
 }
 mask('01   虹膜外缘',MaskMode.ADD,1.8).setValue(shape([[450,345],[544,332],[642,344],[693,371],[702,401],[696,443],[676,481],[650,503],[524,507],[500,499],[473,478],[455,447],[445,399]]));
 var keys=[],opacity=[],map=eyelids[0].property('ADBE Time Remapping');
 var xs=[438,460,480,500,520,540,560,580,600,620,640,660,680,700,710];
 var up=[352,349,347,346,346,348,349,351,354,359,364,370,378,387,393],lo=[516,518,518,518,516,514,512,510,508,506,505,502,501,500,500],cl=[490,493,494,495,496,496,496,496,495,494,491,487,485,483,482];
 for(var i=1;i<=map.numKeys;i++){
  var frame=Math.round(map.keyTime(i)*30),shut=map.keyValue(i)*30/25,p=[];
  for(var j=0;j<xs.length;j++)p.push([xs[j],up[j]+(cl[j]-up[j])*shut+6]);
  for(var j=xs.length-1;j>=0;j--)p.push([xs[j],Math.max(p[j][1]+.25,lo[j]+(cl[j]-lo[j])*shut-6)]);
  keys.push([frame,shape(p)]);opacity.push([frame,shut>.83?0:Math.min(100,(1-shut)*180)]);
 }
 k(mask('02   上下眼睑交集',MaskMode.INTERSECT,1.1),keys,true);
 k(iris.transform.opacity,opacity,true);
 mask('03   主高光与瞳孔',MaskMode.SUBTRACT,2).setValue(shape([[550,391],[570,355],[594,350],[625,373],[626,412],[609,449],[593,457],[564,444],[554,419]]));
 mask('04   左反光',MaskMode.SUBTRACT,2).setValue(shape([[438,434],[480,425],[504,450],[449,485]]));
 mask('05   右反光',MaskMode.SUBTRACT,2).setValue(shape([[673,440],[713,440],[714,464],[688,466]]));
}
function character(c){
 var color=comp('03    白璃  |  4096  ·  Color + eyelids',4096,4096,art);
 var plate=comp('03c   |   4096 原稿',4096,4096,art);addPlate(plate);color.layers.add(plate);log('plate OK');
 if(File(root+'/眼部/eyes.jsx').exists){eval(read(root+'/眼部/eyes.jsx'));var eyeLayers=addEyes(color,root);iris(color,eyeLayers);log('eyes OK')}
 var ink=comp('02    白璃  |  4096  ·  Draw on',4096,4096,art);
 var data=[];
 if(File(root+'/线稿/lines.json').exists)data=json(root+'/线稿/lines.json');
 if(File(root+'/眼部/eyes.json').exists)data=data.concat(json(root+'/眼部/eyes.json'));
 draw(ink,data);
 var rig=comp('01    白璃  |  Registration',4096,4096,art);
 var breeze=hairRig(color,plate);log("Hair OK");var p=rig.layers.add(breeze);p.inPoint=476/30;k(p.transform.opacity,[[476,0],[480,7],[485,30],[490,68],[494,93],[497,100]],false);
 var l=rig.layers.add(ink);l.inPoint=399/30;l.outPoint=497/30;
 k(l.transform.opacity,[[399,100],[443,100],[444,26],[446,29],[447,100],[448,21],[449,26],[450,100],[469,100],[470,69],[471,69],[472,100],[473,64],[475,64],[476,100],[481,94],[485,77],[490,36],[494,9],[497,0]],false);
 var hero=c.layers.add(rig);hero.name='白璃    /    共用定位、缩放和故障闪切';hero.inPoint=399/30;
 hero.transform.anchorPoint.setValue([1250,2160]);hero.transform.rotation.setValue(-9.48);
 var pose=[[399,2519,1290,158.2],[404,2527,1287,157],[411,2561,1273,152.6],[418,2624,1246,143.5],[425,2709,1210,131.6],[432,2790,1176,120.5],[438,2840,1155,113.4],[443,2876,1140,108.5],[444,2630,1235,149.8],[446,2660,1225,146],[447,2900,1130,105.2],[448,2645,1234,151.2],[449,2660,1225,148],[450,2915,1123,103.2],[456,2939,1113,99.8],[464,2959,1104,97.0],[469,2968,1101,95.8],[470,2951,1109,98.3],[471,2951,1109,98.3],[472,2972,1099,95.2],[473,2956,1106,97.5],[475,2956,1106,97.5],[476,2976,1097,94.7],[485,2980,1096,94.1],[492,2981.7,1095.2,93.86],[497,2982,1095,93.8]];
 var pos=[],sc=[];for(var i=0;i<pose.length;i++){var a=pose[i];pos.push([a[0],[a[1],a[2]]]);sc.push([a[0],[a[3],a[3]]]);}
 k(hero.transform.position,pos,false);k(hero.transform.scale,sc,false);
}
app.beginSuppressDialogs();
try{
var art=P.items.addFolder('02   |   白璃'),bgFolder=P.items.addFolder('03   |   Paper');
var c=comp('00   CODEX  ·  BAILI    /    UHD   30p',3840,2160);
bg(c);log('BG OK');character(c);log('hero OK');eval(read(root+'/UI/ui.jsx'));addUI(c,root);log('UI OK');
var cues=[[0,'Picture • 30 fps'],[15,'SFX / type'],[18,'Access'],[89,'Blossom'],[119,'SFX / seal'],[130,'Slide'],[146,'VO / ID'],[148,'Header'],[152,'ID'],[198,'NOX'],[252,'Request'],[321,'Start'],[399,'BAILI • draw'],[444,'Flash'],[470,'Pulse'],[476,'Color'],[485,'BGM 16:05'],[497,'Welcome'],[520,'Name'],[544,'Blink'],[566,'Tag']];
for(var j=0;j<cues.length;j++)marker(c,cues[j][0],cues[j][1]);
var af=P.items.addFolder('05   |   三轨声音');
var files=['01_SFX.wav','02_BGM_25s.wav','03_VO.wav'];
for(var j=0;j<files.length;j++){
 var track=P.importFile(new ImportOptions(File(root+'/音频/'+files[j])));track.parentFolder=af;
 var a=c.layers.add(track);a.startTime=0;a.moveToEnd();a.name=['01   音效  /  v02','02   配乐  /  115% · 121 BPM','03   七句配音  /  v02'][j];
 var gain=j===1?20*Math.log(1.15)/Math.LN10:0;
 a.audio.audioLevels.setValue([gain,gain]);a.audioEnabled=true;
 log(a.name+' '+a.outPoint+'s '+a.audio.audioLevels.value.join(','));
}
var beats=json(folder+'beats.json');for(var bi=3;bi<beats.length;bi++)marker(c,beats[bi],'Kick '+(bi+1));
marker(c,570,'延长段 / idle 0');marker(c,653,'闭眼');marker(c,749,'结尾 / idle 179');
c.comment='25 秒 · F0–749 · F570 起与待机同步';c.time=0;
function idle(c){
 var color=null,back=null;for(var i=1;i<=P.numItems;i++){var item=P.item(i);if(item instanceof CompItem && item.name.indexOf('04    白璃')===0)color=item;}
 if(!color)throw Error('Missing portrait comp');
 var clean=P.items.addComp('IDLE_02_Portrait_ALPHA',3840,2160,1,6,30);
 var fg=clean.layers.add(color);fg.name='白璃  |  片尾定位 · 独立透明底';
 fg.transform.anchorPoint.setValue([1250,2160]);fg.transform.rotation.setValue(-9.48);fg.transform.scale.setValue([93.8,93.8]);xy(fg,2982,1095);
 fg.startTime=-19;fg.inPoint=0;fg.outPoint=6;
 marker(clean,80,'Closing');marker(clean,83,'Closed');marker(clean,91,'Open');
 var wall=P.items.addComp('IDLE_01_Clean_Loop',3840,2160,1,6,30);
 var paper=wall.layers.add(c.layer('Warm white • soft radial light').source);
 var r=paper.property('ADBE Effect Parade').addProperty('ADBE Ramp'),orig=c.layer('Warm white • soft radial light').property('ADBE Effect Parade').property(1);
 for(var n=1;n<=6;n++)r.property(n).setValue(orig.property(n).value);
 var amb=wall.layers.add(c.layer('Ambient linework').source);amb.startTime=-19;amb.inPoint=0;amb.outPoint=6;
 var blur=amb.property('ADBE Effect Parade').addProperty('ADBE Gaussian Blur 2');blur.property(1).setValue(20);
 wall.layers.add(clean);marker(wall,0,'F570 • no UI');marker(wall,83,'Blink');marker(wall,179,'Matched');
 wall.comment='F570–749 • no UI • matched endpoints';
 clean.comment='Transparent • use over alternate backgrounds • same eye layers as main';
}
idle(c);log('Idle comps OK');

c.selected=true;P.save(out);log('SAVED '+out.fsName)
}catch(e){log('ERROR '+e.toString()+' line '+e.line+' file '+e.fileName)}
finally{logFile.close();app.endSuppressDialogs(false)}
})();
