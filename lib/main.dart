import 'package:flutter/material.dart';

import 'app.dart';
import 'core/data/puzzle_catalog.dart';
import 'core/services/progress_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PuzzleCatalog.load();
  final ProgressStore store = ProgressStore();
  final progress = await store.load();
  runApp(LexitraApp(store: store, initialProgress: progress));
}
