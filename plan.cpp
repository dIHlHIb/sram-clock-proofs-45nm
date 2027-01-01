// Untrusted proposal engine. Every number that matters is recomputed from
// integer boxes by check.py and the separate interval library.
#include "finger.hpp"
#include <map>
#include <cstdint>
#include <vector>
using namespace std;
using Quad=array<int,4>;
using Pair=array<int,2>;
using Z=long long;
static map<Pair,Finger<double>> modelBank;
struct Memo {
    uint64_t key=0;
    Pins<double> value;
};
static vector<Memo> table;
extern "C" void resetSearch(){table.clear();modelBank.clear();}
static const Pins<double>& sample(int pm,int t,int d,int g,int b) {
    uint64_t key=((((uint64_t(1+pm)*128+t)*8192+(d+3000))*8192+(g+3000))*8192+(b+3000));
    auto& e=table[(key*11400714819323198485ull)>>(64-19)];
    if(e.key!=key){
        auto& f=modelBank.try_emplace({pm,t},pm,t).first->second;
        e.value=f.eval(d*.001,g*.001,b*.001,d<b);
        e.key=key;
    }
    return e.value;
}
int guess(int p,int j,int s,bool q,Pair temp,Pair D,Pair G,Pair B){
    double best=-INFINITY;
    for(int i=0;i<=int(temp[0]!=temp[1]);i++)
    for(int h=0;h<=int(D[0]!=D[1]);h++)
    for(int k=0;k<=int(G[0]!=G[1]);k++)
    for(int l=0;l<=int(B[0]!=B[1]);l++){
        auto& z=sample(p,temp[i],D[h],G[k],B[l]);
        best=max(best,s*(q?z.q[j]:-z.i[j]));
    }
    if(!(abs(best)<500))throw Split{};
    return int(ceil(1e6*best));
}
#include <cstdio>
using Q=array<Z,2>;
using Walls=array<int,12>;
using Caps=array<Q,12>;
enum Op {Off,Idle,Read,Same,Flip,Trap};
struct State {
  int rows,n,p,a,ni,pf,v,V,d,dt,qp,ip;
  Pair temp,cap[3],conduct[3],word,source;
  Op op; int nf,mode,reset,dur,now=0;
  Walls g{};
  Caps k{};
  vector<int> history;
  bool trace;
  State(const int* z,Op act): rows(z[0]),n(z[1]),p(z[2]),a(z[3]),ni(z[4]),pf(z[5]),
       v(z[6]),V(z[7]),d(z[10]),dt(z[23]),qp(z[24]),ip(z[25]),temp{z[8],z[9]},
       word{0,0},source{v,V},op(act),nf(act==Off?4:12),mode(1),reset(1),dur(0),trace(z[26]){
    for(int i=0;i<3;i++){
      cap[i]={z[11+2*i],z[12+2*i]};
      conduct[i]={z[17+2*i],z[18+2*i]};
      if(op==Trap)cap[i][0]=cap[i][1];
    }
    for(int j=0;j<nf/2;j++){
      bool low=j==((op==Flip||op==Trap)?1:0);
      int b=op==Trap?0:j<2?90:j<4?75:85;
      g[j*2]=(low?0:V)+b;g[j*2+1]=b-(low?0:v);
    }
    for(int i=0;i<nf;i++)k[i]=charge(i,-g[i^1],g[i],1);
  }
  Pair rev(Pair u){return {v-u[1],V-u[0]};}
  int offLimit(int from){
    return from<12000?164:from<24000?120:90;
  }
  Z stamp(int i,int l,int h,bool q,int sign){
    const int j=i/2,s=sign*(i%2?-1:1);
    auto val=[&](int r){
      if(j==r)return i%2?Pair{-h,-l}:Pair{l,h};
      return Pair{-g[r*2+1],g[r*2]};
    };
    const Pair zero{0,0},rail{v,V};
    auto pin=[&](int pm,int port,Pair D,Pair G,Pair B,int side,int off=0)->Z{
      int u=-d,w=d;
      if(op==Trap)u=w=side?d:-d;
      if(pm){D=rev(D);G=rev(G);B=zero;swap(u,w);u=-u;w=-w;}
      int sg=s*(1-2*pm);
      int tol=q?(off?min(qp,1800):qp):port==1?12:off?35:dur?ip:min(ip,400);
      return guess(pm,port,sg,q,temp,D,{G[0]+u,G[1]+w},B)+tol;
    };
    if(j<2){
      Pair x=val(j),y=val(j^1),line=op==Off?Pair{-160,V+230}:val(j+2);
      return n*(pin(0,0,x,y,zero,j)+pin(0,1,y,x,zero,j^1))
            +p*(pin(1,0,x,y,rail,j)+pin(1,1,y,x,rail,j^1))
            +a*pin(0,2,line,word,x,0,op==Off);
    }
    Z driver=0;
    if(!q&&(j<4?mode:reset)){
      Pair c=conduct[j<4?mode-1:2];
      int u=(s>0?V:-v)-l;
      if(j==2&&mode==2)u=-l;
      if(j==2&&mode==3)u=(s>0?V:0)-l;
      driver=1000LL*max(u*c[0],u*c[1]);
    }
    if(j<4){
      Pair x=val(j);
      Z bit=pin(0,0,x,word,val(j-2),0);
      Z lo=pin(0,0,x,zero,{-offLimit(now-dur),200},0,1);
      Z hi=pin(0,0,x,zero,{v-200,V+200},0,1);
      return driver+a*(bit+(rows-1)*max(lo,hi))+ni*pin(0,1,val(7-j),x,source,j-2);
    }
    Pair x=val(j),y=val(j^1);
    return driver+ni*pin(0,0,x,val(7-j),source,5-j)
                +pf*(pin(1,0,x,y,rail,j-4)+pin(1,1,y,x,rail,5-j));
  }
  Q charge(int i,int l,int h,int side){
    Z b=side*stamp(i,l,h,true,side)*1000;
    Z u=1000000LL*(side>0?h:l);
    auto c=cap[i/4];
    return {b+c[0]*u,b+c[1]*u};
  }
  Z rate(int i,int m){return stamp(i,m,g[i],false,1);}
  int level(int i,Q t,int h,bool wall){
    int l=-g[i^1];
    while(l<h){
      int m=l+(h-l)/2;
      Q b=charge(i,m,wall?m:g[i],-1);
      if(b[0]>t[0]&&b[1]>t[1])h=m;else l=m+1;
    }
    return l;
  }
  struct Face {int cut; Q cost; Z r;};
  Face move(int i,int m){
    Z r=rate(i,m),cost=r*dur;
    Q bound{k[i][0]+cost,k[i][1]+cost};
    int l=-g[i^1];
    if(m>l){
      Q c=charge(i,l,m,1);
      for(int j:{0,1})bound[j]=max(bound[j],c[j]+max(0LL,cost));
    }
    return {m,bound,r};
  }
  Face best(int i){
    int l=-g[i^1],h=g[i],u=l;
    if(!dur){
      while(u<h){
        int m=u+(h-u)/2;
        if(rate(i,m)<=0)h=m;
        else u=m+1;
      }
      return move(i,u);
    }
    // Minimize the maximum of a transport and a last-crossing bound.
    while(u<h){
      int m=u+(h-u+1)/2;
      auto c=charge(i,l,m,1);
      Z cost=min(0LL,rate(i,m)*dur);
      if(min(c[0]-k[i][0],c[1]-k[i][1])<=cost)u=m;
      else h=m-1;
    }
    auto f=move(i,u);
    auto score=[&](const Face& x){return max(x.cost[0]-k[i][0],x.cost[1]-k[i][1]);};
    if(u<g[i]){
      auto b=move(i,u+1);
      if(score(b)<score(f))f=b;
    }
    if(f.r>0&&i>=4&&(i<8?mode:reset)){
      // A fast switch can overwhelm the explicit step. Try a stationary cut too.
      int x=u,y=g[i];
      while(x<y){
        int m=x+(y-x)/2;
        if(rate(i,m)<=0)y=m;else x=m+1;
      }
      auto b=move(i,x);
      if(score(b)<score(f))f=b;
    }
    return f;
  }
  void show(Walls b){
    for(int j=0;j<nf;j+=2)fprintf(stderr," %d..%d",-b[j+1],b[j]);
    fprintf(stderr,"\n");
  }
  void step(int t,Pair w,Pair src,int drive,int rst){
    now+=t; word=w;source=src;mode=drive;reset=rst;dur=t;
    Walls old=g;
    if(op==Trap)g[5]=5;
    for(int i=0;i<nf;i++)g[i]+=t?9:32;
    for(int rep=0;rep<24;rep++){
      Walls goal,m,end;
      Caps next;
      bool good=true,close=true;
      for(int i=0;i<nf;i++)if(g[i]>(i%2?480:1480))throw Split{};
      for(int i=0;i<nf;i++){
        auto f=best(i); next[i]=f.cost;m[i]=f.cut;
        Q peak;
        for(int j:{0,1})peak[j]=max(k[i][j],next[i][j])+1;
        int h=max(old[i],level(i,peak,i%2?490:1490,true)+2);
        if(!t&&f.r>0)h=max(h,g[i]+(rep<6?30:12));
        good&=h<=g[i];close&=h+6>=g[i];
        goal[i]=rep>=4?max(h,g[i]):h;
      }
      if(!good||(!close&&rep<4)){g=goal;continue;}
      int projection[2]={g[3],g[0]};
      // For a flip, transfer the other charge ceiling to the rate layer.
      if(op==Flip&&t>0)for(int i:{0,3}){
        int j=3-i;
        Q peak;
        for(int k0:{0,1})peak[k0]=max(k[j][k0],next[j][k0])+1;
        auto improve=[&](int u){
          int other=g[j],lower=g[i^1];
          g[i^1]=-u;
          int c=min(other,level(j,peak,other,false)+1);
          g[i^1]=lower;
          if(c>=other)return;
          g[j]=c;
          Z delta=rate(i,u)*dur;
          g[j]=other;
          Q a{k[i][0]+delta,k[i][1]+delta};
          if(u>-lower){
            auto b=charge(i,-lower,u,1);
            for(int r:{0,1})a[r]=max(a[r],b[r]+max(delta,0LL));
          }
          if(a[0]<=next[i][0]&&a[1]<=next[i][1]&&a!=next[i]){
            m[i]=u;
            next[i]=a;
            projection[i/3]=c;
          }
        };
        improve(m[i]);
        improve(max(-g[i^1],m[i]-6));
        improve(max(-g[i^1],m[i]-10));
      }
      history.push_back(t);
      history.insert(history.end(),projection,projection+2);
      for(int i=0;i<nf;i++){
        end[i]=level(i,next[i],g[i],false);
        if(end[i]<g[i])end[i]++;
      }
      for(int i=0;i<nf;i++)if(end[i]+end[i^1]<0)throw Split{};
      for(auto &b:{g,end,m})history.insert(history.end(),b.begin(),b.begin()+nf);
      if(trace){fprintf(stderr,"%d %d ",op,now);show(end);}
      if(op==Off){
        if(g[1]>offLimit(t?now-1:24000)||g[0]>200||g[2]>v+200||g[3]>200-V)throw Split{};
      }else{
        if(g[4]>v+230||g[5]>160||g[6]>v+230||g[7]>160)throw Split{};
        if((op==Idle||op==Read)&&(g[0]>300||g[3]>-700))throw Split{};
        if(op==Read&&sense&&-g[11]-g[8]<500)throw Split{};
      }
      g=end;k=next;
      return;
    }
    throw Split{};
  }
  bool sense=false;
  bool fits(){
    for(int j=0;j<nf/2;j++){
      int b=j<2?90:j<4?75:85;
      if(g[j*2]>(j?v:0)+b || g[j*2+1]>b-(j?V:0))return false;
    }
    return true;
  }
  // Stage boundaries are exact. Durations in fs.
  void run(int par,int cycle){
    Pair zero{0,0},rail{v,V};
    auto ramp=[&](int t,int h){return Pair{v*t/12000,(V*h+11999)/12000};};
    auto seg=[&](int len,int w,int src,int drive,int rst,int stepSize=0){
      int right=1000*len;
      for(int u=0;u<right;){
        int e=min(right,u+(stepSize?stepSize:dt));
        auto b=[&](int r){
          return r==0?zero:r==1?rail:r==2?ramp(u,e):ramp(12000-e,12000-u);
        };
        step(e-u,b(w),b(src),drive,rst);u=e;
      }
    };
    if(op==Trap){
      step(0,{0,V},rail,3,1);
      if(-g[1]<=300)throw Split{};
      return;
    }
    if(op==Read){
      seg(12,2,1,0,1);seg(par-12,1,1,0,1);
      seg(12,1,3,0,0);seg(32,1,0,0,0);
      sense=true;seg(4,1,0,0,0);sense=false;seg(12,3,2,0,0);
    }else if(op==Same||op==Flip){
      seg(12,0,1,2,1);seg(12,2,1,2,1);seg(par,1,1,2,1);seg(12,3,1,2,1);
    }
    // Recovery prefix. End with one arbitrary dwell, including zero.
    int stop=1000*cycle;
    while(now<stop){
      int jump=op<Read?12000:dt;
      step(min(stop-now,jump),zero,rail,1,1);
      if(fits()){
        State b=*this;
        try{
          b.step(0,zero,rail,1,1);
          if(b.fits()){*this=std::move(b);return;}
        }catch(Split&){}
      }
    }
    throw Split{};
  }
};
extern "C" int attempt(const int* z,int op,int par,int cycle,int *out){
  if(table.empty())table.resize(1<<19);
  try{
    State s(z,Op(op));
    try{
      s.run(par,cycle);
    }catch(Split&){
      out[0]=s.now;
      if(s.trace){fprintf(stderr,"failed %d %d ",op,s.now);s.show(s.g);}
      return 0;
    }
    out[0]=s.now;
    if(s.history.size()>190000)return 0;
    copy(s.history.begin(),s.history.end(),out+1);
    return int(s.history.size());
  }catch(...){out[0]=-1;return 0;}
}
