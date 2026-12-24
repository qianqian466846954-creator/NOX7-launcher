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
