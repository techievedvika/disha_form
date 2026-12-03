// import 'package:flutter/material.dart';
// import 'core/constants/app_theme.dart';
// import 'presentation/splash/splash_screen.dart';
//
// void main() {
//   runApp(const FormBuilderApp());
// }
//
// class FormBuilderApp extends StatelessWidget {
//   const FormBuilderApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.lightTheme,
//       home: SplashScreen(),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'core/constants/app_theme.dart';
import 'core/network/api_client.dart';
import 'core/session/session_service.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/splash/splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // the server rejected our token (expired, or the person was deactivated): back to login
  ApiClient.onUnauthorized = () async {
    await SessionService.clear();
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen()),
          (route) => false,
    );
  };

  runApp(const FormBuilderApp());
}

class FormBuilderApp extends StatelessWidget {
  const FormBuilderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: SplashScreen(),
    );
  }
}
