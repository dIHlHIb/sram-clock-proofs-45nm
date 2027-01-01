// Independent face enumeration. The outward pin intervals here use the
// original primitive evaluator, but no oracle, corners or certificate data.
// Check all incidence types before adding pins. V and shifts are free
// even between pins, which only enlarges the range.
#include "finger.hpp"
#include <cstdio>
#include <stdexcept>
using Domain=std::array<R,4>;
R volts(int lo,int hi){return R(lo,hi)/1000;}
struct Face {
    int role, pin, side; // 0 for lower wall, 1 for upper
    long leaves=0, calls=0;
    double least=1e50;
    void bound(Domain x,bool reverse,int depth=0){
        if(++calls>2000000 || depth>65)throw std::runtime_error("inconclusive");
        R &l=x[reverse?0:2], &h=x[reverse?2:0];
        if(l.a>h.b)return;
        h.a=max(h.a,l.a);
        l.b=min(l.b,h.b);
        // Outward pin draw at a high face = inward node drift in charge.
        int sense=(side?1:-1)*(role==1?-1:1);
        try{
            Finger<R> dev(role==1,x[3]);
            R i=sense*dev.eval(x[0],x[1],x[2],reverse,pin,false).i[pin];
            // Pay for a possibly adverse sense gate from the access drains.
            double need=role==3 && pin==1 && side?hi(deci<R>(-1e-10)):
                        role==2 && pin==0 && side?hi(deci<R>(2e-10)):0;
            if(lo(i)>need){
                least=min(least,lo(i));
                ++leaves;
                return;
            }
        }catch(Split const&){}
        int pick=-1;
        double w=0;
        for(int j=0;j<4;j++){
            double m=(hi(x[j])-lo(x[j]))*(j==3?.003:j==1?1.25:j==(reverse?0:2)?1:.55);
            if(m>w){pick=j;w=m;}
        }
        if(pick<0)throw std::runtime_error("point failure");
        double mid=lo(x[pick])+(hi(x[pick])-lo(x[pick]))/2;
        if(!(lo(x[pick])<mid && mid<hi(x[pick])))throw std::runtime_error("precision");
        Domain y=x;
        x[pick].b=y[pick].a=mid;
        bound(x,reverse,depth+1);
        bound(y,reverse,depth+1);
    }
    void check(){
        R B=volts(-160,1180), supply=volts(970,1030), offset=volts(-25,25);
        Domain x={B,role==2?volts(0,1030):B,
                  role==2?B:role==3?volts(0,1030):R(0),R(0,85)};
        x[pin]=side?volts(1180,1180):volts(-160,-160);
        x[1]=x[1]+offset;
        if(role==1){x[0]=supply-x[0]; x[1]=supply-x[1];}
        bound(x,false);
        bound(x,true);
        if(!leaves)throw std::runtime_error("missing face");
        std::printf("role=%d pin=%d %s leaves=%ld signed mA (approx) %.10g\n",
                    role,pin,side?"upper":"lower",leaves,least);
        std::fflush(stdout);
    }
};
int main(){
    environment();
    // F, V=1, inactive sense, -25 mV shift on the input, 0 degrees.
    R gate=Finger<R>(0,0).eval(volts(1180,1180),volts(1155,1155),1,false,1,false).i[1];
    if(!(hi(gate)<0))return 1;
    std::puts("F high line: verified adverse sense gate example");
    for(int r:{0,1,2,3})for(int p:{0,r==2?2:1})for(int s:{0,1}){
        try{Face{r,p,s}.check();}
        catch(...){std::fprintf(stderr,"unproved role=%d pin=%d side=%d\n",r,p,s);return 1;}
    }
}
