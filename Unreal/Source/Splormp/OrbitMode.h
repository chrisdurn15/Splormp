#pragma once
#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "GameFramework/HUD.h"
#include "SplormpOrbit.h"
#include "SplormpView.h"
#include "OrbitMode.generated.h"

UCLASS()
class AOrbitMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    AOrbitMode();
};

UCLASS()
class AOrbitHUD : public AHUD
{
    GENERATED_BODY()
public:
    virtual void DrawHUD() override;
    virtual void Tick(float DeltaSeconds) override;
private:
    UPROPERTY(Transient)
    TObjectPtr<UTexture2D> Frame;
    Flight::FlightPlan<> Plan = Flight::FlightPlan<>::departure();
    Flight::View Scene;
    bool Planning = true;
    bool Extra = false;
    int32 Rate = 0;
    int32 Turn = 0;
    double FrameDelay = 0;
};
