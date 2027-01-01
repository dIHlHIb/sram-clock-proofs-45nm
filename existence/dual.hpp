// Independent interval gradient path. Differentiate the source expression
// using two forward variables. No hand-coded charge derivatives.
#pragma once
#include "ranges.hpp"
struct Jet {
    R u,x,y;
    Jet(double v=0):u(v){}
    Jet(R v,R a=0,R b=0):u(v),x(a),y(b){}
};
template<> inline Jet deci<Jet>(double x){return Jet(deci<R>(x));}
inline double lo(Jet z){return lo(z.u);}
inline double hi(Jet z){return hi(z.u);}
inline Jet operator-(Jet z){return {-z.u,-z.x,-z.y};}
inline Jet operator+(Jet a,Jet b){return {a.u+b.u,a.x+b.x,a.y+b.y};}
inline Jet operator-(Jet a,Jet b){return {a.u-b.u,a.x-b.x,a.y-b.y};}
inline Jet operator*(Jet a,Jet b){return {a.u*b.u,a.x*b.u+a.u*b.x,a.y*b.u+a.u*b.y};}
inline Jet operator/(Jet a,Jet b){
    R q=a.u/b.u;
    return {q,(a.x-q*b.x)/b.u,(a.y-q*b.y)/b.u};
}
inline Jet times(Jet a,R v,R d){return {v,d*a.x,d*a.y};}
inline Jet sqr(Jet a){return times(a,sqr(a.u),2*a.u);}
inline Jet rt(Jet a){R t=rt(a.u);return times(a,t,.5/t);}
inline Jet pos(Jet a){
    if(lo(a)>=0)return a;
    if(hi(a)<0)return Jet(0);
    return {pos(a.u),join(0,a.x),join(0,a.y)};
}
inline Jet Ex(Jet a){R t=Ex(a.u);return times(a,t,t);}
inline Jet L1(Jet a){return times(a,L1(a.u),1/(1+a.u));}
inline Jet Ln(Jet a){return times(a,Ln(a.u),1/a.u);}
inline Jet arc(Jet a){return times(a,arc(a.u),1/(1+sqr(a.u)));}
inline Jet cut(Jet a,double l,double h){return {cut(a.u,l,h),a.x,a.y};}
template<class F,class... A> Jet inc(F f,Jet x,A... xs){
    // Only the values use the monotonicity reductions of the original evaluator.
    // The derivatives go through the whole interval expression.
    Jet z=f(x,xs...);
    z.u=cut(z.u,lo(f(Jet(lo(x)),Jet(lo(xs))...)),hi(f(Jet(hi(x)),Jet(hi(xs))...)));
    return z;
}
