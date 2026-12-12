import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:darna_app/core/theme/darna_theme.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/features/auth/logic/auth_cubit.dart';
import 'package:darna_app/features/auth/logic/auth_state.dart';
import 'package:darna_app/features/auth/presentation/screens/auth_screens.dart';
import 'package:darna_app/features/bills/logic/bills_cubit.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/planner/logic/holidays_cubit.dart';
import 'package:darna_app/features/planner/logic/tasks_cubit.dart';
import 'package:darna_app/features/profile/logic/notifications_cubit.dart';
import 'package:darna_app/features/profile/logic/notifications_state.dart';
import 'package:darna_app/features/profile/data/models/app_settings.dart';
import 'package:darna_app/features/profile/logic/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Creates the Cubits from the repositories and starts the app.
class DarnaApp extends StatelessWidget {
  const DarnaApp({super.key, this.dependencies});

  /// Where data lives; defaults to the in-memory demo household.
  final AppDependencies? dependencies;

  @override
  Widget build(BuildContext context) {
    final deps = dependencies ?? AppDependencies.inMemory();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(deps.auth)..checkSession()),
        BlocProvider(create: (_) => BillsCubit(deps.bills, deps.clock)..load()),
        BlocProvider(create: (_) => TasksCubit(deps.tasks, deps.clock)..load()),
        BlocProvider(
          create: (_) => FamilyCubit(deps.family, deps.auth)..load(),
        ),
        BlocProvider(create: (_) => SettingsCubit(deps.settings)..load()),
        BlocProvider(
          create: (_) =>
              HolidaysCubit(deps.holidays)..loadYear(deps.clock.today.year),
        ),
        BlocProvider(
          create: (_) =>
              NotificationsCubit(deps.notifications, devices: deps.deviceTokens)
                ..start(),
        ),
      ],
      child: const DarnaAppView(),
    );
  }
}

enum _AuthRoute { welcome, login, register, forgotPassword }

/// The MaterialApp. Signed out, it shows the welcome and login screens;
/// signed in, it shows [AppShell] once the household data is loaded.
///
/// Expects the Cubits above it (see [DarnaApp]).
class DarnaAppView extends StatefulWidget {
  const DarnaAppView({super.key});

  @override
  State<DarnaAppView> createState() => _DarnaAppViewState();
}

class _DarnaAppViewState extends State<DarnaAppView> {
  _AuthRoute _route = _AuthRoute.welcome;

  void _go(_AuthRoute route) {
    // An error or "email sent" belongs to the screen that showed it.
    context.read<AuthCubit>().clearError();
    setState(() => _route = route);
  }

  void _accountChanged(BuildContext context, AuthState auth) {
    // Signing in can rename the member, and changes who "me" is. With real
    // accounts each account has its own household on the phone, so its
    // bills and tasks are read again too.
    context.read<FamilyCubit>().load();
    if (auth.isSignedIn) {
      context.read<BillsCubit>().reload();
      context.read<TasksCubit>().reload();
    }
    // Saves this phone's push token for the account, with its language.
    context.read<NotificationsCubit>().accountChanged(
      signedIn: auth.isSignedIn,
      language: pushLanguage(context.read<SettingsCubit>().state.languageCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The saved language; null follows the phone (English if unsupported).
    final languageCode = context.select(
      (SettingsCubit c) => c.state.languageCode,
    );
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (before, after) =>
              before.isSignedIn != after.isSignedIn ||
              before.memberId != after.memberId,
          listener: _accountChanged,
        ),
        // Server messages (e.g. "someone joined") come in the app language.
        BlocListener<SettingsCubit, AppSettings>(
          listenWhen: (before, after) =>
              before.languageCode != after.languageCode,
          listener: (context, settings) => context
              .read<NotificationsCubit>()
              .languageChanged(pushLanguage(settings.languageCode)),
        ),
        // Someone joined the household while the app was open: show them.
        BlocListener<NotificationsCubit, NotificationsState>(
          listenWhen: (before, after) =>
              before.householdUpdates != after.householdUpdates,
          listener: (context, _) {
            if (context.read<AuthCubit>().state.isSignedIn) {
              context.read<FamilyCubit>().load();
            }
          },
        ),
      ],
      child: MaterialApp(
        title: 'Darna',
        debugShowCheckedModeBanner: false,
        theme: DarnaTheme.light,
        locale: languageCode == null ? null : Locale(languageCode),
        supportedLocales: supportedAppLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        // Dates and amounts (core/utils/formatters.dart) follow the language
        // chosen here. Arabic also switches the layout to right-to-left.
        builder: (context, child) {
          Intl.defaultLocale = Localizations.localeOf(context).languageCode;
          return child!;
        },
        home: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, auth) => switch (auth.status) {
            AuthStatus.unknown => const _Splash(),
            AuthStatus.signedIn => _SignedIn(
              memberId: auth.memberId,
              onLogOut: () async {
                final auth = context.read<AuthCubit>();
                _go(_AuthRoute.welcome);
                // While still signed in: the server only lets an account
                // remove its own tokens.
                await context.read<NotificationsCubit>().forgetToken();
                await auth.signOut();
              },
            ),
            _ => _signedOutScreen(context, auth),
          },
        ),
      ),
    );
  }

  Widget _signedOutScreen(BuildContext context, AuthState state) {
    final auth = context.read<AuthCubit>();
    final error = state.error == null ? null : context.l10n.error(state.error!);
    return switch (_route) {
      _AuthRoute.welcome => WelcomeScreen(
        onGetStarted: () => _go(_AuthRoute.register),
        onLogin: () => _go(_AuthRoute.login),
      ),
      _AuthRoute.login => LoginScreen(
        onBack: () => _go(_AuthRoute.welcome),
        onForgotPassword: () => _go(_AuthRoute.forgotPassword),
        onCreateAccount: () => _go(_AuthRoute.register),
        onLoginSubmit: (email, password) =>
            auth.signIn(login: email, password: password),
        isLoading: state.isLoading,
        errorMessage: error,
      ),
      _AuthRoute.register => RegistrationScreen(
        onBack: () => _go(_AuthRoute.welcome),
        onLoginTap: () => _go(_AuthRoute.login),
        onCreateAccount: (name, email, password) =>
            auth.register(name: name, email: email, password: password),
        isLoading: state.isLoading,
        errorMessage: error,
      ),
      _AuthRoute.forgotPassword => ForgotPasswordScreen(
        onBack: () => _go(_AuthRoute.login),
        onBackToLogin: () => _go(_AuthRoute.login),
        onSendReset: auth.sendPasswordReset,
        sent: state.status == AuthStatus.resetSent,
        isLoading: state.isLoading,
        errorMessage: error,
      ),
    };
  }
}

/// Shows [AppShell] once bills, tasks and the household (for the member who
/// just signed in) are loaded.
class _SignedIn extends StatelessWidget {
  const _SignedIn({required this.memberId, required this.onLogOut});

  final String? memberId;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    final billsReady = context.select(
      (BillsCubit c) => c.state.status.isLoaded,
    );
    final tasksReady = context.select(
      (TasksCubit c) => c.state.status.isLoaded,
    );
    final familyReady = context.select(
      (FamilyCubit c) => c.state.status.isLoaded && c.state.meId == memberId,
    );
    return billsReady && tasksReady && familyReady
        ? AppShell(onLogOut: onLogOut)
        : const _Splash();
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: DarnaColors.ivory,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DarnaLogo(key: ValueKey('splash-logo'), size: 96),
            SizedBox(height: 28),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                color: DarnaColors.primary,
                strokeWidth: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The language server messages use: the saved one, else the phone's,
/// else English (as the app itself chooses).
String pushLanguage(String? saved) {
  final code =
      saved ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return supportedAppLocales.any((l) => l.languageCode == code) ? code : 'en';
}
