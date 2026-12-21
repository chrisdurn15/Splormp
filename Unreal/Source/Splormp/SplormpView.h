#pragma once
#include "SplormpOrbit.h"
#include <array>
#include <vector>
#include <cstdint>

namespace Flight {
struct Cell { int fore, side, type; };
constexpr Cell Hull[]={{1,-3,0},{1,-1,1},{1,1,2},{1,3,3},{-1,-1,4},{-1,1,4}};
struct Point { double x,y; };
struct Face { Point q[4]; double depth; unsigned color; };

// A lightweight, engine-independent camera study. Output is BGRA8.
struct View {
    int w=0,h=0;
    std::vector<uint32_t> pixels;
    std::vector<Face> faces;
    std::vector<uint32_t> sky;
    double lastTime=-1;
    static unsigned mix(unsigned a,unsigned b,double t) {
        t=std::clamp(t,0.,1.);
        unsigned c=0;
        for(int i=0;i<=16;i+=8)
            c|=unsigned(((a>>i)&255)*(1-t)+((b>>i)&255)*t)<<i;
        return c;
    }
    void dot(int x,int y,unsigned c) {
        if(x>=0 && y>=0 && x<w && y<h) pixels[y*w+x]=0xff000000|c;
    }
    void line(Point a,Point b,unsigned c) {
        int n=int(std::max(std::abs(a.x-b.x),std::abs(a.y-b.y)))+1;
        for(int i=0;i<=n;++i) dot(int(a.x+(b.x-a.x)*i/n),int(a.y+(b.y-a.y)*i/n),c);
    }
    void fill(const Face& f) {
        double lo=h,hi=0;
        for(auto p:f.q){lo=std::min(lo,p.y);hi=std::max(hi,p.y);}
        for(int y=int(lo);y<=int(hi);++y) {
            double left=w,right=0;
            for(int i=0;i<4;++i) {
                auto a=f.q[i],b=f.q[(i+1)%4];
                if((a.y>y)==(b.y>y)) continue;
                double x=a.x+(b.x-a.x)*(y-a.y)/(b.y-a.y);
                left=std::min(left,x); right=std::max(right,x);
            }
            for(int x=int(left);x<=right;++x) dot(x,y,f.color);
        }
    }
    void ship(double yaw,int turn,bool extra) {
        const double scale=w*.026, c=std::cos(yaw),s=std::sin(yaw);
        auto project=[&](double x,double y,double z) -> Point {
            return {w*.5+scale*(x*s+y*c),h*.62-scale*(.48*(x*c-y*s)+.877*z)};
        };
        faces.clear();
        auto module=[&](Cell cell) {
            const double x=cell.fore,y=cell.side;
            for(int side=0;side<3;++side) {
                // Paint each face within the same two-metre cell bounds.
                double sign=side==0?(c>0?-1:1):(s>0?1:-1);
                double depth=.877*(x*c-y*s)+(side==2?-.48:-.877*std::abs(side==0?c:s));
                auto panel=[&](double u,double v,double a,double b,unsigned color,double layer) {
                    auto corner=[&](double i,double j){
                        if(side==0) return project(x+sign,y+i,j);
                        if(side==1) return project(x+i,y+sign,j);
                        return project(x+j,y+i,1);
                    };
                    faces.push_back({{corner(u-a,v-b),corner(u+a,v-b),corner(u+a,v+b),corner(u-a,v+b)},depth-layer*.001,color});
                };
                panel(0,0,1,1,0x101a31,0);
                panel(0,0,.977,.977,side==2?0x6888ac:side==1?0x233254:0x334d75,1);
                panel(0,.89,.86,.025,0xffb868,2);
                panel(0,0,.62,.60,0x16223b,2);
                switch(cell.type) {
                    case 0: for(int i=-2;i<=2;++i) panel(0,i*.19,.5,.05,0xc67349,3); break;
                    case 1: panel(0,0,.55,.5,0x328298,3); panel(0,.3,.53,.06,0x90ebef,4); break;
                    case 2: panel(0,0,.56,.54,0xacb9bf,3); panel(0,0,.15,.54,0xf6a844,4); break;
                    case 3: panel(0,0,.4,.4,0x1cb3cd,3); panel(0,0,.24,.24,0xbcffff,4); break;
                    default:
                        if(side==0 && sign<0) {
                            panel(0,0,.43,.43,0xd5532c,3); panel(0,0,.29,.29,0xffc569,4);
                        } else panel(0,0,.5,.5,0x405779,3);
                }
                for(int i:{-1,1}) for(int j:{-1,1}) panel(i*.78,j*.75,.065,.065,0x10192a,5);
            }
        };
        for(auto cell:Hull) module(cell);
        if(extra) module({1,5,2});
        std::stable_sort(faces.begin(),faces.end(),[](auto& a,auto& b){return a.depth>b.depth;});
        for(auto& face:faces) fill(face);
        if(turn) for(int i:{-1,1}) {
            double y=i==1?(extra && turn<0?6:4):2;
            for(int j=-2;j<=2;++j)
                line(project(i,-turn*i*y,j*.06),project(i,-turn*i*(y+1.4),0),0xcaffff);
        }
    }
    void render(const State& state,double yaw,int turn,bool extra,int width,int height) {
        if (width==w && height==h && std::abs(state.elapsed-lastTime)<.25) {
            pixels=sky;
            ship(yaw,turn,extra);
            return;
        }
        lastTime=state.elapsed;
        w=width; h=height; pixels.resize(w*h);
        // Perspective rays, vertical field of view 60 degrees. Track the
        // horizon at low altitude, then gently centre the shrinking disc.
        double half=state.diameter()/2;
        double pitch=half+.09-.63*std::exp(-half*2.1);
        double cs=std::cos(pitch),sn=std::sin(pitch),r=Radius/state.p.length();
        double drift=state.angle()-state.elapsed*Tau/86400;
        double ca=std::cos(drift),sa=std::sin(drift);
        for(int j=0;j<h;++j) for(int i=0;i<w;++i) {
            double x=(i-.5*w)*1.1547/h,y=(j-.44*h)*1.1547/h;
            double a=.94*x+.341174*y,b=.94*y-.341174*x;
            double d=1/std::sqrt(1+x*x+y*y);
            double along=(cs+sn*b)*d;
            double disc=along*along+r*r-1;
            unsigned col=mix(0x050817,0x192843,double(j)/h);
            if(along>0 && disc>=0) {
                double z=std::sqrt(disc)/r,t=(along-std::sqrt(disc))/r;
                double u=a*d*t,v=(cs*b-sn)*d*t;
                double q=v*ca+z*sa;
                q+=.005*std::sin(680*u+120*q+3*std::sin(401*q))+.002*std::sin(1750*u-1020*q);
                q+=.026*std::sin(38*u+17*q)+.012*std::sin(129*u+62*q)+.003*std::sin(420*u+380*q);
                double cloud=std::sin(q*41+4*std::sin(8*u+q*9)+std::sin(q*81+u*27))
                    +.48*std::sin(u*60+q*113+4*std::sin(20*u+q*30));
                col=mix(0x194776,0x47aeb4,.5+.45*std::sin(q*13+u*8));
                col=mix(col,0xfce1c9,(cloud-.3)*1.3);
                col=mix(0x0a112b,col,.4-.73*u-.5*v+.22*z);
                col=mix(col,0xf9b8a3,1-z*4);
            } else {
                unsigned seed=unsigned(i)*1327217885u+unsigned(j)*2654435761u;
                seed=(seed^(seed>>16))*2246822519u;
                if((seed>>21)==0) col=0x9eb1c5;
                double l=(x+.58)*(x+.58)+(y+.3)*(y+.3);
                col=mix(col,0xffaf69,.003/(.003+l));
                if(l<.00038) col=0xfff2d3;
                if(along>0 && disc>-.006*r) col=mix(col,0x91dfff,1+disc/(.006*r));
            }
            dot(i,j,col);
        }
        sky=pixels;
        ship(yaw,turn,extra);
    }
};
}
