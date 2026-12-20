# 0004 APK は固定の鍵で署名し、鍵は GitHub の Secrets に置く

- 状態: 採用
- 日付: 2026-12-20

## 状況

データはスマホの中だけにある（0001）。Android は、前と違う鍵で署名された APK を上書きで入れられないので、入れ直すとデータが消える。GitHub Actions のデバッグ用の鍵はビルドのたびに変わる。

## 決定

- 開発者が作った固定の鍵（upload-keystore.jks）で release を署名する。
- 鍵とパスワードは GitHub の Secrets（`ANDROID_KEYSTORE_BASE64`・`ANDROID_KEYSTORE_PASSWORD`・`ANDROID_KEY_ALIAS`・`ANDROID_KEY_PASSWORD`）に置き、ビルドのときだけ `app/android/key.properties` と鍵のファイルを作る。どちらも `.gitignore` で除く。
- Secrets がないとき（フォークからのプルリクエストなど）は、デバッグ用の鍵で署名する。
- 鍵の元のファイルとパスワードは、開発者の手元の安全な場所に控えを置く。

## 影響

- 鍵をなくすと、同じアプリとして更新できなくなる（入れ直しになり、データが消える）。
- フォークして自分の家族用に使う人は、自分の鍵を作って自分のリポジトリの Secrets に置く。
