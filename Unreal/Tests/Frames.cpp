#include "../Source/Splormp/SplormpView.h"
#include <cstdio>
int main(){
    auto plan=Flight::FlightPlan<>::departure();
    Flight::View view;
    plan.commit();
    for(int i=0;i<3;++i) {
        view.render(plan.live,.28,1,false,960,540);
        std::printf("P6\n960 540\n255\n");
        for(auto p:view.pixels) for(int shift:{16,8,0}) std::putchar((p>>shift)&255);
        plan.advance(i==0?1800:19800);
    }
}
