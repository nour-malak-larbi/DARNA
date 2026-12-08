import 'package:flutter/material.dart';
import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/core/theme/darna_theme.dart';
import 'package:darna_app/data/darna_scope.dart';
import 'package:darna_app/data/demo_store.dart';
import 'package:darna_app/features/auth/presentation/screens/auth_screens.dart';

enum _AppRoute {
  welcome,
  login,
  register,
  forgotPassword,
  home,
}

class DarnaApp extends StatefulWidget {
  const DarnaApp({super.key, this.store});

  /// Demo data source; defaults to the seeded household.
  final DemoStore? store;

  @override
  State<DarnaApp> createState() => _DarnaAppState();
}

class _DarnaAppState extends State<DarnaApp> {
  _AppRoute _route = _AppRoute.welcome;
  late final DemoStore _store = widget.store ?? DemoStore.seeded();

  @override
  Widget build(BuildContext context) {
    return DarnaScope(
      store: _store,
      child: _buildApp(),
    );
  }

  Widget _buildApp() {
    return MaterialApp(
      title: 'Darna',
      debugShowCheckedModeBanner: false,
      theme: DarnaTheme.light,
      home: switch (_route) {
        _AppRoute.welcome => WelcomeScreen(
            onGetStarted: () => setState(() => _route = _AppRoute.register),
            onLogin: () => setState(() => _route = _AppRoute.login),
          ),
        _AppRoute.login => LoginScreen(
            onBack: () => setState(() => _route = _AppRoute.welcome),
            onForgotPassword: () =>
                setState(() => _route = _AppRoute.forgotPassword),
            onCreateAccount: () => setState(() => _route = _AppRoute.register),
            onLoginSubmit: (email, _) {
              _store.signIn(email: email);
              setState(() => _route = _AppRoute.home);
            },
          ),
        _AppRoute.register => RegistrationScreen(
            onBack: () => setState(() => _route = _AppRoute.welcome),
            onLoginTap: () => setState(() => _route = _AppRoute.login),
            onCreateAccount: (name, email, _) {
              _store.register(name: name, email: email);
              setState(() => _route = _AppRoute.home);
            },
          ),
        _AppRoute.forgotPassword => ForgotPasswordScreen(
            onBack: () => setState(() => _route = _AppRoute.login),
            onBackToLogin: () => setState(() => _route = _AppRoute.login),
            onSendReset: (_) {},
          ),
        _AppRoute.home => AppShell(
            onLogOut: () {
              _store.signOut();
              setState(() => _route = _AppRoute.welcome);
            },
          ),
      },
    );
  }
}
