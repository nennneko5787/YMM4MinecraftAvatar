# YMM4MinecraftAvatar
YMM4でMinecraftのアバターを簡単に表示できるプラグイン。

## インストール

1. [リリースページ](https://github.com/nennneko5787/YMM4MinecraftAvatar/releases/) から最新のプラグインファイル(`.ymme`のもの)をダウンロードする。
2. ダウンロードした`.ymme`ファイルを開く。
3. 画面の指示に従ってインストールする。

## 使い方

図形の種類にMinecraftアバターが追加されているので、これを使用してください。  
**エディション**は表示したいアバターを持つユーザーのエディションを選択してください。  
プレイヤー名には表示したいアバターを持つユーザーの名前を入力してください。

## スクリーンショット

![screenshot](screenshot.png)

## 開発者向け (リリースの自動化)

`v*` または `x.y.z` 形式のタグを push すると、GitHub Actions (`.github/workflows/release.yml`) が
公式の YMM4 Lite を参照してビルドし、`.ymme` を GitHub Release に自動添付します。

```bash
# 例: 1.0.2 をリリース
git tag 1.0.2
git push origin 1.0.2
```

ローカルで `.ymme` を作る場合は `build-ymme.ps1` を実行してください。

```powershell
pwsh ./build-ymme.ps1              # dist/YMM4MinecraftAvatar.ymme を生成
pwsh ./build-ymme.ps1 -Version 1.0.2
```
