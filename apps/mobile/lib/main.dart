import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'core/format/arabic_format.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initArabicFormatting();
  await configureDependencies();
  runApp(const SunbulaApp());
}
