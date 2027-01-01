// Second physical model, differentiated terminal charges, classical RK4.
// All rows explicit. A sequence shares one state and one set of devices.
#include <normalized.hpp>
#include <array>
#include <vector>
#include <cstdint>
using namespace std;
namespace {
constexpr int M=40;
using Vec=array<double,M>;
Opt geometry(){
    Opt o;
    o.W=.5e-6;o.ad=.05e-12;o.as=.055e-12;o.pd=.80e-6;o.ps=.70e-6;
    return o;
}
struct Group {int p,k,d,g,s,units;};
struct Physical {
    const int* z;
    int rows,n,L,H,A,B;
    Mos nmos,pmos;
    double v,delta;
    Vec cap{};
    vector<Group> mos;
    uint32_t random=7823301;
    int trial;
    bool coin(){
        random=random*1664525u+1013904223u;
        return random>>31;
    }
    double load(int i){return z[i+(trial==1||coin())];}
    void group(int p,int count,int D,int G,int S,int adversary){
        int pos=0;
        for(int i=0;i<count;i++)pos+=trial==2?coin():adversary>0;
        if(pos)mos.push_back({p,pos,D,G,S,1});
        if(count-pos)mos.push_back({p,count-pos,D,G,S,-1});
    }
    Physical(const char* path,const int*d,int seed):
        z(d),rows(z[0]),n(2*rows+4),L(n-4),H(n-3),A(n-2),B(n-1),
        nmos(path,true,z[seed==1?9:8],geometry()),
        pmos(path,false,z[seed==1?9:8],geometry()),
        v(.001*z[seed==1?6:7]),delta(.001*z[10]),trial(seed){
        if(n+4>M)throw runtime_error("size");
        for(int i=0;i<L;i+=2){
            group(0,z[1],i,i+1,n,-1);group(1,z[2],i,i+1,n+1,-1);
            group(0,z[1],i+1,i,n,1);group(1,z[2],i+1,i,n+1,1);
            group(0,z[3],L,n+2,i,-1);group(0,z[3],H,n+2,i+1,-1);
        }
        group(0,z[4],A,H,n+3,seed==0?1:-1);
        group(0,z[4],B,L,n+3,seed==0?-1:1);
        group(1,z[5],A,B,n+1,-1);group(1,z[5],B,A,n+1,1);
        for(int j=0;j<n;j++)cap[j]=load(j<L?11:j<A?13:15);
    }
    int chosen;
    Vec f(Vec x,double w,double s,double dw,double ds,int drive,bool reset){
        x[n]=0;x[n+1]=v;x[n+2]=w;x[n+3]=s;
        Vec rhs{}; double mat[M][M]={};
        for(int j=0;j<n;j++)mat[j][j]=cap[j];
        for(auto r:mos){
            double sign=r.p?-1:1;
            double y=r.g==n+2 && r.s/2!=chosen ? 0 : x[r.g];
            y+=r.units*delta;
            auto norm=[&](double u){return sign*(u-r.p*v);};
            auto t=(r.p?pmos:nmos).norm(norm(x[r.d]),norm(y),norm(x[r.s]));
            int ids[]={r.d,r.g,r.s};
            for(int j=0;j<3;j++)if(ids[j]<n){
                int i=ids[j];
                rhs[i]-=r.k*sign*t.i[j].v;
                for(int a=0;a<3;a++){
                    int k=ids[a];
                    double c=r.k*t.q[j].d[a];
                    if(k<n)mat[i][k]+=c;
                    if(k==n+2&&r.s/2==chosen)rhs[i]-=c*dw;
                    if(k==n+3)rhs[i]-=c*ds;
                }
            }
        }
        if(drive)for(int j=L;j<=H;j++){
            double target=(drive==2&&j==L)||(drive==3&&j==H)?0:v;
            rhs[j]+=z[drive==1?17:19]*(target-x[j]);
        }
        if(reset)for(int j=A;j<=B;j++)rhs[j]+=z[21]*(v-x[j]);
        for(int j=0;j<n;j++){
            if(!(mat[j][j]>0))throw runtime_error("pivot");
            for(int i=j+1;i<n;i++)if(mat[i][j]){
                double m=mat[i][j]/mat[j][j];
                for(int k=j+1;k<n;k++)mat[i][k]-=m*mat[j][k];
                rhs[i]-=m*rhs[j];
            }
        }
        for(int i=n-1;i>=0;i--){
            for(int j=i+1;j<n;j++)rhs[i]-=mat[i][j]*rhs[j];
            rhs[i]/=mat[i][i];
        }
        return rhs;
    }
    Vec add(Vec x,Vec y,double h){for(int j=0;j<n;j++)x[j]+=h*y[j];return x;}
    void sequence(int C,int F,int P,int div,double *out){
        int a=rows-1;
        // 0 read, 1 write zero, 2 write one, 3 idle
        vector<array<int,2>> cmd={{1,0},{0,0},{2,a},{0,a},{0,0},{2,0},{1,0},
                                  {1,0},{3,a},{0,0},{1,a},{0,a},{0,1}};
        if(!trial)cmd={{1,0}};
        Vec x{};
        int bit[M];
        for(int i=0;i<rows;i++){
            bit[i]=i%2==0;
            for(int j=0;j<2;j++)x[2*i+j]=(bit[i]!=j?v:0)+(trial?(coin()?-.09:.09):0);
        }
        for(int i=L;i<n;i++)x[i]=v+(trial?(i<A?.075:.085)*(i%2?-1:1):0);
        double gap=2,dist=0,restart=2,old=2;
        for(auto pair:cmd){ int mode=pair[0],r=pair[1];
            chosen=r;
            auto ramp=[&](double t,int first,int last){return v*max(0.,min({1.,(t-first)/12,(last-t)/12}));};
            auto word=[&](double t){return mode==3?0:mode==0?ramp(t,0,F+60):ramp(t,12,P+36);};
            auto tail=[&](double t){return mode==0?v-ramp(t,F,F+60):v;};
            for(int u=0;u<C*div;u++){
                double h=1./div,t=u*h;
                int drive=mode==3?1:mode==0?(t<F+60?0:1):t<P+36?mode+1:1;
                bool rst=mode!=0||t<F||t>=F+60;
                double dw=(word(t+h)-word(t))/h,ds=(tail(t+h)-tail(t))/h;
                auto slope=[&](Vec y,double time){return f(y,word(time),tail(time),dw,ds,drive,rst);};
                auto k=slope(x,t),l=slope(add(x,k,h/2),t+h/2),m=slope(add(x,l,h/2),t+h/2),
                     j=slope(add(x,m,h),t+h);
                for(int i=0;i<n;i++){
                    x[i]+=h*(k[i]+2*l[i]+2*m[i]+j[i])/6;
                    if(!(abs(x[i])<1.5))throw runtime_error("trajectory");
                }
                if(mode==0&&u+1>=(F+44)*div&&u+1<=(F+48)*div)
                    gap=min(gap,(bit[r]?1:-1)*(x[A]-x[B]));
                for(int i=0;i<rows;i++)if(i!=r||mode==0||mode==3)
                    dist=max(dist,max(x[2*i+bit[i]],1-x[2*i+1-bit[i]]));
                old=min(old,x[0]);
            }
            if(mode==1||mode==2)bit[r]=mode-1;
            for(int j=0;j<n;j++){
                double target=j<L&&j%2==bit[j/2]?0:v;
                restart=min(restart,(j<L?.09:j<A?.075:.085)-abs(x[j]-target));
            }
        }
        out[0]=gap;out[1]=.3-dist;out[2]=restart;out[3]=old;out[4]=x[0];out[5]=x[1];
        out[6]=cmd.size();
    }
};
}
extern "C" int challenge(const char*path,const int* d,int seed,int c,int f,int w,int div,double* out){
    try {
        Physical test(path,d,seed);
        test.sequence(c,f,w,div,out);
        return 1;
    }catch(...){return 0;}
}
