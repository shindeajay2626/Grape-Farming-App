import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/localization/app_language.dart';
import 'core/localization/app_localizations.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/dashboard_screen.dart';

class GrapeFarmingApp extends StatelessWidget {
  const GrapeFarmingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final Map<String, WidgetBuilder> appRoutes =
    Map<String, WidgetBuilder>.from(AppRoutes.routes);

    // "/" route is handled by the authentication gate below.
    // It must not also be present in MaterialApp.routes when
    // home is specified.
    appRoutes.remove(AppRoutes.dashboard);

    return AnimatedBuilder(
      animation: AppLanguage.instance,
      builder: (
          BuildContext context,
          Widget? child,
          ) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,

          locale: AppLanguage.instance.locale,

          supportedLocales:
          AppLocalizations.supportedLocales,

          localizationsDelegates:
          AppLocalizations.localizationsDelegates,

          routes: appRoutes,

          onGenerateRoute: (RouteSettings settings) {
            // Handle "/" separately because it is removed from
            // the routes table.
            if (settings.name == AppRoutes.dashboard) {
              return MaterialPageRoute(
                builder: (context) =>
                const DashboardScreen(),
                settings: settings,
              );
            }

            return AppRoutes.onGenerateRoute(settings);
          },

          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (
                BuildContext context,
                AsyncSnapshot<User?> snapshot,
                ) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasData) {
                return const DashboardScreen();
              }

              return const LoginScreen();
            },
          ),
        );
      },
    );
  }
}