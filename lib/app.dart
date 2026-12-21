import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'core/security/session_guard.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';

class OkiSupportApp extends ConsumerWidget {
  const OkiSupportApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeControllerProvider);
    return MaterialApp.router(
      title: 'OkiOk Support',
      debugShowCheckedModeBanner: false,
      theme: buildOkiTheme(Brightness.light),
      darkTheme: buildOkiTheme(Brightness.dark),
      themeMode: themeMode,
      routerConfig: router,
      // The guard lives below MaterialApp so it can show a snackbar and wrap
      // every routed screen with the inactivity listener.
      builder: (context, child) => IdleSessionGuard(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
