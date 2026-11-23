import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  // ProviderScope is installed now so the data layer can hang providers off it
  // without restructuring the app; Phase 1 screens still hold their own state.
  runApp(const ProviderScope(child: SmsInsightApp()));
}
