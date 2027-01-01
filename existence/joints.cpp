// Classify every scalar current comparison as absent (strict interval
// separation over the full domain), or possible (opposite strict signs at
// admissible biases of one role in deck F). No reachability inference.
#include "ranges.hpp"
#include <map>
#include <string>
#include <set>
#include <cstdio>
using Signs=std::map<std::string,int>;
static Signs at;
void watch(std::string name,R diff){
    at[name]=lo(diff)>0?1:hi(diff)<0?-1:0;
}
R level(std::string name,R x){
    watch(name+"-",x+34);
    watch(name+"+",x-34);
    return x;
}
#include <observe.hpp>
using Box=std::array<R,4>;
R mv(int a,int b){return R(a,b)/1000;}
R m(int a){return mv(a,a);}
void evaluate(int role,Box b,bool rev){
    at.clear();
    Finger<R> f(role==1,b[3]);
    f.eval(b[0],b[1],b[2],rev);
    if(at.size()!=25)throw std::runtime_error("missing comparison");
}
struct Search {
    int role;
    Signs direction;
    std::set<std::string> both;
    long visits=0;
    void points(){
        for(int v:{970,1030})for(int t:{0,85})for(int d:{-160,0,500,v,1180})
        for(int g:{-160,0,500,1180})for(int s:{-160,0,500,1180})for(int e:{-25,25}){
            if(role<2&&s!=0)continue;
            int gs=role==2?min(v,max(0,g)):g;
            int ss=role==3?min(v,max(0,s)):s;
            int ds=role==1?v-d:d;
            int gate=role==1?v-gs-e:gs+e;
            evaluate(role,{m(ds),m(gate),m(ss),R(t)},ds<ss);
            for(auto [k,a]:at)if(a){
                if(direction[k]==-a)both.insert(k);
                direction[k]=a;
            }
        }
        if(direction.size()!=25)throw std::runtime_error("missing control");
    }
    void cover(Box x,bool rev,int depth=0){
        if(++visits>500000)throw std::runtime_error("joint budget");
        R &l=x[rev?0:2],&h=x[rev?2:0];
        if(l.a>h.b)return;
        h.a=max(h.a,l.a);
        l.b=min(l.b,h.b);
        try{
            evaluate(role,x,rev);
            bool ok=true;
            for(auto [k,a]:at)if(!both.count(k)&&a!=direction.at(k)){
                ok=false;
                if(depth>45)std::fprintf(stderr,"unresolved %s role %d\n",k.c_str(),role);
            }
            if(ok)return;
        }catch(Split const&){}
        if(depth>45)throw std::runtime_error("inconclusive cutoff");
        double w=0;
        int axis=-1;
        for(int j=0;j<4;j++){
            double size=(hi(x[j])-lo(x[j]))*(j==3?.003:j==1?1:j==(rev?0:2)?1.25:.55);
            if(size>w)axis=j,w=size;
        }
        if(axis<0)throw std::runtime_error("empty");
        double mid=(lo(x[axis])+hi(x[axis]))*.5;
        if(!(lo(x[axis])<mid && mid<hi(x[axis])))throw std::runtime_error("precision");
        Box y=x;
        x[axis].b=y[axis].a=mid;
        cover(x,rev,depth+1);cover(y,rev,depth+1);
    }
    void run(){
        points();
        std::printf("role=%d possible on F bias box",role);
        for(auto k:both)std::printf(" %s",k.c_str());
        std::printf("\n");
        std::fflush(stdout);
        R B=mv(-160,1180),T(0,85);
        Box x=role<2?Box{mv(-220,1200),mv(-250,1230),0,T}:
              role==2?Box{B,mv(-25,1055),B,T}:Box{B,mv(-185,1205),mv(0,1030),T};
        cover(x,false);cover(x,true);
        std::printf("role=%d remaining %zu excluded over full box (%ld visits)\n",role,25-both.size(),visits);
    }
};
void launch(){
    // Deck F, idle. Every physical group contributing to the high node X.
    const R V=1,T=60,X=34*deci<R>(8.617087e-5)*(T+deci<R>(273.15));
    if(!(lo(X)>hi(V-m(90)) && hi(X)<lo(V)))throw std::runtime_error("launch");
    auto group=[&](int role,R d,R g,R s,std::string tie){
        evaluate(role,{d,g,s,T},hi(d)<lo(s));
        for(auto [name,a]:at){
            if((a==0)!=(name==tie))throw std::runtime_error("unexpected seam "+name);
        }
    };
    group(0,X,0,0,"diodeD-");
    group(1,V-X,V,0,"");
    group(0,0,X,0,"");
    group(1,V,V-X,0,"");
    group(2,V,0,X,"diodeS-");
    if(!(lo(Ex(R(-34)))>hi(deci<R>(1.713908431e-15))))throw std::runtime_error("exp seam");
    std::puts("F idle launch, high X: isolated diode jump on n drains and access sources");
}
int main(){
    environment();
    launch();
    for(int r=0;r<4;r++)Search{r}.run();
}
