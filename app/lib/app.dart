import 'package:flutter/material.dart';

import 'data/store.dart';
import 'domain/sharer.dart';
import 'ui/home_page.dart';

class IncomeCapApp extends StatelessWidget {
  const IncomeCapApp({super.key, required this.store, required this.sharer, this.clock});

  final DataStore store;
  final Sharer sharer;

  /// 今日の日付。テストで固定するときに渡す。
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0A2540);
    return MaterialApp(
      title: '扶養チェック',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: HomePage(store: store, sharer: sharer, clock: clock ?? DateTime.now),
    );
  }
}
