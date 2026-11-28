using YukkuriMovieMaker.Plugin.Shape;
using YukkuriMovieMaker.Project;

namespace YMM4MinecraftAvatar;

public class MinecraftAvatarPlugin : IShapePlugin
{
    static bool updateCheckStarted;

    public string Name => "Minecraftアバター";
    public bool IsExoShapeSupported => false;
    public bool IsExoMaskSupported => false;

    public MinecraftAvatarPlugin()
    {
        // 起動時に一度だけ、GitHubのリリース情報を確認して更新を通知する
        if (updateCheckStarted)
            return;
        updateCheckStarted = true;
        _ = UpdateChecker.CheckAsync();
    }

    public IShapeParameter CreateShapeParameter(SharedDataStore? sharedData)
        => new MinecraftAvatarShapeParameter(sharedData);
}