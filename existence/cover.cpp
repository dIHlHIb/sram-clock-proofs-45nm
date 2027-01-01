// Interval gradients, both exchange halves. Reuses the pinned parameter
// reader, constructor, primitive ranges and full pin evaluation.
#include "finger.hpp"
#include <cstdio>
#include <cstdlib>
#include <stdexcept>
using Box=std::array<R,4>; // D G S temp
struct Grad { R d,g,s; };
Grad operator+(Grad a,Grad b){return {a.d+b.d,a.g+b.g,a.s+b.s};}
Grad operator-(Grad a,Grad b){return {a.d-b.d,a.g-b.g,a.s-b.s};}
Grad operator*(R x,Grad a){return {x*a.d,x*a.g,x*a.s};}
R c(double x){return deci<R>(x);}
R unit(R x){return cut(x,0,1);}
double mag(R x){return max(-lo(x),hi(x));}
struct Law: Finger<R> {
    using Finger<R>::Finger;
    // Returns the two-variable restrictions of the physical Jacobian
    // (all three columns computed, non-dynamic columns ignored later).
    R jprime(R u,bool src)const{
        R cb=(src?c(5.5e-14)*p.cjs:c(5e-14)*p.cjd)*bot;
        R cs=(src?c(.2e-6)*p.cjsws+c(5e-7)*p.cjswgs:c(.3e-6)*p.cjswd+c(5e-7)*p.cjswgd)*side;
        auto term=[&](R pot,R grade){
            return 1-grade*(R(min(0.,lo(u)),min(0.,hi(u))))/pot
                +powr(1+pos(u)/pot,-grade)-1;
        };
        return cb*term(pb,.5)+cs*term(psw,p.mjswd);
    }
    R oprime(R u)const{
        R a=u+c(.02),r=rt(sqr(a)+c(.08)),b=(a-r)/2;
        R db=unit((1-a/r)/2);
        return W*(p.cgdo+fringe+p.cgdl*(1+db*(1/rt(1-4*cut(b,-1e12,0)/p.ckappad)-1)));
    }
    std::array<Grad,3> grad(R D,R G,R S,bool rev)const{
        Grad dD{1,0,0},dG{0,1,0},dS{0,0,1};
        R low=rev?D:S,V=pos(rev?S-D:D-S),raw=G-low,g=polyGate(raw);
        Grad dl=rev?dD:dS,dVds=rev?dS-dD:dD-dS;
        R over=pos(raw-fermi),root=rt(1+2*over/poly);
        R b=c(1.07)-sqr(2*over/(1+root))/(2*poly);
        Grad dg=unit(1-unit((1+b/rt(sqr(b)+c(.224)))/2)*unit(1-1/root))*(dG-dl);
        R a1=-low+30-c(.001),b1=(a1+rt(sqr(a1)+c(.12)))/2-30;
        R k=c(.95)*phi,t1=k-b1-c(.001),r1=rt(sqr(t1)+c(.004)*k);
        R body=inc([&](R x){
            R a=x+30-c(.001),j=(a+rt(sqr(a)+c(.12)))/2-30,t=k-j-c(.001);
            return k-(t+rt(sqr(t)+c(.004)*k))/2;
        },-low);
        Grad db=(-unit((1+t1/r1)/2)*unit((1+a1/rt(sqr(a1)+c(.12)))/2))*dl;
        R psi=rt(phi-body),xd=l0*psi/ph,n=1+p.nfactor*eps/(Cox*xd),s=n*v;
        Grad dpsi=(-1/(2*psi))*db,dxd=(l0/ph)*dpsi,dn=((1-n)/xd)*dxd,ds=v*dn;
        R arg=p.dvt1*L/(rt(eps*xd/Cox)*(1+p.dvt2*body));
        R shift=shortTerm(arg),ex=Ex(arg);
        Grad darg=(-arg)*((.5/xd)*dxd+(p.dvt2/(1+p.dvt2*body))*db);
        Grad dshift=(shift*(1-sqr(ex))/(sqr(ex-1)+2*small*ex))*darg;
        R e=Ex(-p.dvtp1*V),q=p.dvtp0/L*(1+e);
        R th=vth+K*(psi-ph)-K2*body-(built-phi)*shift-eta*V+dV+p.kt2*h*body+s*L1(q);
        Grad dth=K*dpsi+(p.kt2*h-K2)*db-(built-phi)*dshift
                 -(eta+s*p.dvtp0/L*p.dvtp1*e/(1+q))*dVds+L1(q)*ds;
        R ov=g-th,ss=inc([](R t,R x){return t*L1(Ex(.5*x/t));},s,ov);
        R ep=(p.voffcv-.5*ov)/s,z=n*Cox*l0/eps*Ex(ep),u=ss/(.5+z);
        R sig=unit(1/(1+Ex(-.5*ov/s)));
        Grad dov=dg-dth,dss=(.5*sig)*dov+R(0,.7)*ds;
        Grad du=(1/(.5+z))*dss-(u*unit(z/(.5+z)))*((1/n)*dn-(.5/s)*dov-(ep/s)*ds);
        R rl=L/(L+2*rt(p.xj*xd)),bc=K/(2*psi)+K2;
        R den=1+p.keta*body,A0=1+bc*rl,A=A0*Cfac/den;
        Grad drl=(-rl*(1-rl)/(2*xd))*dxd,dbc=(-K/(2*sqr(psi)))*dpsi;
        Grad dA=(Cfac/den)*(bc*drl+rl*dbc)-(A*p.keta/den)*db;
        R a=u-v*L1(u*(2*K*ph+u)/(p.moin*v*sqr(K)))-c(.001);
        R rod=rt(sqr(a)+c(.004)*u);
        R inv=hi(a)<0?c(.002)*u/(rod-a):pos((a+rod)/2),vs=inv/A;
        R da=1-v*(2*K*ph+2*u)/(p.moin*v*sqr(K)+u*(2*K*ph+u));
        Grad di=(unit(inv/rod)*da+c(.001)/rod)*du;
        Grad dvs=(1/A)*(di-vs*dA);
        R j=c(.02),rad=rt(sqr(V-vs+j)+4*j*vs);
        R t=unit(inc([&](R d,R neg){
            return 2*d/(d-neg+j+rt(sqr(d+neg+j)-4*j*neg));},V,-vs));
        R y=unit(1-t);
        Grad dy=(-y/rad)*(dVds-t*dvs);
        R thick=c(1.9e-9)/(1+powr((u+dw)/(R(200000000)*p.toxp),c(.7)));
        R cen=centro(u),area=W*L*cen*inv;
        R dcen=cen*cen/eps*thick*c(.7)*unit(1-thick/c(1.9e-9))/(u+dw);
        Grad darea=(W*L)*(cen*di+(inv*dcen)*du);
        auto channel=[&](bool src){
            R val=inc([&](R w){
                R top=src?6+w*(12+w*(8+w*4)):4+w*(8+w*(12+w*6));
                return top/(15*sqr(w+1));
            },y);
            R prime=(src?y*(4+y*(12+4*y)):y*(16+y*(18+6*y)))/(15*sqr(y+1)*(1+y));
            return val*darea+(area*prime)*dy;
        };
        Grad od=oprime(G-D)*(dG-dD),os=oprime(G-S)*(dG-dS);
        Grad qd=jprime(D,false)*dD-od-channel(rev);
        Grad qs=jprime(S,true)*dS-os-channel(!rev);
        R norm=g-body-fb;
        Grad dnorm=dg-db;
        R acc=inc([&](R x){R a=x-c(.02);return (a+rt(sqr(a)-c(.08)*fb))/2;},-norm);
        R surface=inc([&](R x){return (x-c(.02)+rt(sqr(x+c(.02))-c(.08)*fb))/2;},norm);
        if(!(lo(surface-u)>0 && lo(u)>0 && lo(A)>1))throw Split{};
        R dsurf=unit((1+(norm+c(.02))/rt(sqr(norm+c(.02))-c(.08)*fb))/2);
        R link=c(.001)*p.toxp;
        R width=inc([&](R x){
            R J=lD*(1-Ex(ac*x))-link;
            return lD-(J+rt(sqr(J)+4*link*lD))/2;
        },norm);
        R J=lD*(1-Ex(ac*norm))-link,r=rt(sqr(J)+4*link*lD);
        R dwid=(hi(J)<0?(2*link*lD/(r*(r-J))):unit((1+J/r)/2))*lD*ac*Ex(ac*norm);
        R C=W*L*Cp/(1+Cp*width/eps);
        Grad dC=(-C*Cp*dwid/(eps+Cp*width))*dnorm;
        R sr=rt(sqr(K)/4+surface-u),sub=K*(sr-K/2);
        Grad dsub=(K/(2*sr))*(dsurf*dnorm-du);
        R frac=inc([](R x){return 2*(1+x+x*x)/(3*(1+x));},y);
        R dfrac=2*y*(2+y)/(3*sqr(1+y));
        Grad qg=(sub-acc)*dC+C*(dsub+(1-dsurf)*dnorm)
               +(1-(1-frac)/A)*darea+(area/A)*(dfrac*dy+((1-frac)/A)*dA)
               +od+os+(p.cgbo*L)*dG;
        return {1e15*qd,1e15*qg,1e15*qs};
    }
};
struct Test {
    int role; // 0 fixed N, 1 fixed P, 2 access, 3 sense N
    bool rev;
    int visits=0,leaves=0,depth=0,empty=0;
    double maxI=0,maxQ=0,worst[2]={-1e6,-1e6},diag=-1e6;
    void cover(Box b,int level=0){
        if(++visits>8000000)throw std::runtime_error("subdivision budget");
        R &a=b[rev?0:2],&h=b[rev?2:0];
        if(a.a>h.b){empty++;return;}
        a.b=min(a.b,h.b);h.a=max(h.a,a.a);
        int why=0;
        double l0=0,l1=0;
        try {
            Law f(role==1,b[3]);
            why=1;
            auto pin=f.eval(b[0],b[1],b[2],rev);
            why=2;
            auto d=f.grad(b[0],b[1],b[2],rev);
            R self0=d[0].d,cross0=role==2?d[0].s:d[0].g;
            R self1=role==2?d[2].s:d[1].g,cross1=role==2?d[2].d:d[1].d;
            l0=hi(R(mag(cross0))-self0);
            l1=hi(R(mag(cross1))-self1);
            double m=max(hi(self0),hi(self1));
            why=3;
            if(l0<=(role==2?lo(c(.72)):role==3?2:1.25) &&
               l1<=(role==2?1.5:role==3?2:.75) && m<=8){
                for(auto x:pin.i)maxI=max(maxI,mag(x));
                for(auto x:pin.q)maxQ=max(maxQ,mag(x));
                worst[0]=max(worst[0],l0);worst[1]=max(worst[1],l1);
                diag=max(diag,m);
                leaves++;depth=max(depth,level);return;
            }
        }catch(const Split&){}
        if(level>64){
            std::fprintf(stderr,"failed role %d rev %d reason %d loss %.10g %.10g\n",role,rev,why,l0,l1);
            for(R x:b)std::fprintf(stderr,"[%.14g,%.14g]\n",x.a,x.b);
            throw std::runtime_error("inconclusive");
        }
        int dim=-1;double w=0;
        for(int i=0;i<4;i++){
            double weight=i==3?.002:i==1?1.:i==(rev?0:2)?1.35:.5;
            double e=(b[i].b-b[i].a)*weight;
            if(e>w){dim=i;w=e;}
        }
        if(dim<0)throw std::runtime_error("empty split");
        double mid=(b[dim].a+b[dim].b)/2;
        if(!(b[dim].a<mid && mid<b[dim].b))throw std::runtime_error("stalled");
        Box right=b;
        b[dim].b=right[dim].a=mid;
        cover(b,level+1);cover(right,level+1);
    }
};
R mv(int a,int b){return R(a,b)/1000;}
int main(int argc,char **argv){
    try{
        environment();
        for(int role=0;role<4;role++)for(int rev=0;rev<=1;rev++){
            if(argc>1 && role!=std::atoi(argv[1]))continue;
            if(argc>2 && rev!=std::atoi(argv[2]))continue;
            R node=mv(-160,1180),temp(0,85);
            Box b=role==2?Box{node,mv(-25,1055),node,temp}:
                  role==3?Box{node,mv(-185,1205),mv(0,1030),temp}:
                          Box{mv(-220,1200),mv(-250,1230),0,temp};
            Test test{role,bool(rev)};
            test.cover(b);
            if(test.leaves<=0 || test.visits!=2*(test.leaves+test.empty)-1 ||
               !(test.maxI<1e12 && test.maxQ<1e12))throw std::runtime_error("coverage");
            std::printf("role=%d rev=%d leaves=%d empty=%d depth=%d loss=%.17g,%.17g self=%.17g |I|=%.17g |Q|=%.17g\n",
                role,rev,test.leaves,test.empty,test.depth,test.worst[0],test.worst[1],
                test.diag,test.maxI,test.maxQ);
            std::fflush(stdout);
        }
    }catch(...){return 1;}
}
