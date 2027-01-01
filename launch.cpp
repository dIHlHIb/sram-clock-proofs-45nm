// Use the original score solver at a different legal flip launch.
// All off rows store 0. They share identical parameters and voltages here.
#include "sim.cpp"
extern "C" int edge(const int* d,int c,int p,int div,double* result){
    try {
        Run s(d,0);
        s.divide=div;
        X x=s.launch(Flip);
        x[0]=s.v+.09; x[1]=.09;
        x[6]=-.09; x[7]=s.v-.09;
        for(int j=0;j<c;j++)s.advance(x,Flip,p,j);
        result[0]=x[1];result[1]=x[1]-s.v+.09;
        return 1;
    }catch(...){return 0;}
}
