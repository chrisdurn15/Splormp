#pragma once
#include <cmath>
#include <algorithm>

namespace Flight {
// km, seconds, tonnes. Rime is Earth sized. The camera and steering use
// the local tangent as zero. A committed impulse is inertial.
constexpr double Radius = 6371., Mu = 398600.44, Tau = 6.283185307179586;
struct Vec {
    double x, y;
    Vec operator+(Vec b) const { return {x+b.x,y+b.y}; }
    Vec operator*(double k) const { return {x*k,y*k}; }
    double length() const { return std::hypot(x,y); }
};
struct State {
    Vec p{Radius+350,0}, v{0,std::sqrt(Mu/(Radius+350))};
    double elapsed=0;
    bool impact=false;
    double angle() const { return std::atan2(p.y,p.x); }
    double altitude() const { return p.length()-Radius; }
    double diameter() const { return 2*std::asin(Radius/p.length()); }
};
struct TwoBody {
    static Vec gravity(Vec p) {
        const double r=p.length();
        return p*(-Mu/(r*r*r));
    }
    static void advance(State& s,double seconds) {
        while(seconds>0 && !s.impact) {
            const double dt=std::min(seconds,1.);
            const Vec half=s.v+gravity(s.p)*(.5*dt);
            s.p=s.p+half*dt;
            s.v=half+gravity(s.p)*(.5*dt);
            s.elapsed+=dt;
            seconds-=dt;
            if(s.altitude()<=0) {
                s.p=s.p*(Radius/s.p.length());
                s.impact=true;
            }
        }
    }
};
template<class Solver=TwoBody>
struct FlightPlan {
    using Physics = Solver;
    State live;
    double fuel=12, yaw=0, dv=0;
    double available() const { return 24*std::log1p(fuel/12); }
    Vec direction() const {
        const double a=live.angle()-yaw;
        return {-std::sin(a),std::cos(a)};
    }
    State preview() const {
        State s=live;
        s.v=s.v+direction()*dv;
        return s;
    }
    bool commit() {
        if(live.impact || dv<=0 || dv>available()) return false;
        live=preview();
        fuel=std::max(0.,fuel+(12+fuel)*std::expm1(-dv/24));
        dv=0;
        return true;
    }
    void advance(double seconds) { Solver::advance(live,seconds); }
    State forecast(double seconds) const {
        State s=preview();
        Solver::advance(s,seconds);
        return s;
    }
    // Prograde transfer to a 40,000 km apoapsis altitude.
    static FlightPlan departure() {
        FlightPlan f;
        const double r=f.live.p.length();
        f.dv=std::sqrt(Mu*(2/r-2/(r+Radius+40000)))-f.live.v.length();
        return f;
    }
};
}
