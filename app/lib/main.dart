import 'package:flutter/material.dart';

import 'app.dart';
import 'data/store.dart';
import 'data/system_sharer.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(IncomeCapApp(store: PrefsDataStore(), sharer: const SystemSharer()));
}
