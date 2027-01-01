// Binary64 intervals independent of ranges.hpp. Widen each elementary
// floating result by one representable number on either side.
#pragma once
#include <algorithm>
#include <array>
#include <cmath>
#include <limits>
#include <cfenv>
#include <stdexcept>
namespace independent {
struct Refine {};
inline void test(bool b){if(!b)throw Refine{};}
using std::min;
using std::max;
inline double down(double a){return std::nextafter(a,-INFINITY);}
inline double up(double a){return std::nextafter(a,INFINITY);}
struct I {
    double l,h;
    I(double a=0):l(a),h(a){test(std::isfinite(a));}
    I(double a,double b):l(a),h(b){test(std::isfinite(a)&&a<=b&&std::isfinite(b));}
    friend I operator-(I x){return {-x.h,-x.l};}
    friend I operator+(I a,I b){return {down(a.l+b.l),up(a.h+b.h)};}
    friend I operator-(I a,I b){return {down(a.l-b.h),up(a.h-b.l)};}
    friend I operator*(I a,I b){
        auto pairs={a.l*b.l,a.h*b.l,a.l*b.h,a.h*b.h};
        return {down(std::min(pairs)),up(std::max(pairs))};
    }
    friend I operator/(I a,I b){
        test(b.l>0||b.h<0);
        return a*I(down(1/b.h),up(1/b.l));
    }
};
inline I dec(double a){return {down(a),up(a)};}
inline I nonneg(I a){return {max(0.,a.l),a.h};}
inline I unit(I a){return {max(0.,a.l),min(1.,a.h)};}
inline I positive(I a){return {max(0.,a.l),max(0.,a.h)};}
inline double mag(I a){return max(-a.l,a.h);}
inline I sq(I a){
    double m=mag(a),n=max(0.,max(a.l,-a.h));
    return {max(0.,down(n*n)),up(m*m)};
}
inline I root(I a){
    test(a.l>=0);
    return {max(0.,down(std::sqrt(a.l))),up(std::sqrt(a.h))};
}
inline I expPoint(double x){
    // |z| <= 1/8. Taylor through degree 14, error <= 2*(1/8)^15/15! < 1e-22.
    test(std::abs(x)<=512);
    I z=I(x)/4096, y=1;
    for(int i=14;i>0;i--)y=1+z*(y/i);
    y=y+I(-1e-22,1e-22);
    for(int i=0;i<12;i++)y=sq(y);
    return y;
}
inline I exponential(I a){return {expPoint(a.l).l,expPoint(a.h).h};}
inline I series(I z){
    // log((1+z)/(1-z)), |z| <= .21. Remainder after factoring
    // 2z is in [0,.21^26/(27*(1-.21^2))] inside [0,1e-18].
    test(mag(z)<=.21);
    I z2=sq(z),s=I(1)/25;
    for(int k=23;k>0;k-=2)s=I(1)/k+z2*s;
    return 2*z*(s+I(0,1e-18));
}
inline I logPoint(double x){
    test(x>0);
    int e;
    double m=std::frexp(x,&e);
    if(m<.75){m*=2;--e;}
    // ln(2) = 2 ln(4/3) + ln(9/8)
    static const I log2=2*series(I(1)/7)+series(I(1)/17);
    return series((I(m)-1)/(I(m)+1))+e*log2;
}
inline I logarithm(I a){return {logPoint(a.l).l,logPoint(a.h).h};}
inline I logPlus(I a){
    if(mag(a)<=.25)return series(a/(2+a));
    if(a.l>=0&&a.l<.25)return {series(I(a.l)/(2+I(a.l))).l,logarithm(1+I(a.h)).h};
    return logarithm(1+a);
}
inline I power(I x,I a){return exponential(a*logarithm(x));}
inline void environment(){
    static_assert(std::numeric_limits<double>::is_iec559 && sizeof(double)==8);
    volatile double m=std::numeric_limits<double>::min();
    test(std::fegetround()==FE_TONEAREST && m*.5>0 && down(0)<0 && up(0)>0);
}
}
