using UnrealBuildTool;

public class SplormpEditorTarget : TargetRules
{
    public SplormpEditorTarget(TargetInfo target) : base(target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        ExtraModuleNames.Add("Splormp");
    }
}
