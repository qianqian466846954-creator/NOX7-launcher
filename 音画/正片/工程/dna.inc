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
