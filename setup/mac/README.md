# Macでの開発準備

**現在はMac側の診断まで可能です。** アプリの起動には、今後追加する共通の `compose.yaml` とアプリ本体が必要です。

Finderでこのフォルダを開いて、使いたいファイルをダブルクリックします。ターミナルならリポジトリ直下で `./setup/mac/check.command` のように実行できます。

| ファイル | 使うタイミング |
| --- | --- |
| check.command | Git、Docker、Compose、アプリ設定を調べる。インストールや起動はしない |
| setup.command | 初回。Docker Desktopの起動を待ち、環境ファイルの準備、ビルド、起動を行う |
| start.command | 開発を始めるときに起動する |
| stop.command | コンテナとネットワークを削除する。名前付きボリュームは保持する |
| rebuild.command | 依存ライブラリやDockerfileを変更した後に再ビルドして起動する |

## 初回の手順

1. Gitがない場合はターミナルで `xcode-select --install` を実行します。
2. `setup.command` を開きます。Dockerが未導入なら[公式ページ](https://docs.docker.com/desktop/setup/install/mac-install/)からMacのチップに合ったDocker Desktopをインストールし、初回設定後に再実行します。
3. 共通設定の追加後は、[Vueの画面](http://localhost:5173)と[FastAPIの仕様書](http://localhost:8000/docs)の両方が応答するとブラウザが開きます。

既存の `.env` は上書きしません。初回に `.env.example` がある場合は、Gitの除外設定を確認してからコピーします。APIキーはGitに登録しないでください。

`common.zsh` は各コマンドから呼ぶ共通処理です。実行権限のエラーが出たら、リポジトリ直下で `chmod +x setup/mac/*.command` を実行してください。
