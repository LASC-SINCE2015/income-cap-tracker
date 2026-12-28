# 0006 最新の APK を Releases に置く

- 状態: 採用
- 日付: 2026-12-29

## 状況

APK は Actions の実行結果の Artifacts に zip で置かれる。スマホからは見つけにくく、GitHub へのログインと zip の展開もいる。

## 決定

- master のビルドで、固定の鍵（0004）で署名できたときは、Releases の `apk-latest` に `income-cap-tracker.apk` を置き直す。
- ダウンロードのリンクは、いつも次のものを使う。
  `https://github.com/LASC-SINCE2015/income-cap-tracker/releases/latest/download/income-cap-tracker.apk`
- ビルド番号（Android の versionCode）は、Actions の実行番号にする。上から入れて更新できるようにするため。

## 影響

- Releases はリポジトリと同じく公開なので、誰でも APK をダウンロードできる。
- 鍵が Secrets にないとき（フォークなど）は Releases に置かない。
