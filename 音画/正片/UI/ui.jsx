// CODEX / 25 s  •  Reference coordinates 1280 x 720, native 3840 x 2160
// Official SVG outlines from https://openai.com/brand/ (OAI_OpenAI-Blossom_Black.svg)
// No imports. All text, shapes, mattes and source-text timings are editable.
function addUI(c,root) {
var outlines = [[[[150.912,-40.438],[127.552,-127.555],[40.436,-150.914],[-46.689,-174.241],[-110.477,-110.476],[-174.242,-46.688],[-150.913,40.437],[-127.553,127.554],[-40.436,150.913],[46.688,174.242],[110.476,110.478],[174.241,46.689],[150.912,-40.435]],[[0,0],[23.602,23.602],[30.087,-8.028],[32.242,-8.64],[8.09,-30.069],[8.638,-32.239],[-21.997,-22.042],[-23.601,-23.602],[-30.088,8.029],[-32.239,8.638],[-8.09,30.069],[-8.638,32.24],[21.998,22.041]],[[8.028,-30.085],[-23.601,-23.601],[-22.042,-21.995],[-32.242,8.638],[-30.069,8.09],[-8.638,32.242],[-8.028,30.085],[23.601,23.601],[22.041,21.995],[32.242,-8.638],[30.07,-8.091],[8.638,-32.241],[0,0]]],[[[113.062,-113.061],[132.85,-54.425],[57.74,-97.791],[47.508,-97.791],[-40.436,-47.017],[-40.436,-80.311],[-37.161,-86.0],[29.807,-124.663],[113.064,-113.061]],[[0,0],[2.801,-20.811],[0,0],[3.164,-1.828],[0,0],[0,0],[-2.024,1.168],[0,0],[-22.555,-22.553]],[[15.993,15.994],[0,0],[-3.166,-1.828],[0,0],[0,0],[0.0,-2.335],[0,0],[26.534,-14.821],[0,0]]],[[[0.0,-46.693],[40.438,-23.346],[40.438,23.348],[0.0,46.695],[-40.439,23.348],[-40.439,-23.346]],[[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]],[[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]],[[[-93.061,-88.144],[-41.384,-154.444],[19.29,-142.264],[-55.823,-98.9],[-60.939,-90.039],[-60.939,11.509],[-89.772,-5.138],[-93.061,-10.82],[-93.061,-88.146]],[[0,0],[-30.809,8.256],[-16.622,-12.829],[0,0],[0.0,-3.654],[0,0],[0,0],[0.0,2.336],[0,0]],[[0.431,-30.388],[21.847,-5.853],[0,0],[-3.166,1.827],[0,0],[0,0],[-2.022,-1.168],[0,0],[0,0]]],[[[-154.446,-41.383],[-113.561,-87.838],[-113.561,-1.107],[-108.445,7.754],[-20.5,58.528],[-49.334,75.176],[-55.898,75.183],[-122.866,36.52]],[[-8.253,30.807],[-19.422,7.979],[0,0],[-3.166,-1.828],[0,0],[0,0],[2.022,1.168],[0,0]],[[5.853,-21.846],[0,0],[0.0,3.654],[0,0],[0,0],[-2.022,1.168],[0,0],[-26.103,-15.568]]],[[[-113.062,113.063],[-132.851,54.427],[-57.741,97.793],[-47.509,97.793],[40.436,47.019],[40.436,80.312],[37.16,86.002],[-29.808,124.665],[-113.065,113.063]],[[0,0],[-2.8,20.811],[0,0],[-3.164,1.827],[0,0],[0,0],[2.025,-1.168],[0,0],[22.555,22.552]],[[-15.994,-15.994],[0,0],[3.167,1.827],[0,0],[0,0],[0.0,2.336],[0,0],[-26.534,14.82],[0,0]]],[[[93.06,88.145],[41.383,154.446],[-19.29,142.265],[55.822,98.901],[60.938,90.04],[60.938,-11.508],[89.772,5.14],[93.06,10.822],[93.06,88.148]],[[0,0],[30.809,-8.256],[16.621,12.83],[0,0],[0.0,3.655],[0,0],[0,0],[0.0,-2.336],[0,0]],[[-0.431,30.389],[-21.847,5.853],[0,0],[3.167,-1.827],[0,0],[0,0],[2.022,1.168],[0,0],[0,0]]],[[[154.445,41.384],[113.56,87.839],[113.56,1.109],[108.444,-7.752],[20.499,-58.526],[49.333,-75.174],[55.897,-75.182],[122.865,-36.519]],[[8.254,-30.806],[19.422,-7.979],[0,0],[3.167,1.827],[0,0],[0,0],[-2.022,-1.168],[0,0]],[[-5.853,21.847],[0,0],[0.0,-3.654],[0,0],[0,0],[2.022,-1.168],[0,0],[26.103,15.569]]]];
var K=3, black=[0.012,0.012,0.013],white=[1,1,1], gray=[0.43,0.43,0.43],
    base=app.project.items.addFolder("UI  ·  CODEX"),H=KeyframeInterpolationType.HOLD;
function T(f){return f/30;}
function pc(name,w,h){var p=app.project.items.addComp(name,w*K,h*K,1,25,30);p.parentFolder=base;return p;}
function tr(l,s){return l.property("ADBE Transform Group").property("ADBE "+s);}
function life(l,name,a,b){l.name=name;l.inPoint=T(a);l.outPoint=T(b);l.motionBlur=false;return l;}
function xy(l,x,y){tr(l,"Position").setValue([K*x,K*y]);return l;}
function inst(cmp,source,name,x,y,a,b){return xy(life(cmp.layers.add(source),name,a,b),x,y);}
function seq(p,vals,hold){
    for(var j=0;j<vals.length;j++)p.setValueAtTime(T(vals[j][0]),vals[j][1]);
    if(hold)for(var k=1;k<=p.numKeys;k++)p.setInterpolationTypeAtKey(k,H,H);
}
function op(l,keys){seq(tr(l,"Opacity"),keys,true);}
function pos(l,keys,hold){
    var p=tr(l,"Position"),i;
    for(i=0;i<keys.length;i++)p.setValueAtTime(T(keys[i][0]),[K*keys[i][1],K*keys[i][2]]);
    for(i=1;i<=p.numKeys;i++){p.setSpatialTangentsAtKey(i,[0,0,0],[0,0,0]);if(hold)p.setInterpolationTypeAtKey(i,H,H);}
}
function fill(v,col){
   var s=v.addProperty("ADBE Vector Graphic - Fill");s.property("ADBE Vector Fill Color").setValue(col);return s;
}
function rect(cmp,name,x,y,w,h,col,a,b){
    var l=life(cmp.layers.addShape(),name,a,b),v=l.property("ADBE Root Vectors Group");
    var g=v.addProperty("ADBE Vector Shape - Rect");g.property("ADBE Vector Rect Size").setValue([K*w,K*h]);
    g.property("ADBE Vector Rect Position").setValue([K*w/2,K*h/2]);fill(v,col);tr(l,"Anchor Point").setValue([0,0]);return xy(l,x,y);
}
function path(v,pts,closed){
    var sh=new Shape();sh.vertices=pts[0];sh.inTangents=pts[1];sh.outTangents=pts[2];sh.closed=closed;
    v.addProperty("ADBE Vector Shape - Group").property("ADBE Vector Shape").setValue(sh);
}
function mask(l,name){
  var m=l.property("ADBE Mask Parade").addProperty("ADBE Mask Atom");m.name=name;
  return m.property("ADBE Mask Shape");
}
function box(x0,y0,x1,y1){
  var s=new Shape();s.vertices=[[x0,y0],[x1,y0],[x1,y1],[x0,y1]];
  s.inTangents=[[0,0],[0,0],[0,0],[0,0]];s.outTangents=s.inTangents;s.closed=true;return s;
}
function label(cmp,name,str,x,y,w,h,bold,col,tracking,a,b){
    var l=life(cmp.layers.addText(str),name,a,b),p=l.property("ADBE Text Properties").property("ADBE Text Document"),d=p.value;
    d.resetCharStyle();d.font=bold?"HelveticaNeue-Bold":"HelveticaNeue";d.fontSize=h*4.22;
    d.justification=ParagraphJustification.LEFT_JUSTIFY;d.applyStroke=false;d.applyFill=true;d.fillColor=col;d.tracking=tracking;p.setValue(d);
    var r=l.sourceRectAtTime(T(a),false);
    if(r.width<=0||r.height<=0)throw new Error("UI text measurement "+name);
    tr(l,"Anchor Point").setValue([r.left,r.top]);tr(l,"Scale").setValue([100*K*w/r.width,100*K*h/r.height]);xy(l,x,y);
    return l;
}
function type(l,frames,counts){
   var p=l.property("ADBE Text Properties").property("ADBE Text Document"),d=p.value,s=d.text;
   for(var i=0;i<frames.length;i++){d.text=s.substr(0,counts[i]);p.setValueAtTime(T(frames[i]),d);}
}
function logo(cmp,name,x,y,diam,a,b,grow){
   var l=life(cmp.layers.addShape(),name,a,b),v=l.property("ADBE Root Vectors Group"),j;
   tr(l,"Anchor Point").setValue([0,0]);xy(l,x,y);
   var sz=diam*K*100/357.8;
   tr(l,"Scale").setValue([sz,sz]);
   if(!grow){
       for(j=0;j<outlines.length;j++)path(v,outlines[j],true);
       var fl=fill(v,black);fl.property("ADBE Vector Fill Rule").setValue(2);
   }else{
       // Six rounded strokes in the same coordinate system as the production mark.
       var arm=[[[-1,58.5],[-95,4.3],[-103.3,-10.8],[-103.3,-88],[-44,-164.4],[36.8,-141.1]],
          [[0,0],[0,0],[0,6.5],[0,0],[-35,9.3],[-19.7,-19.7]],
          [[0,0],[-5.1,-3],[0,0],[0,-35.4],[29,-7.8],[0,0]]];
       for(j=0;j<6;j++){
           var g=v.addProperty("ADBE Vector Group");g.name="Blossom  ·  "+(j+1);
           g.property("ADBE Vector Transform Group").property("ADBE Vector Rotation").setValue(j*60);
           var vv=g.property("ADBE Vectors Group");path(vv,arm,false);
           var st=vv.addProperty("ADBE Vector Graphic - Stroke");st.property("ADBE Vector Stroke Color").setValue(black);
           st.property("ADBE Vector Stroke Line Cap").setValue(1);
           seq(st.property("ADBE Vector Stroke Width"),[[89,1.3],[92,8],[96,19],[102,20.5]],false);
           var tm=vv.addProperty("ADBE Vector Filter - Trim");
           var on=[89,93,96,99,102,105][j],off=[108,110,112,114,116,118][j];
           seq(tm.property("ADBE Vector Trim Start"),[[on-1,100],[on,96],[on+3,83],[on+8,44],[off-2,4],[off,0]],false);
       }
   }
   return l;
}
var ui=pc("UI • 00   |   Main",1280,720);
var intro=label(ui,"01   Access","ACCESS PERMISSION REQUIRED",533,355,216,10.5,false,black,0,18,86);
type(intro,[18,21,22,23,24,26,27,28,30,33,34,36,38,39],[1,3,4,5,6,9,11,13,17,20,22,24,25,26]);
op(intro,[[18,100],[83,85],[84,54]]);
var mark=pc("UI • 01   |   Blossom",260,180);
var build=logo(mark,"01   Woven paths",130,80,111,89,119,true);
var solid=logo(mark,"02   Blossom • official vector",130,80,111,119,399,false);
seq(tr(solid,"Rotate Z"),[[119,0],[121,0],[123,18],[124,31],[126,49],[128,55],[132,59],[136,60],[323,60],[326,60.3],[334,64],[341,73],[350,88],[360,114],[370,150],[380,194],[390,245],[398,291]],false);
var code=label(mark,"03   Codex","CODEX",89,145,82,7.5,true,black,990,93,399);
type(code,[93,96,102,111,120],[1,2,3,4,5]);
var brand=inst(ui,mark,"02   Blossom + Codex",641,359,89,399);
var mov=[[129,543],[130,540],[131,536],[132,530],[134,521],[136,494],[137,477],[139,461],[140,446],[141,432],[142,420],[143,410],[145,401],[146,393],[147,387],[148,381],[149,376],[152,367],[153,363],[155,358],[156,355],[158,353],[159,351],[161,349],[162,348],[164,347],[165,346.6],[167,346]];
var vv1=[];for(var i=0;i<mov.length;i++)vv1.push([mov[i][0],mov[i][1]+98+(301/3)*(543-mov[i][1])/197,359]);pos(brand,vv1,true);
// Top left badge. The precomposition bounds act as a fixed aperture.
var head=pc("UI • 02   |   Header",191,79);
var hdrF=[148,149,152,153,155,156,158,159,161,162,164,165,167,168,170,171,172,173,174,176,177,178,179,180,182];
function row(l,v,y){
 var arr=[];
 for(var k=0;k<v.length;k++)if(v[k])arr.push([hdrF[k],v[k]-36,y-75]);
 pos(l,arr,true);
}
var h1=label(head,"01   CODEX","CODEX",5,6,177,24,true,black,320,148,750);
row(h1,[198,185,136,117,93,84,77,71,61,58,55,52,48,46,44,43,43,42,41,41,41,41,41,41,41],81);
op(h1,[[148,45],[149,73],[152,100]]);
var h2=label(head,"02   Development","AI-ASSISTED DEVELOPMENT",5,36,177,9.4,true,black,5,152,750);
row(h2,[0,0,185,162,117,104,93,84,71,66,61,58,52,50,48,46,44,43,42,42,41,41,41,41,41],111);
op(h2,[[152,57],[153,80],[155,100]]);
var h3=label(head,"03   Workspace","WORKSPACE",4,53,137,18,false,black,0,153,750);
var h4=label(head,"04   OS","OS",151,53,31,18,true,black,0,153,750);
var pp=[0,0,0,197,162,136,117,103,83,76,70,65,57,54,51,49,47,45,44,43,42,41,40.6,40.3,40],po=[];
for(i=0;i<pp.length;i++)po.push(pp[i]?pp[i]+147:0);
row(h3,pp,128);row(h4,po,128);op(h3,[[153,53],[155,88],[156,100]]);op(h4,[[153,53],[155,88],[156,100]]);
inst(ui,head,"03   Workspace OS",131.5,114.5,148,750);
var foot=pc("UI • 03   |   Credit",193,26);
var ft=label(foot,"01   Credit","POWERED BY",4,6,92,9.6,false,black,14,149,750);
var ai=label(foot,"02   OpenAI","OPENAI",103,6,59,9.6,true,black,40,149,750);
var bar=rect(foot,"03   Cursor",169,8,17,4.7,black,149,750);
var ff=[149,152,153,155,156,158,159,161,162,164,165,167,168,170,171,172,173,174,176,177,178,180,182,183],
    xx=[1216,1176,1155,1126,1116,1108,1101,1090,1085,1081,1077,1072,1069,1067,1065,1064,1062,1061,1060,1059,1058,1057,1056,1056],
    xx2=[1233,1236,1237,1238,1239,1239,1239,1240,1240,1240,1240,1241,1241,1241,1241,1241,1241,1241,1241,1241,1242,1242,1242,1242],p1=[],p2=[],p3=[],clip=[];
for(i=0;i<ff.length;i++){
  p1.push([ff[i],xx[i]-1052,6]);p2.push([ff[i],xx[i]-1052+99,6]);
  p3.push([ff[i],xx2[i]-1052-17,8]);clip.push([ff[i],box(0,0,(xx2[i]-1052-21)*K,26*K)]);
}
pos(ft,p1,true);pos(ai,p2,true);pos(bar,p3,true);
var ct=pc("UI • 04   |   Credit reveal",193,26);
var ink=inst(ct,foot,"Reveal",96.5,13,149,750);
seq(mask(ink,"Measured reveal"),clip,true);
bar.moveToBeginning();
var cursor=rect(ct,"Cursor",169,8,17,4.7,black,149,750);pos(cursor,p3,true);
bar.enabled=false;
var cr=inst(ui,ct,"04   Powered by OpenAI",1148.5,644,149,750);
op(cr,[[149,42],[152,76],[153,94],[155,100]]);
pos(cr,[[399,1148.5,644],[403,1042,644],[409,808,644],[415,558,644],[421,362,644],[428,242,644],[435,177,644],[446,145,644],[459,134,644],[477,132.5,644],[497,132.5,644]],false);
// Stateful text. All replacement moments retain the single leader.
var dash=rect(ui,"05   State leader",547+301/3,359.2,4.7,2.1,black,149,399);
op(dash,[[149,36],[152,72],[155,100]]);
var status=label(ui,"06   ID confirmed","ID CONFIRMED : NOX",560+301/3,355,235,10.7,false,black,0,152,252);
tr(status,"Scale").setValue([99.2513885498047,95.1673965454102]);
tr(status,"Anchor Point").setValue([3.70262813568115,-33.0075721740723]);
type(status,[152,155,158,159,161,162,165,167,168,173,198,202,207],[1,2,4,5,7,8,9,11,12,14,16,17,18]);
var req=label(ui,"07   Request","REQUEST RECEIVED",556+301/3,355,138,11.2,false,black,0,255,321);
type(req,[255,257,260,261,262,263,264,267,268,270,272,273,276,279],[1,2,3,4,5,6,7,9,10,12,13,14,15,16]);
var proc=label(ui,"08   Process","START PROCESSING...",556+301/3,356,145,10,false,black,0,323,399);
type(proc,[323,326,327,328,329,332,333,334,335,336,338,339,341,342,348,354,360,377,395],[1,2,3,4,5,7,8,9,11,12,13,14,15,16,17,18,19,16,17]);
// BAILI, five independently keyframed letters contracting from the centre.
var baili="BAILI",entry=[402,405,399,404,408];
var contract=[[399,922,109,1.7],[406,962,89,1.62],[412,1003,63,1.49],[418,1030,50,1.36],[425,1049,38,1.25],[432,1061,31,1.14],[440,1068,26,1.07],[443,1070,24,1.04],[444,1040,39,1.44],[446,1044,38,1.40],[447,1071,23,1.02],[448,1039,40,1.46],[449,1044,38,1.41],[450,1073,21,1.01],[455,1074,20,1],[467,1075,19,1],[470,1074,22,1.04],[472,1075,19,1],[473,1074,21,1.03],[475,1074,21,1.03]];
for(i=0;i<5;i++){
  var w=[10,11,2,9,2][i],bl=label(ui,"09   BAILI  "+(i+1),baili.charAt(i),0,0,w,11,false,black,0,entry[i],476);
  var bp=bl.property("ADBE Text Properties").property("ADBE Text Document"),bd=bp.value;
  bd.applyStroke=true;bd.strokeColor=[.92,.913,.90];bd.strokeWidth=12;bd.strokeOverFill=false;bp.setValue(bd);
  var sc=tr(bl,"Scale").value,ps=[],ss=[];
  for(var j=0;j<contract.length;j++){
    var kf=contract[j],f=kf[0],s=kf[3],cx=kf[1]+(i-2)*kf[2];
    ps.push([f,cx-w*s/2,360-5.5*s]);ss.push([f,[sc[0]*s,sc[1]*s]]);
  }
  pos(bl,ps,false);seq(tr(bl,"Scale"),ss,false);
  op(bl,[[entry[i],22],[entry[i]+1,45],[entry[i]+3,78],[entry[i]+6,100],[444,26],[445,28],[446,29],[447,100],[448,21],[449,26],[450,100],[470,69],[472,100],[473,64],[475,64]]);
}
// Welcome card in its own comp. Local centre is x=200, with the same y as the footage.
var welcome=pc("UI • 05   |   Welcome home",400,720);
var flash=rect(welcome,"01   Flash field",53,212,294,204,black,497,503);
op(flash,[[497,100],[498,0],[500,78],[501,0],[502,100]]);
var heading=label(welcome,"02   Welcome • positive","WELCOME HOME",67,277,266,27,true,black,0,501,750);
op(heading,[[501,83],[502,0],[504,34],[506,100]]);
var whiteTitle=label(welcome,"03   Welcome • negative","WELCOME HOME",67,277,266,27,true,white,0,497,503);
op(whiteTitle,[[497,100],[498,0],[500,54],[501,0],[502,100]]);
var under=label(welcome,"04   NOX  /  LXXVII","NOX  /  LXXVII",201.090947233586/3,322,797.818105532828/3,23,true,black,154,520,750);
op(under,[[520,100],[522,0],[525,100]]);
var blackPanel=rect(welcome,"05   Inverse field",63,313,274,41,black,520,750);
var sweep=[[520,3],[521,26],[525,150],[526,174],[527,192],[528,207],[530,219],[531,229],[532,237],[533,244],[534,250],[536,255],[537,260],[538,263],[539,266],[540,268],[542,270],[543,272],[544,273],[545,273],[546,274]],sw=[],ms=[];
var over=label(welcome,"06   NOX  /  LXXVII • inverse","NOX  /  LXXVII",201.090947233586/3,322,797.818105532828/3,23,true,white,154,520,750);
var ar=tr(over,"Anchor Point").value,sc2=tr(over,"Scale").value;
for(i=0;i<sweep.length;i++){
 var step=sweep[i],edge=ar[0]+(step[1]-(201.090947233586/3-63))*K*100/sc2[0];
 sw.push([step[0],[100*step[1]/274,100]]);
 ms.push([step[0],box(ar[0]-100,ar[1]-90,edge,ar[1]+240)]);
}
seq(tr(blackPanel,"Scale"),sw,true);op(blackPanel,[[520,100],[522,0],[525,100]]);
seq(mask(over,"Inverse reveal"),ms,true);
op(over,[[520,100],[522,0],[525,100],[527,0],[530,100]]);
// Optical offsets from approved type specimen. Keep the reveal in panel coordinates.
function optical(l,inv,cfg){
 var a=l.property("ADBE Text Properties").property("ADBE Text Document"),d=a.value;
 if(d.text!=="NOX  /  LXXVII"||d.font!=="HelveticaNeue-Bold")throw Error("Unexpected text");
 var ix=[0,1,2,5,8,9,10,11,12,13],i,j;
 for(i=0;i<ix.length;i++){
  var k=ix[i],g=d.characterRange(k,k+1);
  g.horizontalScale=cfg.h[i];
  if(i<9){
   var v=Math.round(cfg.tr[i]);
   if(i===2||i===3){g.tracking=v+460;for(j=1;j<=2;j++)d.characterRange(k+j,k+j+1).tracking=-76}
   else g.tracking=v;
  }
 }
 a.setValue(d);
 var t=l.transform,old=t.position.value,anc=t.anchorPoint.value,sc=t.scale.value;
 t.position.setValue([cfg.x,cfg.y]);t.scale.setValue([sc[0],sc[1]*cfg.v]);
 if(inv){
  var m=l.property("ADBE Mask Parade").property(1).property("ADBE Mask Shape");
  for(i=1;i<=m.numKeys;i++){
   var h=m.keyValue(i),vs=h.vertices;
   for(j=0;j<vs.length;j++){
    vs[j][0]+=(old[0]-cfg.x)*100/sc[0];
    vs[j][1]=anc[1]+(vs[j][1]-anc[1]+(old[1]-cfg.y)*100/sc[1])/cfg.v;
   }
   h.vertices=vs;m.setValueAtKey(i,h);
  }
 }
}

var letterConfig={"x": 212.74960202306016, "y": 966.5783881388129, "h": [0.984, 0.986, 0.9995, 0.993, 0.984, 0.9995, 0.9995, 0.987, 1.012, 1.012], "v": 0.9785725268807111, "tr": [341.0, 331.0, -535.0, -534.0, 334.0, 322.0, 330.0, 331.0, 320.0]};
optical(under,false,letterConfig);optical(over,true,letterConfig);
var fc=blackPanel.property("ADBE Root Vectors Group").property(2).property("ADBE Vector Fill Color");
seq(fc,[[520,black],[527,gray],[530,black]],true);
// Match v03 character shapes and vertical position. Solve the typographic tracking only.
var tag=label(ui,"12   Two-frame tag | tracking","WORKSPACE OS",101/3,421.6,256,19,true,black,100,566,568);
var tagScale=tr(tag,"Scale").value;
tr(tag,"Scale").setValue([tagScale[0]*1.6,tagScale[1]*1.6]);
var tp=tag.property("ADBE Text Properties").property("ADBE Text Document"),td=tp.value;
var best=100,err=10000;
for(var trk=160;trk<650;trk+=1){
 td.tracking=trk;tp.setValue(td);
 var bounds=tag.sourceRectAtTime(T(566),false),dx=bounds.width*tagScale[0]*.016-1739;
 if(Math.abs(dx)<err){best=trk;err=Math.abs(dx)}
 if(dx>0)break;
}
td.tracking=best;tp.setValue(td);
var rr=tag.sourceRectAtTime(T(566),false);tr(tag,"Anchor Point").setValue([rr.left,rr.top]);
tag.comment="v03 font / tracking "+best+" / projected width "+(rr.width*tagScale[0]*.016);
var group=inst(ui,welcome,"10   Welcome group",251,348,497,750);
tr(group,"Anchor Point").setValue([K*200,K*314]);
tr(group,"Scale").setValue([160,160]);
pos(group,[[520,251,348],[521,259,348],[524,290,348],[527,329,348],[530,359,348],[534,379,348],[539,390,348],[546,394,348]],false);
var seal=logo(ui,"11   Blossom  |  kick accents",95,349,124,520,750,false);
var v=tr(seal,"Scale").value[0];
seq(tr(seal,"Scale"),[[520,[v*.03,v*.03]],[523,[v*.18,v*.18]],[527,[v*.55,v*.55]],[531,[v*.91,v*.91]],[535,[v,v]]],false);
pos(seal,[[520,20,349],[524,43,349],[527,71,349],[531,89,349],[535,95,349]],false);
var pulse=[[520,-40],[524,-40]],beats=eval('('+FileRead(root+'/工程/beats.json')+')'),turn=0;
function FileRead(name){var f=File(name);f.open("r");var s=f.read();f.close();return s}
for(var stepIndex=3;stepIndex<beats.length;stepIndex++){
 var frame=beats[stepIndex];
 if(stepIndex>3)pulse.push([frame-3,turn]);
 var advance=stepIndex===3?40:(stepIndex%4===0?60:30);
 if(stepIndex===3)turn=-40;
 pulse.push([frame-2,turn+advance*.075],[frame-1,turn+advance*.26],[frame,turn+advance*.58],[frame+1,turn+advance*.80],[frame+2,turn+advance*.914],[frame+4,turn+advance*.983],[frame+6,turn+advance]);
 turn+=advance;
}
seq(tr(seal,"Rotate Z"),pulse,false);
var master=inst(c,ui,"UI  •  CODEX   |   30 fps",640,360,0,750);
return master;
}
