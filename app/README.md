# app（Flutter アプリ本体）

## フォルダ構成

| 場所 | 内容 |
|---|---|
| lib/domain/ | データの形・集計・送る文面など、画面に依らない処理 |
| lib/data/ | 端末への保存と、共有メニューを開く処理 |
| lib/ui/ | 画面 |
| test/ | テスト |

## よく使うコマンド（app/ で実行）

```bash
flutter test
flutter analyze

# 家族用の設定ファイルを渡して実行・ビルドする（なくてもよい）
flutter run --dart-define-from-file=<設定ファイルのパス>
flutter build apk --release --dart-define-from-file=<設定ファイルのパス>
```

`android/` フォルダがまだないときは、先に `flutter create --platforms=android --org io.github.lascsince2015 --project-name income_cap_tracker .` で作ってください（既にあるファイルは上書きされません）。
