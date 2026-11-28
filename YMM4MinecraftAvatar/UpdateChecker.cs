using System.Diagnostics;
using System.Net.Http;
using System.Reflection;
using System.Text.Json;
using System.Windows;

namespace YMM4MinecraftAvatar;

/// <summary>
/// GitHubのリリース情報を確認し、新しいバージョンがあれば通知する。
/// 他のYMM4プラグインのアップデート通知を参考に、プラグイン本体に依存させず
/// 自己完結で動作する実装にしている。
/// </summary>
internal static class UpdateChecker
{
    const string Owner = "nennneko5787";
    const string Repo = "YMM4MinecraftAvatar";

    static readonly HttpClient http = new() { Timeout = TimeSpan.FromSeconds(10) };

    /// <summary>
    /// 最新リリースを確認し、現在より新しいバージョンがあればユーザーに通知する。
    /// 通信・通知はすべて非同期で、失敗してもプラグイン本体には影響しない。
    /// </summary>
    public static async Task CheckAsync()
    {
        try
        {
            var current = Assembly.GetExecutingAssembly().GetName().Version ?? new Version(0, 0, 0);
            var latest = await GetLatestVersionAsync().ConfigureAwait(false);
            if (latest is null || latest <= current)
                return;

            var app = Application.Current;
            if (app is null)
                return;

            var url = $"https://github.com/{Owner}/{Repo}/releases/latest";

            // UIスレッドで通知を表示する
            await app.Dispatcher.InvokeAsync(() =>
            {
                var result = MessageBox.Show(
                    $"Minecraftアバターの新しいバージョン (v{latest}) が利用できます。\n\nダウンロードページを開きますか？",
                    "Minecraftアバター - アップデートのお知らせ",
                    MessageBoxButton.YesNo,
                    MessageBoxImage.Information);

                if (result == MessageBoxResult.Yes)
                    OpenUrl(url);
            }).Task.ConfigureAwait(false);
        }
        catch
        {
            // ネットワークエラー等は無視する
        }
    }

    static async Task<Version?> GetLatestVersionAsync()
    {
        var json = await http
            .GetStringAsync($"https://api.github.com/repos/{Owner}/{Repo}/releases/latest")
            .ConfigureAwait(false);

        using var doc = JsonDocument.Parse(json);
        if (!doc.RootElement.TryGetProperty("tag_name", out var tagElem))
            return null;

        var tag = tagElem.GetString();
        if (string.IsNullOrWhiteSpace(tag))
            return null;

        // "v1.2.3" のようなプレフィックスを許容する
        var text = tag.Trim().TrimStart('v', 'V');
        return Version.TryParse(text, out var version) ? version : null;
    }

    static void OpenUrl(string url)
    {
        try
        {
            Process.Start(new ProcessStartInfo(url) { UseShellExecute = true });
        }
        catch
        {
            // ブラウザが開けない環境では何もしない
        }
    }
}