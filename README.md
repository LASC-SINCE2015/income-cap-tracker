# income-cap-tracker（扶養チェック）

アルバイトの収入が、扶養の「年収の壁」を超えないかを確かめるスマホアプリです。月ごとの給与を「確定（給与明細）」か「見込み（シフト予定）」で入れると、年間の累計、目標上限まであといくらか、今後の月あたりの目安を出し、割合に応じて色で注意します。

集計は、扶養してくれている人（親など）に、LINE やメールでそのまま送れます。データはスマホの中だけに保存し、サーバーには送りません。アカウント登録もいりません。

> 年収の壁の金額は、制度改正や加入している健康保険で変わります。アプリの候補は目安なので、国税庁や健康保険の案内で確認してから設定してください。

## フォルダ構成

| フォルダ | 内容 |
|---|---|
| [spec/](spec/README.md) | 仕様書（何を作るか） |
| [design/](design/decisions/README.md) | 設計の決めごと |
| [app/](app/README.md) | Flutter アプリ本体 |
| [testing/](testing/README.md) | 確認内容と確認結果 |
| [tools/](tools/) | 開発用スクリプト（署名の鍵づくり） |

## ビルド

push すると GitHub Actions（[.github/workflows/build.yml](.github/workflows/build.yml)）が静的解析・テストをして、Android の APK を作ります。実行結果の Artifacts から `app-release-apk` をダウンロードして、Android のスマホに入れて使えます。
