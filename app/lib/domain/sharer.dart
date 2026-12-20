/// 集計を扶養してくれている人に届ける方法。
///
/// 今は端末の共有メニュー（LINE・メールなど）で送る方法だけ。
/// あとで Google ドライブのファイルを自動で更新する方法などを足すときは、
/// この形で実装を増やし、設定画面で選べるようにする。
library;

abstract class Sharer {
  Future<void> share(String text, {String? subject});
}
