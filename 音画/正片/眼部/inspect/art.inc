#include <iomanip>
void sketch(){
 ofstream out("eyes.json");
 out << fixed << setprecision(1) << "[";
 int order=0;
 auto path=[&](double w,int first,int last,auto sample,int m){
  if(order++)out<<",\n";
  out<<"{\"name\":\"Lashes\",\"width\":"<<w<<",\"start\":"<<first<<",\"end\":"<<last<<",\"points\":[";
  for(int i=0;i<=m;i++){
   D a=sample(i*1./m);
   out<<(i?",":"")<<"["<<a.first+1080<<","<<a.second+1820<<"]";
  }
  out<<"]}";
 };
 path(6.3,435,462,[](double t){double x=107+707*t;return D(x,Closed(x));},80);
 path(3.6,439,466,[](double t){double x=811-704*t;return D(x,Closed(x)-(U(x)-T(x))*.73);},80);
 path(2.5,441,449,[](double t){double x=254+212*t;return D(x,fbase(x));},24);
 path(2.5,450,462,[](double t){double x=488+290*t;return D(x,fbase(x));},36);
 path(1.5,456,471,[](double t){double x=336+330*t;return D(x,Closed(x)-7.0*sin(t*3.14159));},38);
 int k=0;
 for(auto t:ts){
  auto v=gesture(t,1);
  path(3.8-k*.3,450+2*k,466+2*k,[v](double z){double a=1-z;return D(v.rootx*a*a+2*v.controlx*a*z+v.endx*z*z,v.rooty*a*a+2*v.controly*a*z+v.endy*z*z);},12);
  k++;
 }
 for(int x:{362,407,453,471,514,549,598,623,676}){
  int d=(x-362)/35;
  path(1.6,459+d,469+d,[x](double t){return D(x-(570-x)*.11*t-11.0*t*(1-t),Closed(x)+t*(31+7*cos(x)));},8);
 }
 out<<"]\n";
}
