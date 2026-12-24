#include <fstream>
struct Tip { double x,y,m,n,w; };
Tip ts[]={
 {283,339,141,259,8},{336,314,276,245,8},{388,309,337,240,6},{522,300,505,238,4.5},{582,306,573,255,3.2},{706,353,721,320,3},
};
struct Blink {double rootx,rooty,controlx,controly,endx,endy;};
Blink gesture(Tip t,double z){
 double rt=t.x, r=t.y+4;
 double q=U(rt)+(Closed(rt)-U(rt))*z;
 double ry=q+(r-U(rt))*(1-.27*z)*(1-.84*sm(.48,.94,z));
 double len=rt-t.m;
 double b=z*z*(3-2*z);
 double ex=t.m+b*(len-max(22.,len*.72+10));
 double ey=t.n+b*(q+35.-t.n);
 double cx=rt-(rt-ex)*.63;
 double cy=ry+(ey-ry)*.24+13-14*z;
 return {rt+5,ry,cx,cy,ex,ey};
}
void stroke(Blink v,double w,double o){
 int l=std::max(0,int(std::min({v.rootx,v.controlx,v.endx})-25)), r=std::min(W,int(std::max({v.rootx,v.controlx,v.endx})+25));
 int u=std::max(0,int(std::min({v.rooty,v.controly,v.endy})-25)), b=std::min(H,int(std::max({v.rooty,v.controly,v.endy})+25));
 for(int y=u;y<b;y++)for(int x=l;x<r;x++){
  double t=0,md=1e10;
  for(int i=0;i<=90;i++){
   double z=i/90.,a=1-z;double dx=x-(v.rootx*a*a+2*v.controlx*a*z+v.endx*z*z),dy=y-(v.rooty*a*a+2*v.controly*a*z+v.endy*z*z);double ds=dx*dx+dy*dy;
   if(ds<md)md=ds,t=z;
  }
  double k=sqrt(md),rad=w*.5*pow(1-t,.9);
  double m=sm(rad+1.1,rad-1.1,k)*sm(1,.91,t)*sm(0,.20,t)*o;
  if(!m)continue;
  V paint=mix({73,36,79},{120,77,122},sm(rad-.3,0,k)*.75);
  Pix fg=lashes[y][x],rc=render[y][x];
  double old=fg.a/255.;double a=old*(1-m)+m;
  lashes[y][x]=P((V{double(fg.r),double(fg.g),double(fg.b)}*(old*(1-m))+paint*m)*(1/a),a);
  render[y][x]=P(mix({double(rc.r),double(rc.g),double(rc.b)},paint,m));
 }
}
void spikes(double z){
 if(z<=0)return;
 for(auto t:ts){
  auto v=gesture(t,z);
  stroke(v,t.w*1.22,.94);
 }
 double b=sm(.4,1,z);
 stroke({356,378+91*z,270-16*b,405+67*z,216-13*b,404+96*z},8,.78);
 stroke({395,363+110*z,328-11*b,380+109*z,266,390+128*z},7,.68*b);
 stroke({486,348+142*z,431,360+127*z,388,406+130*z},5,.7*b);
 stroke({579,349+145*z,531,360+142*z,518,395+139*z},4,.63*b);
}
