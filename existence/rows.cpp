// Recompute dominance without the reference evaluator, its gradients,
// automatic differentiation or its interval arithmetic. Only the model
// header is common. Drop positive semidefinite two-pin overlap Laplacians
// and positive junction diagonals for the loss test. Restore explicit
// upper bounds on those terms for the diagonal test.
#include "outward.hpp"
#include <input.hpp>
#include <cstdio>
using namespace independent;
using Box=std::array<I,4>;
struct Jet {
    I v,a,b; // value and partials in the two free dynamic coordinates
    Jet(I x,I y=0,I z=0):v(x),a(y),b(z){}
    Jet(double x):v(x){}
    friend Jet operator-(Jet x){return {-x.v,-x.a,-x.b};}
    friend Jet operator+(Jet x,Jet y){return {x.v+y.v,x.a+y.a,x.b+y.b};}
    friend Jet operator-(Jet x,Jet y){return {x.v-y.v,x.a-y.a,x.b-y.b};}
    friend Jet operator*(Jet x,Jet y){
        return {x.v*y.v,x.a*y.v+y.a*x.v,x.b*y.v+y.b*x.v};
    }
    friend Jet operator/(Jet x,Jet y){
        I u=x.v/y.v;
        return {u,(x.a-u*y.a)/y.v,(x.b-u*y.b)/y.v};
    }
};
Jet lift(Jet x,I v,I slope){return {v,x.a*slope,x.b*slope};}
Jet sqrtJ(Jet x){I y=root(x.v);return lift(x,y,.5/y);}
Jet expJ(Jet x){I y=exponential(x.v);return lift(x,y,y);}
Jet lpJ(Jet x){return lift(x,logPlus(x.v),1/(1+x.v));}
Jet powJ(Jet x,I a){I y=power(x.v,a);return lift(x,y,a*y/x.v);}
Jet square(Jet x){return lift(x,sq(x.v),2*x.v);}
// Smoothed positive part (x+sqrt(x*x+c))/2. For x<0, both
// the value and the partial in x are evaluated without cancellation.
I smoothValue(I x,I c){
    I r=root(sq(x)+c);
    return x.h<0?c/(2*(r-x)):(x+r)/2;
}
Jet smooth(Jet x,I c){
    test(c.l>0);
    I v(smoothValue(x.v.l,c.l).l,smoothValue(x.v.h,c.h).h);
    return lift(x,v,unit(v/root(sq(x.v)+c)));
}
Jet soft(Jet s,Jet ov){
    auto f=[](I s,I u){return s*logPlus(exponential(u/(2*s)));};
    test(s.v.l>0);
    I w(f(s.v.l,ov.v.l).l,f(s.v.h,ov.v.h).h);
    I u=.5/(1+exponential(-ov.v/(2*s.v)));
    I e(0,.75); // entropy <= ln(2)
    return {w,u*ov.a+e*s.a,u*ov.b+e*s.b};
}
Jet inversion(Jet a,Jet u){
    I c=dec(.004)*u.v;
    I v(smoothValue(a.v.l,c.l).l,smoothValue(a.v.h,c.h).h);
    I r=root(sq(a.v)+c), f=unit(v/r),g=dec(.001)/r;
    return {v,f*a.a+g*u.a,f*a.b+g*u.b};
}
Jet partition(Jet V,Jet vs){
    // V=vs*t+j*t/(1-t). Differentiate this implicit equation.
    I j=dec(.02);
    auto ratio=[&](I d,I a){
        I r=root(sq(d-a+j)+4*j*a);
        return 2*d/(d+a+j+r);
    };
    I t=unit({ratio(V.v.l,vs.v.h).l,ratio(V.v.h,vs.v.l).h});
    I y=unit(1-t), w=sq(y)/(j+vs.v*sq(y));
    return {y,w*(t*vs.a-V.a),w*(t*vs.b-V.b)};
}
Jet portion(Jet y,bool src){
    // Polynomial division of the two numerators by (1+y)^2.
    I u=y.v, r=1+u;
    auto f=[&](I z){
        return src?(4*z+(8*z+6)/sq(1+z))/15:(6*z+(2*z+4)/sq(1+z))/15;
    };
    I dp=src?u*(4+12*u+4*sq(u)):u*(16+18*u+6*sq(u));
    return lift(y,I(f(u.l).l,f(u.h).h),dp/(15*sq(r)*r));
}
struct Result{I loss0,loss1,diag0,diag1;};
Result evaluate(int role,bool rev,const Box &b){
    const auto &p=model[role==1];
    const bool access=role==2;
    Jet D(b[0],1,0), G(b[1],0,access?0:1), S(b[2],0,access?1:0);
    Jet low=rev?D:S, V=rev?S-D:D-S;
    V.v=nonneg(V.v);
    I eps=dec(1.03594e-10), q=dec(1.60219e-19), kb=dec(8.617087e-5);
    I ref=dec(300.15), v0=kb*ref, dt=b[3]-27, v=kb*(b[3]+dec(273.15));
    I W=dec(5e-7)-I(2)*p.wint,L=dec(45e-9)+p.xl-I(2)*p.lint;
    I ox=dec(8.85418e-12)*p.epsrox, C=ox/p.toxe,Cp=ox/p.toxp;
    I gap=dec(1.16)-dec(.000702)*sq(ref)/(ref+1108);
    I ni=dec(1.45e10)*exponential(dec(21.5565981)-gap/(2*v0));
    I phi=v0*logarithm(p.ndep/ni)+dec(.4), ph=root(phi);
    I built=v0*logarithm(I(p.nsd)*p.ndep/sq(ni));
    I l0=root(2*eps*phi/(q*p.ndep*1000000)), sc=L/root(eps*l0/C);
    I small=dec(1.713908431e-15);
    auto sh=[&](Jet x){
        test(x.v.h<34);
        Jet h=expJ(-x);
        return h/(square(1-h)+2*small*h);
    };
    I eta=p.eta0*sh(p.dsub*sc).v;
    I vth=role==1?-p.vth0:p.vth0,K=p.k1;
    I fermi=phi+p.vfb, poly=q*p.ngate*1000000*eps/sq(C);
    I adj=(p.kt1+p.kt1l/L)*dt/ref;
    I fb=vth-phi-K*ph+adj-(built-phi)*sh(sc*p.dvt1).v;
    test(fb.h<0 && W.l>0 && L.l>0 && poly.l>0 && v.l>0 && K.l>0);
    Jet raw=G-low;
    I x=positive(raw.v-fermi),r=root(1+2*x/poly);
    I polyarg=dec(1.07)-sq(2*x/(1+r))/(2*poly);
    Jet s=smooth(Jet(polyarg,1,0),dec(.224));
    Jet gate=lift(raw,raw.v-dec(1.12)+s.v,unit(1-s.a*unit(1-1/r)));
    I k=dec(.95)*phi;
    Jet b0=smooth(30-low-dec(.001),dec(.12))-30;
    Jet body=k-smooth(k-b0-dec(.001),dec(.004)*k);
    Jet psi=sqrtJ(phi-body),xd=(l0/ph)*psi, n=1+(p.nfactor*eps/C)/xd;
    Jet scale=v*n;
    Jet shift=sh(p.dvt1*L/(sqrtJ((eps/C)*xd)*(1+p.dvt2*body)));
    Jet th=vth+K*(psi-ph)+(p.kt2*(dt/ref)-p.k2)*body-(built-phi)*shift-eta*V+adj
          +scale*lpJ((I(p.dvtp0)/L)*(1+expJ(-p.dvtp1*V)));
    Jet ov=gate-th;
    Jet z=(C*l0/eps)*n*expJ((p.voffcv-.5*ov)/scale);
    Jet u=soft(scale,ov)/(.5+z);
    Jet norm=gate-body-fb;
    Jet acc=smooth(-norm-dec(.02),-dec(.08)*fb);
    Jet surface=smooth(norm+dec(.02),-dec(.08)*fb)-dec(.02);
    test(u.v.l>0 && (surface.v-u.v).l>0);
    Jet a=u-v*lpJ(u*(2*K*ph+u)/(p.moin*v*sq(K)))-dec(.001);
    Jet inv=inversion(a,u);
    Jet A=(1+(K/(2*psi)+p.k2)*L/(L+2*sqrtJ(p.xj*xd)))*
          (1+power(dec(1e-7)/L,dec(.6)))/(1+p.keta*body);
    test(A.v.l>1 && inv.v.l>0);
    Jet y=partition(V,inv/A);
    I dw=positive(4*(vth-fermi));
    Jet factor=powJ((u+dw)/(I(200000000)*p.toxp),dec(.7));
    Jet area=(1e15*W*L*Cp)*inv/(1+(Cp*dec(1.9e-9)/eps)/(1+factor));
    Jet qd=-area*portion(y,rev), other=-area*portion(y,!rev);
    I fringe=2*ox*logPlus(dec(.4e-6)/p.toxe)/dec(3.14159265358979323846);
    I overlap=1e15*W*(p.cgdo+fringe+p.cgdl);
    auto junction=[&](I bias,bool src){
        I pot=1-p.tpb*dt,pots=1-p.tpbsw*dt;
        I cb=(src?dec(5.5e-14)*p.cjs:dec(5e-14)*p.cjd)*(1+p.tcj*dt);
        I cs=(src?dec(.2e-6)*p.cjsws+dec(5e-7)*p.cjswgs:
                   dec(.3e-6)*p.cjswd+dec(5e-7)*p.cjswgd)*(1+p.tcjsw*dt);
        test(pot.l>0 && pots.l>0 && cb.l>=0 && cs.l>=0);
        I neg=min(0.,bias.l);
        return 1e15*(cb*(1-.5*neg/pot)+cs*(1-p.mjswd*neg/pots));
    };
    I extra=overlap+junction(S.v,true);
    if(!access){
        I link=dec(.001)*p.toxp,lD=root(eps*v0/(q*p.ndep*1000000))/3;
        I ac=p.acde*power(p.ndep/dec(2e16),-.25)/(I(100000000)*p.toxp);
        Jet width=lD-smooth(lD*(1-expJ(ac*norm))-link,4*link*lD);
        Jet sub=K*(sqrtJ(sq(K)/4+surface-u)-K/2);
        Jet frac=(2*(1+y+square(y)))/(3*(1+y));
        other=1e15*W*L*Cp*(sub-acc)/(1+(Cp/eps)*width)+area*(1+(frac-1)/A);
        extra=2*overlap+1e15*L*p.cgbo;
    }
    return {I(mag(qd.b))-qd.a,I(mag(other.a))-other.b,
            qd.a+overlap+junction(D.v,false),other.b+extra};
}
void signs(){
    for(auto p:model){
        test(p.toxp>0 && p.toxe>0 && p.epsrox>0 && p.acde>=0 && p.ndep>0 &&
            p.ngate>0 && p.nsd>0 && p.xj>0 && p.nfactor>=0 && p.k1>0 && p.moin>0 &&
            p.u0>0 && std::abs(p.minv)<.06 && p.cgdo>=0 && p.cgdl>=0 && p.cgbo>=0 &&
            p.ckappad>0 && p.delta>0 && p.mjswd>0 && p.mjswd<1 && p.pclm>0 &&
            p.nigbacc>0 && p.nigbinv>0 && p.beta0>0 && p.pscbe1>0 && p.bgidl>0 && p.pdits>0);
    }
}
struct Partition {
    int role;
    bool rev;
    long visits=0,leaves=0;
    double d=-1e10,g=-1e10,m=-1e10;
    void run(Box b,int depth=0){
        if(++visits>5000000||depth>75)throw std::runtime_error("row budget");
        // Restrict to a closed half of the D,S square.
        I &low=b[rev?0:2],&high=b[rev?2:0];
        if(low.l>high.h)return;
        low.h=min(low.h,high.h);
        high.l=max(high.l,low.l);
        try{
            auto u=evaluate(role,rev,b);
            double top=max(u.diag0.h,u.diag1.h);
            if(u.loss0.h<=(role==2?(I(72)/100).l:role==3?2:1.25)
               && u.loss1.h<=(role==2?1.5:role==3?2:.75) && top<=8){
                ++leaves;
                d=max(d,u.loss0.h);g=max(g,u.loss1.h);m=max(m,top);
                return;
            }
        }catch(Refine const&){}
        int axis=-1;
        double w=0;
        for(int j:{1,0,2,3}){
            double width=(b[j].h-b[j].l)*(j==3?.0025:j==1?1:j==(rev?0:2)?1.2:.45);
            if(width>w)axis=j,w=width;
        }
        if(axis<0)throw std::runtime_error("no split");
        I &x=b[axis];
        double mid=x.l+(x.h-x.l)*.5;
        if(!(x.l<mid&&mid<x.h))throw std::runtime_error("point failure");
        Box right=b;
        x.h=right[axis].l=mid;
        run(right,depth+1);run(b,depth+1);
    }
};
int main(){
    environment();
    signs();
    for(int role:{0,1,2,3})for(bool rev:{false,true}){
        auto mv=[](int a,int b){return I(a,b)/1000;};
        I B=mv(-160,1180),T(0,85);
        Box x=role<2?Box{mv(-220,1200),mv(-250,1230),0,T}:
              role==2?Box{B,mv(-25,1055),B,T}:Box{B,mv(-185,1205),mv(0,1030),T};
        Partition p{role,rev};
        p.run(x);
        if(!p.leaves)return 1;
        std::printf("role=%d rev=%d leaves=%ld loss and self upper (approx) %.10g %.10g %.10g\n",
                     role,int(rev),p.leaves,p.d,p.g,p.m);
        std::fflush(stdout);
    }
}
