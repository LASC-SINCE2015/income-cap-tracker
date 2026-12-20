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

## 署名の鍵（初回だけ）

データはスマホの中だけにあるので、APK は毎回同じ鍵で署名しないと上書きで更新できず、入れ直すとデータが消えます（[design/decisions/0004](../design/decisions/0004_release_signing_key.md)）。最初に一度だけ、鍵を作って GitHub に登録します。

### かんたんな方法（Windows・スクリプト）

リポジトリ直下の PowerShell で、鍵を置くフォルダ（リポジトリの外の安全な場所）を指定して実行します。パスワードは自動で作られ、画面には出ません。鍵とパスワードのメモはそのフォルダに置かれます。gh（GitHub CLI）にログイン済みなら Secrets への登録まで行い、そうでなければ登録に使う値をファイルに書き出します。Java の keytool が必要です。

```powershell
./tools/create_signing_key.ps1 -OutDir "<鍵を置くフォルダ>"
```

### 手で行う方法

1. 鍵を作る（Java の `keytool` を使います。パスワードは自分で決めて入力します。`\` は使わないでください）。

   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. 鍵のファイルを文字にする（Windows の PowerShell の例）。

   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("upload-keystore.jks")) | Set-Content keystore-base64.txt
   ```

3. GitHub のリポジトリの Settings → Secrets and variables → Actions → New repository secret で、次の 4 つを登録する。

   | 名前 | 中身 |
   |---|---|
   | `ANDROID_KEYSTORE_BASE64` | keystore-base64.txt の中身 |
   | `ANDROID_KEYSTORE_PASSWORD` | 鍵ストアのパスワード |
   | `ANDROID_KEY_ALIAS` | `upload` |
   | `ANDROID_KEY_PASSWORD` | 鍵のパスワード（聞かれなかったときは鍵ストアと同じ） |

4. `upload-keystore.jks` とパスワードは、リポジトリの外の安全な場所に控えを置く。`keystore-base64.txt` は消す。

登録したあとに push（または Actions の画面から実行）すると、その鍵で署名した APK ができます。手元で同じ鍵を使うときは、`android/key.properties` に `storePassword`・`keyPassword`・`keyAlias`・`storeFile`（鍵のファイルの場所）を書きます。このファイルと鍵はリポジトリに入りません。
