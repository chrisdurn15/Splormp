#include "../Source/Splormp/SplormpOrbit.h"
#include <cassert>
#include <cstdio>
using namespace Flight;
int main() {
    FlightPlan<> f;
    auto start=f.live;
    f.advance(Tau*start.p.length()/start.v.length());
    assert((f.live.p+start.p*(-1)).length()<0.03);
    f=FlightPlan<>::departure();
    auto future=f.forecast(21600);
    assert(f.live.elapsed==0 && f.fuel==12);
    assert(f.commit() && f.fuel<12);
    f.advance(21600);
    assert((future.p+f.live.p*(-1)).length()<1e-6);
    assert(f.live.diameter()<start.diameter()/6);
    std::printf("Diameter %.2f -> %.2f degrees, altitude %.2f km\n",start.diameter()*360/Tau,f.live.diameter()*360/Tau,f.live.altitude());
    f.dv=100;
    assert(!f.commit());
    f={};
    f.yaw=Tau/2;
    f.dv=1;
    assert(f.commit());
    f.advance(4000);
    assert(f.live.impact);
}
