import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/push_notification_service.dart';
import 'state/driver_app_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Push notifications are optional: the app still works (with polling) if
  // Firebase can't start.
  PushNotificationService? push;
  try {
    await Firebase.initializeApp();
    push = PushNotificationService();
  } catch (e) {
    debugPrint('Firebase not available, push notifications off: $e');
  }

  runApp(GlceerDriverApp(push: push));
}

class GlceerDriverApp extends StatefulWidget {
  const GlceerDriverApp({super.key, this.controller, this.push});

  final DriverAppController? controller;
  final PushNotificationService? push;

  @override
  State<GlceerDriverApp> createState() => _GlceerDriverAppState();
}

class _GlceerDriverAppState extends State<GlceerDriverApp>
    with WidgetsBindingObserver {
  late final DriverAppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? DriverAppController();
    _controller.attachPush(widget.push);
    _controller.init();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.onAppResumed();
    } else if (state == AppLifecycleState.paused) {
      _controller.onAppPaused();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final isLogin = !_controller.loggedIn;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isLogin
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: MaterialApp(
            title: 'GLCEER Delivery',
            debugShowCheckedModeBanner: false,
            theme: buildGlceerTheme(),
            home: isLogin
                ? LoginScreen(controller: _controller)
                : HomeShell(controller: _controller),
          ),
        );
      },
    );
  }
}
