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
