import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'app/licenses.dart';
import 'core/format/arabic_format.dart';
import 'features/auth/presentation/auth_bloc.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  await initArabicFormatting();
  await configureDependencies(pushAvailable: await _startFirebase());
  runApp(
    SunbulaApp(
      authBloc: sl<AuthBloc>()..add(const AuthStarted()),
      pushTaps: pushTaps(),
    ),
  );
}

/// Starts Firebase for push notifications; false, reported, when it cannot
/// start: the app runs on without notifications.
Future<bool> _startFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return true;
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'push notifications',
        context: ErrorDescription('while starting Firebase'),
      ),
    );
    return false;
  }
}
