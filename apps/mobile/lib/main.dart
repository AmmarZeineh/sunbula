import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'app/licenses.dart';
import 'core/format/arabic_format.dart';
import 'features/auth/presentation/auth_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  await initArabicFormatting();
  await configureDependencies();
  runApp(SunbulaApp(authBloc: sl<AuthBloc>()..add(const AuthStarted())));
}
