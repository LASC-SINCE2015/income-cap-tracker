import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:income_cap_tracker/app.dart';
import 'package:income_cap_tracker/data/store.dart';
import 'package:income_cap_tracker/domain/models.dart';
import 'package:income_cap_tracker/domain/sharer.dart';

class FakeSharer implements Sharer {
  String? lastText;
  @override
  Future<void> share(String text, {String? subject}) async => lastText = text;
}

void main() {
  testWidgets('月の額を入れると残りが減り、送る文面に入る', (tester) async {
    final store = MemoryDataStore(const AppData(
      profile: Profile(
          name: 'わたし', category: MemberCategory.university, targetLimit: 1300000),
    ));
    final sharer = FakeSharer();
    await tester.pumpWidget(IncomeCapApp(
      store: store,
      sharer: sharer,
      clock: () => DateTime(2026, 12, 20),
    ));
    await tester.pumpAndSettle();
    expect(find.text('1,300,000円'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('month-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('month-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amount')), '300000');
    await tester.ensureVisible(find.byKey(const Key('save-month')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-month')));
    await tester.pumpAndSettle();

    // 月を探すために下へスクロールしたので、上に戻してから残りを確かめる
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('1,000,000円'), findsOneWidget);
    final saved = await store.load();
    expect(saved.recordOf(2026, 1)!.amount, 300000);
    expect(saved.recordOf(2026, 1)!.isConfirmed, isTrue); // 過ぎた月は確定から始まる

    await tester.tap(find.text('集計を送る'));
    await tester.pumpAndSettle();
    expect(sharer.lastText, contains('1月 300,000円（確定）'));
  });
}
