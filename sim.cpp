// Physical-node implicit trapezoids. Adapted from the supplied transition
// study. One point represents all off rows in these particular launches.
#include "finger.hpp"
#include <map>
#include <tuple>
#include <vector>
using namespace std;
using X=array<double,8>; // XL YH L H A B offX offY (order independent of data)
enum { Idle, Read, Same, Flip };
struct Run {
    const int *d;
    double v,delta,pre,write,reset;
    X load;
    int off,corner;
    Finger<double> models[2];
    Run(const int* z,int c):d(z),corner(c),
        models{{0,heat(z,c)},{1,heat(z,c)}} {
        auto choose=[&](int a,int k){
            return c==4?.5*(z[a]+z[a+1]):double(z[a+k]);
        };
        off=c==4?1:c%2;
        v=.001*choose(6,c/2);
        delta=c==4?0:.001*z[10];
        for(int j=0;j<8;j++)load[j]=choose(11+2*(j>=6?0:j/2),1);
        pre=choose(17,0);write=choose(19,0);reset=choose(21,0);
    }
    static double heat(const int*z,int c){
        return c==4?.5*(z[8]+z[9]):double(z[9-c/2]);
    }
    X launch(int op){
        double s=corner==4?0:.001,l=90*s;
        X x{l,v-l,v+75*s,v-75*s,v+85*s,v-85*s,l,v-l};
        if(op==Flip)x[0]=v,x[1]=0;
        if(off)swap(x[6],x[7]);
        return x;
    }
    struct B { X q{},i{}; };
    B stamp(X x,double w,double tail,int sw,bool rst){
        B b;
        for(int j=0;j<8;j++)b.q[j]=load[j]*x[j];
        double a[]={x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7],0,v,w,tail};
        auto fet=[&](int p,int count,int D,int G,int S,int shift){
            int h=1-2*p;
            double u=h*(a[D]-p*v),y=h*(a[G]+delta*shift-p*v),r=h*(a[S]-p*v);
            auto z=models[p].eval(u,y,r,u<r);
            int wire[]={D,G,S};
            for(int j=0;j<3;j++){
                int k=wire[j];
                if(k>=8)continue;
                int m=count*h*((k==2||k==3)&&S>=6&&S<8?d[0]-1:1);
                b.q[k]+=z.q[j]*m;
                b.i[k]-=z.i[j]*m;
            }
        };
        for(int j:{0,6}){
            fet(0,d[1],j,j+1,8,-1);fet(1,d[2],j,j+1,9,-1);
            fet(0,d[1],j+1,j,8,1);fet(1,d[2],j+1,j,9,1);
            fet(0,d[3],2,j?8:10,j,-1);fet(0,d[3],3,j?8:10,j+1,-1);
        }
        fet(0,d[4],4,3,11,-1);fet(0,d[4],5,2,11,1);
        fet(1,d[5],4,5,9,-1);fet(1,d[5],5,4,9,1);
        if(sw){
            b.i[2]+=sw==2?-write*x[2]:pre*(v-x[2]);
            b.i[3]+=(sw==2?write:pre)*(v-x[3]);
        }
        if(rst)for(int j:{4,5})b.i[j]+=reset*(v-x[j]);
        return b;
    }
    bool keeper(const X&x,int op){
        return x[6+off]<=.30&&x[7-off]>=.70&&(op>=Same||(x[0]<=.30&&x[1]>=.70));
    }
    bool finish(X x){
        if(off)swap(x[6],x[7]);
        for(int j=0;j<8;j++){
            double w=(j==0||j==6)?0:v;
            if(abs(x[j]-w)>(j==2||j==3?.075:j==4||j==5?.085:.090))return false;
        }
        return true;
    }
    int divide;
    void advance(X &x,int op,int par,int t){
        int r=par+60,h=par+36;
        int sw=op==Idle?1:op==Read?(t>=r):t<h?2:1;
        bool rst=op!=Read||t<par||t>=r;
        auto evaluate=[&](double time){
            auto ramp=[&](int a,int b){return v*max(0.,min({1.,(time-a)/12,(b-time)/12}));};
            double w=op==Idle?0:op==Read?ramp(0,r):ramp(12,h);
            double s=op==Read?v-ramp(par,r):v;
            return stamp(x,w,s,sw,rst);
        };
        B prev=evaluate(t);
        double dt=1./divide;
        for(int sub=1;sub<=divide;sub++){
            double inv[8][8]={};
            for(int j=0;j<8;j++)inv[j][j]=1/(load[j]+(j<2||j>=6?d[1]+d[2]:j<4?
                .5*d[0]*d[3]+.5*dt*(sw==2?write:sw?pre:0.):d[5]+.5*dt*(rst?reset:0.)));
            X last{},dx{};
            for(int iter=0;;iter++){
                B b=evaluate(t+sub*dt);
                X z{};
                double err=0;
                for(int j=0;j<8;j++){
                    z[j]=b.q[j]-prev.q[j]-.5*dt*(b.i[j]+prev.i[j]);
                    if(!isfinite(z[j]))throw Split{};
                    err=max(err,abs(z[j]));
                }
                if(err<2e-10){prev=b;break;}
                if(iter>25)throw Split{};
                if(iter){
                    X y;
                    double norm=0;
                    for(int j=0;j<8;j++)y[j]=z[j]-last[j],norm+=y[j]*y[j];
                    if(!(norm>0))throw Split{};
                    for(int j=0;j<8;j++){
                        double e=dx[j];
                        for(int k=0;k<8;k++)e-=inv[j][k]*y[k];
                        for(int k=0;k<8;k++)inv[j][k]+=e*y[k]/norm;
                    }
                }
                last=z;
                for(int j=0;j<8;j++){
                    dx[j]=0;
                    for(int k=0;k<8;k++)dx[j]-=inv[j][k]*z[k];
                    x[j]+=dx[j];
                }
            }
        }
    }
};
struct Trace { X x; int until=0; bool failed=false; };
extern "C" int minimum(const int *d,int div,int *result){
  try{
    environment();
    vector<Run> samples;
    for(int c=0;c<5;c++){
        samples.emplace_back(d,c);samples.back().divide=div;
    }
    map<tuple<int,int,int>,Trace> data;
    int calls=0;
    auto passes=[&](int op,int par,int limit){
      for(auto &s:samples){
        Trace &a=data[{op,par,s.corner}];
        if(a.failed)return false;
        if(!a.until)a.x=s.launch(op);
        if(!s.keeper(a.x,op))return false;
        while(a.until<limit){
            s.advance(a.x,op,par,a.until);
            ++a.until;++calls;
            if(!s.keeper(a.x,op)||(op==Read&&par+44<=a.until&&a.until<=par+48&&a.x[5]-a.x[4]<.5)){
                a.failed=true;return false;
            }
        }
        if(!s.finish(a.x))return false;
      }
      return true;
    };
    for(int c=84;c<=644;c+=8){
        if(!passes(Idle,0,c))continue;
        int f=16;
        while(f<=400&&f+68<=c&&!passes(Read,f,c))f+=8;
        if(f>400||f+68>c)continue;
        for(int w=0;w<=400&&w+44<=c;w+=8)
          if(passes(Flip,w,c)&&passes(Same,w,c)){
            result[0]=c;result[1]=f;result[2]=w;result[3]=calls;
            return 1;
          }
    }
    return 0;
  }catch(...){return -1;}
}
