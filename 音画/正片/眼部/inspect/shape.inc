Curve outer={{144,258},{171,281},{205,304},{236,321},{260,331},{290,337},{324,350}};
Curve tip={{224,294},{244,340},{268,407},{300,510},{335,618},{365,711}};
Curve fbase={{207,362},{234,348},{287,330},{362,322},{440,324},{516,329},{600,340},{690,368},{746,402},{811,453}};
Curve ridge={{215,344},{286,300},{342,278},{400,264},{455,257},{525,252},{584,258},{653,271},{721,306},{779,352},{813,410}};
V hair(int x,int y){
 double edge=boundary(y);
 V c=get(x,y);
 double r=outer(x),a=sm(144,189,x)*sm(300,272,x);
 double h=sm(3.1,0,abs(y-r)-1.5)*a;
 if(x<228&&y<332)c=mix(c,(sample(x,r-5)+sample(x,r+5))*.5,h);
 double k=sm(98,122,x)*sm(T(x)-7,T(x),y)*sm(U(x)+8,U(x),y);
 if(x>98&&x<232){
  double j=sm(T(x)-3,U(x)+4,y);
  V low=sample(x,U(x)+12);
  V hi=sample(x,T(x)-8);
  c=mix(c,mix(hi,low,j),k);
 }
 return c;
}
// Paths use eye-local coordinates measured from the original at 1:1.
Curve edgeShade={{160,373},{196,348},{227,322},{260,300},{302,279},{340,265},{360,266},{400,278},{445,303},{495,341},{580,418}};
Curve strandShadeL={{150,383},{190,386},{220,393},{250,406},{275,421},{300,442},{323,469},{347,504}};
Curve strandShadeR={{150,450},{190,450},{220,452},{248,461},{272,465},{301,473},{325,486},{347,504}};
V complexion(int x,int y,double z,double lid) {
 double f=ridge(x)+(fbase(x)-ridge(x))*z;
 double b=boundary(y);
 unsigned hash=uint32_t(x)*2654435761u+uint32_t(y)*4048070323u;hash=(hash^(hash>>15))*23265211u;hash^=hash>>9;
 double grain=6.1*(double(hash&255)/255.-.5)+.5*sin(x*.58+y*.62);
 V c={255,234,244};
 c=c+V{0,5,3}*sm(500,780,x)-V{0,14,12}*g(x,367,115)*g(y,437,115);
 c=c-V{6,21,14}*g(y,lid-25,40);
 c=c+V{grain,grain,grain};
 double fall=sm(220,365,x)*sm(786,665,x);
 c=c-(V{16,35,33}*g(y,f,12)+V{43,65,55}*g(y,f,2.8))*fall;
 c=c-V{3,13,14}*g(y,f+5,34);
 c=c+V{11,13,14}*g(y,f+20,12)*g(x,520,155);
 double sh=sm(edgeShade(y)+4,edgeShade(y)-4,x);
 c=c-V{32,41,32}*sh;
 c=c-V{12,19,8}*g(x,b+18,40);
 double ht=0.94*sm(b+2,b-3,x);
 c=mix(c,V{249,244,255}-V{28,33,19}*g(x,b-2,17),ht);
 c=c-V{55,70,58}*g(x,b,2.4);
 double strand=sm(strandShadeL(y)-3,strandShadeL(y)+3,x)*sm(strandShadeR(y)+4,strandShadeR(y)-4,x)*sm(349,316,y);
 c=c-V{23,35,27}*strand-V{9,13,9}*g(x,strandL(y)-5,12)*sm(349,315,y);
 double glow=grain*.065;
 c=c+V{15,20,21}*(g(x,555,90)*g(y,lid-48,14)*(glow+1));
 return c;
}
void layers(double z){
 for(int x=95;x<823;x++){
 double u=U(x),t=T(x),l=Lower(x), c=Closed(x);
 double move=z*(c-u);
 double up=u+move, down=l+z*(c-l)*sm(260,318,x);
 double amp=1-.27*z;
 for(int y=185;y<620;y++){
  V orig=get(x,y);
  double e=sm(95,106,x)*sm(823,808,x)*sm(190,229,y)*sm(620,585,y);
  double sy=(y-up)/amp+u;
  V sk=complexion(x,y,z,up);
  double b=boundary(y);
  V hairColor=hair(x,y);
  double reach=sm(202,222,x)*sm(196,236,y)*sm(shadowR(y)+4,shadowR(y)-1,x);
  reach*=sm(b-12,b+4,x);
  reach=max(reach,sm(244,235,x)*sm(224,240,x)*sm(b-6,b+2,x));
  V sc=mix(hairColor,sk,reach);
  V bottom=sample(x,y+min(30.,max(-24.,l-down))*sm(down+115,down+34,y)*sm(down-29,down-6,y));
  bottom=bottom-V{40,32,23}*(sm(301,333,x)*sm(802,755,x)*g(y,up+6,20)*sm(0,.31,z));
  if(x<341&&x>247)bottom=mix(bottom,sample(x,y+(l-down)*sm(down+71,down+19,y)),sm(275,298,x)*sm(335,310,x));
  double under=sm(up-2,up+2,y)*sm(270,300,x);
  double bg=sm(up+8,up+29,y)*sm(315,268,x);
  sc=mix(sc,bottom,under);
  sc=mix(sc,orig,bg);
  V fg=sourceLash(x,sy);
  double m=lashMask(x,sy,fg);
  double a=e*(1-fore(x,y))*sm(0,.04,z);
  m*=a;
  baseplate[y][x]=P(sc,a);lashes[y][x]=P(fg,m);
  render[y][x]=P(mix(mix(orig,sc,a),fg,m));
 }
 }
}
