#include <cstdio>
#include <vector>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>
#include <cstdlib>
#include <initializer_list>
using namespace std;
const int W=920,H=760;
struct Pix { uint8_t r,g,b,a; };
struct V {
 double r,g,b;
 V operator+(V o) const{return {r+o.r,g+o.g,b+o.b};}
 V operator-(V o) const{return {r-o.r,g-o.g,b-o.b};}
 V operator*(double a) const{return {r*a,g*a,b*a};}
};
Pix im[H][W],render[H][W],baseplate[H][W],lashes[H][W];
double cl(double x){return max(0.,min(1.,x));}
double sm(double a,double b,double x){x=cl((x-a)/(b-a));return x*x*(3-2*x);}
double g(double x,double d,double s){return exp(-pow((x-d)/s,2));}
V mix(V a,V b,double k){return a+(b-a)*cl(k);}
V get(int x,int y){Pix c=im[min(H-1,max(0,y))][min(W-1,max(0,x))];return {double(c.r),double(c.g),double(c.b)};}
V sample(double x,double y){int i=floor(x),j=floor(y);return mix(mix(get(i,j),get(i+1,j),x-i),mix(get(i,j+1),get(i+1,j+1),x-i),y-j);}
inline uint8_t v8(double v){return uint8_t(round(255*cl(v/255)));}
Pix P(V q,double a=1){return {v8(q.r),v8(q.g),v8(q.b),v8(255*a)};}
using D=pair<double,double>;
struct Curve{
 vector<D> p;
 Curve(initializer_list<D> l):p(l){}
 double operator()(double x) const {
  int n=p.size();if(x<=p[0].first)return p[0].second;if(x>=p.back().first)return p.back().second;
  for(int i=1;i<n;i++)if(x<=p[i].first){
   D a=p[max(i-2,0)], b=p[i-1], c=p[i], d=p[min(n-1,i+1)];
   double w=c.first-b.first,t=(x-b.first)/w,k=(c.second-a.second)/(c.first-a.first),j=(d.second-b.second)/(d.first-b.first);
   return b.second+(c.second-b.second)*t*t*(3-2*t)+w*t*(1-t)*(k*(1-t)-j*t);
  }return 0.;
 }
};
Curve U={{100,317},{116,330},{140,348},{160,360},{180,370},{200,380},{220,386},{240,393},{260,400},{276,403},{300,395},{320,387},{350,376},{380,366},{420,355},{460,349},{500,346},{540,348},{580,351},{620,359},{660,370},{700,387},{720,400},{740,411},{760,425},{780,437},{800,454},{820,471}};
Curve T={{100,317},{120,330},{160,349},{200,355},{220,355},{240,352},{260,348},{280,343},{310,325},{350,314},{380,307},{420,300},{465,292},{500,292},{545,296},{590,304},{620,314},{660,328},{700,347},{725,366},{750,380},{775,409},{800,444},{820,470}};
Curve Lower={{245,395},{270,404},{300,430},{325,452},{350,477},{380,493},{420,509},{460,518},{495,518},{550,514},{605,507},{660,502},{700,500},{750,500},{800,475},{820,471}};
Curve Closed={{100,384},{117,395},{152,411},{190,423},{230,432},{265,441},{310,455},{360,472},{425,487},{493,495},{570,496},{635,492},{705,483},{760,474},{795,469},{820,471}};
Curve fold={{225,350},{270,312},{345,281},{400,266},{440,258},{500,253},{555,254},{610,263},{670,280},{720,302},{750,325},{780,352},{820,402}};
Curve strandL={{175,404},{200,407},{225,414},{250,423},{275,436},{295,449},{310,462},{330,482},{341,496},{347,504}};
Curve strandR={{175,435},{200,436},{225,437},{250,441},{275,452},{295,461},{310,471},{330,487},{341,499},{347,504}};
Curve boundary={{225,275},{260,255},{300,236},{330,225},{360,219},{380,222},{405,228},{430,237},{450,245},{490,265},{535,288},{565,313},{600,349}};
Curve shadowR={{190,650},{220,660},{260,685},{285,697},{310,717},{345,750},{410,808},{455,855}};
double fore(double x,double y){
 if(y>348||y<180)return 0;
 return sm(strandL(y)-1.5,strandL(y)+1.5,x)*sm(strandR(y)+1.5,strandR(y)-1.5,x)*sm(348,346,y);
}
V sourceLash(int x,double y){
 V q=sample(x,y);
 double a=fore(x,y);
 if(a>0){
 double l=strandL(y),r=strandR(y);
 q=mix(q,mix(sample(l-3,y),sample(r+3,y),cl((x-l)/(r-l))),a);
 }
 return q;
}
double lashMask(int x,double y,V q){
 double k=sm(U(x)+1.9,U(x)-2.4,y)*sm(T(x)-3,T(x)+3,y);
 if(x<309) k=max(k,sm(192,119,q.g)*sm(U(x)+9,U(x)-2,y)*sm(T(x)-7,T(x)+2,y));
 return k;
}
#include "shape.inc"
#include "tips.inc"
void save(string path,Pix p[H][W]){
 auto f=fopen((path+".raw").c_str(),"wb");fwrite(p,1,sizeof(im),f);fclose(f);
}
#include "art.inc"
int main(int n,char**argv){
 sketch();if(n==1)return 0;auto f=fopen("inspect/eye.rgba","rb");fread(im,1,sizeof(im),f);fclose(f);
 for(int i=1;i<n;i++){
 string key=argv[i];memcpy(render,im,sizeof(im));layers(stod(key)/100);spikes(stod(key)/100);
 save("inspect/p"+key,render);
 if(stoi(key)%4==0){char v[20];snprintf(v,sizeof(v),"%03d",stoi(key)/4);save("Lid/Lid_"+string(v),baseplate);save("Lash/Lash_"+string(v),lashes);}
 }
}
