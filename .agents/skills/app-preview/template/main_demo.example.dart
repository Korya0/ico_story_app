// Shape of lib/main_demo.dart. Adapt to the project; this file is not copied as is.
import 'package:flutter/material.dart';

import 'demo/preview_bridge.dart';
// import the app's real root widget, router, DI and theme/locale controllers.

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final bridge = PreviewBridge.instance;

  // 1. Register fakes where main.dart registers real services (API, Firebase,
  //    storage, camera, biometrics). Fakes read bridge.screenState and call
  //    bridge.ask('camera') where the real app would raise a system prompt.

  // 2. Connect only what the app really supports to its real controllers:
  // bridge.onGo = (route) => router.go(route);
  // bridge.onLocale = (code) => localeController.set(Locale(code));
  // bridge.onRole = (role) => fakeAuth.signInAs(role);
  // bridge.onNotification = (id) => notificationHandler.open(samplePayload(id));
  // bridge.onQuickLogin = () => fakeAuth.signInDemo();

  bridge.start();

  // 3. Run the real root widget. Pass PreviewRouteObserver() to its navigator.
  runApp(const DemoShell(arabicKeyboard: true, child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); // placeholder: delete and import the real one
  @override
  Widget build(BuildContext context) => const MaterialApp(home: Scaffold());
}
