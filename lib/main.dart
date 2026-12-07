import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state/driver_app_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const GlceerDriverApp());
}

class GlceerDriverApp extends StatefulWidget {
  const GlceerDriverApp({super.key, this.controller});

  final DriverAppController? controller;

  @override
  State<GlceerDriverApp> createState() => _GlceerDriverAppState();
}

class _GlceerDriverAppState extends State<GlceerDriverApp> {
  late final DriverAppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? DriverAppController();
    _controller.init();
  }

  @override
  void dispose() {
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
