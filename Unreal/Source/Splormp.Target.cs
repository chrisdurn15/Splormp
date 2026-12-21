using UnrealBuildTool;

public class SplormpTarget : TargetRules
{
    public SplormpTarget(TargetInfo target) : base(target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        ExtraModuleNames.Add("Splormp");
    }
}
