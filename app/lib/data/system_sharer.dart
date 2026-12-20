import 'package:share_plus/share_plus.dart';

import '../domain/sharer.dart';

/// 端末の共有メニューを開く。送る相手とアプリ（LINE・メールなど）は本人が選ぶ。
class SystemSharer implements Sharer {
  const SystemSharer();

  @override
  Future<void> share(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}
