#include "OrbitMode.h"
#include "Engine/Canvas.h"
#include "Engine/Texture2D.h"
#include "GameFramework/PlayerController.h"
#include "InputCoreTypes.h"
#include "RHI.h"
#include "Modules/ModuleManager.h"

IMPLEMENT_PRIMARY_GAME_MODULE(FDefaultGameModuleImpl, Splormp, "Splormp");

namespace {
constexpr int32 Rates[] = {0,1,60,600,3600};
}

AOrbitMode::AOrbitMode()
{
    DefaultPawnClass = nullptr;
    HUDClass = AOrbitHUD::StaticClass();
}

void AOrbitHUD::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    auto* PC = GetOwningPlayerController();
    if (!PC) return;
    auto Press = [PC](FKey K){ return PC->WasInputKeyJustPressed(K); };
    auto Held = [PC](FKey K){ return int32(PC->IsInputKeyDown(K)); };
    if (Press(EKeys::R)) {
        Plan = Flight::FlightPlan<>::departure();
        Rate = 0;
        Planning = true;
        Extra = false;
    }
    if (Press(EKeys::M)) Extra = !Extra;
    if (Press(EKeys::Tab)) Planning = !Planning;
    if (Press(EKeys::T)) Rate = (Rate+1)%5;
    if (Press(EKeys::SpaceBar)) Rate = Rate ? 0 : 1;
    if (Press(EKeys::X)) Plan.dv = 0;
    Turn = Held(EKeys::D)-Held(EKeys::A);
    double Step = FMath::Min(DeltaSeconds,.1f)*(Held(EKeys::LeftShift)?.1:1.);
    Plan.yaw = std::remainder(Plan.yaw+Turn*Step,Flight::Tau);
    if (Planning) {
        Plan.dv = std::clamp(Plan.dv+(Held(EKeys::W)-Held(EKeys::S))*Step,0.,Plan.available());
        if (Press(EKeys::Enter) && Plan.commit()) {
            Planning = false;
            Rate = 1;
        }
    }
    Plan.advance(Rates[Rate]*FMath::Min(DeltaSeconds,.1f));
    if (Plan.live.impact) Rate = 0;
    FrameDelay -= DeltaSeconds;
}

void AOrbitHUD::DrawHUD()
{
    Super::DrawHUD();
    if (!Canvas || !Canvas->SizeX || !Canvas->SizeY) return;
    const float W=Canvas->SizeX, H=Canvas->SizeY;
    const int32 Width=960, Height=FMath::Clamp(FMath::RoundToInt(Width*H/W),180,1920);
    if (!Frame || Frame->GetSizeY()!=Height) {
        Frame=UTexture2D::CreateTransient(Width,Height,PF_B8G8R8A8);
        Frame->SRGB=true;
        Frame->UpdateResource();
        FrameDelay=0;
    }
    // Copy per upload: render thread can still be reading the previous frame.
    if (FrameDelay<=0) {
        FrameDelay=1./30;
        Scene.render(Plan.live,Plan.yaw,Turn,Extra,Width,Height);
        const int32 Bytes=Width*Height*4;
        uint8* Copy=static_cast<uint8*>(FMemory::Malloc(Bytes));
        FMemory::Memcpy(Copy,Scene.pixels.data(),Bytes);
        Frame->UpdateTextureRegions(0,1,new FUpdateTextureRegion2D(0,0,0,0,Width,Height),
            Width*4,4,Copy,[](uint8* Data,const FUpdateTextureRegion2D* Region){
                FMemory::Free(Data);
                delete Region;
            });
    }
    DrawTexture(Frame.Get(),0,0,W,H,0,0,1,1);
    const FLinearColor Mint(.24f,1,.8f), Gold(1,.54f,.15f);
    const float Scale=H/720.f;
    auto Label=[&](FString Message,float X,float Y,FLinearColor Ink) {
        DrawText(Message,Ink,X*W,Y*H,nullptr,Scale);
    };
    const double Radius=H*(Planning?.32:.155);
    auto Dial=[&](double Angle,double K) {
        return FVector2D(W*.5+Radius*K*std::sin(Angle),H*.62-Radius*K*std::cos(Angle));
    };
    auto Stroke=[&](FVector2D A,FVector2D B,FLinearColor Ink,float Thickness=1.f){
        DrawLine(A.X,A.Y,B.X,B.Y,Ink,Thickness*Scale);
    };
    const FLinearColor Arc(.24f,1,.8f,Planning?.85f:.22f);
    for (int I=-180; I<180; ++I) {
        if (!Planning && FMath::Abs(I)>48) continue;
        double A=Flight::Tau*I/360;
        Stroke(Dial(A,1),Dial(A+Flight::Tau/360,1),Arc);
        if (I%5==0) Stroke(Dial(A,1),Dial(A,I%30?.98:.94),Arc);
    }
    double Pro=Plan.live.angle()+Flight::Tau/4-std::atan2(Plan.live.v.y,Plan.live.v.x);
    Stroke(Dial(Pro,.92),Dial(Pro,1.05),Mint,3);
    Stroke(Dial(Plan.yaw,.86),Dial(Plan.yaw,1.05),Gold,4);
    Label(FString::Printf(TEXT("RIME   /   %.0f km ALT     %.3f km/s     x%d"),Plan.live.altitude(),Plan.live.v.length(),Rates[Rate]),.03,.04,Mint);
    Label(FString::Printf(TEXT("T + %.2f h     %.1f deg sky"),Plan.live.elapsed/3600,Plan.live.diameter()*360/Flight::Tau),.74,.04,Mint);
    if (Planning) {
        // The inset uses the same fixed-step solver and physical scale
        // for the planet, current position and projected six-hour coast.
        const FVector2D Center(.855*W,.47*H);
        const double MapScale=.125*H/47000.;
        auto Map=[&](Flight::Vec P) {
            return Center+FVector2D(P.y,-P.x)*MapScale;
        };
        for(int I=0;I<48;++I) {
            double A=I*Flight::Tau/48;
            double B=(I+1)*Flight::Tau/48;
            Stroke(Map({Flight::Radius*std::cos(A),Flight::Radius*std::sin(A)}),
                   Map({Flight::Radius*std::cos(B),Flight::Radius*std::sin(B)}),Mint);
        }
        auto Future=Plan.preview();
        auto Probe=Future;
        for(int I=1;I<=360 && !Probe.impact;++I) {
            auto Prev=Map(Probe.p);
            Flight::FlightPlan<>::Physics::advance(Probe,60);
            if(I<=30) Future=Probe;
            if ((Map(Probe.p)-Center).Size()<=H*.14)
                Stroke(Prev,Map(Probe.p),Gold,1.5f);
        }
        auto Here=Map(Plan.live.p);
        if ((Here-Center).Size()<=H*.14)
            DrawRect(Mint,Here.X-3,Here.Y-3,6,6);
        Label(TEXT("6 h   /   RIME"),.815,.64,Mint);
        Label(FString::Printf(TEXT("BURN   %.3f km/s    |    %.1f deg from tangent    |    %.2f t fuel"),Plan.dv,Plan.yaw*360/Flight::Tau,Plan.fuel),.03,.10,Gold);
        Label(Future.impact ? FString(TEXT("IMPACT within 30 min")) :
            FString::Printf(TEXT("ALT +30 min    %.0f km"),Future.altitude()),.74,.10,Gold);
        Label(TEXT("A/D  Turn     W/S  Burn size     Shift  Fine     X  Clear     Enter  Burn"),.03,.89,Gold);
    }
    Label(TEXT("Tab  Plan / cruise     T  Warp     Space  Run / pause     M  Cargo fit test     R  Reset"),.03,.94,Mint);
    if (Plan.live.impact) Label(TEXT("Surface reached   /   R to reset"),.42,.16,Gold);
}
