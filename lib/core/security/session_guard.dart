import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../widgets/oki_feedback.dart';

/// Ends the staff session after a period of inactivity (30 minutes by
/// default), as required for internal support tools. Inactivity is measured by
/// wall-clock time, so time spent with the app in the background also counts:
/// returning after hours requires signing in again instead of restarting the
/// countdown.
class IdleSessionGuard extends ConsumerStatefulWidget {
  const IdleSessionGuard({
    super.key,
    required this.child,
    this.timeout = const Duration(minutes: 30),
  });

  final Widget child;
  final Duration timeout;

  @override
  ConsumerState<IdleSessionGuard> createState() => _IdleSessionGuardState();
}

class _IdleSessionGuardState extends ConsumerState<IdleSessionGuard>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _loggingOut = false;
  DateTime _lastActivity = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _markActivity();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Свернутое время тоже считается неактивностью.
      _schedule();
    } else {
      _timer?.cancel();
    }
  }

  void _markActivity() {
    _lastActivity = DateTime.now();
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (!mounted) return;
    final signedIn = ref.read(authControllerProvider).value != null;
    if (!signedIn) return;
    final elapsed = DateTime.now().difference(_lastActivity);
    final remaining = widget.timeout - elapsed;
    if (remaining <= Duration.zero) {
      unawaited(_expire());
      return;
    }
    _timer = Timer(remaining, _expire);
  }

  Future<void> _expire() async {
    if (_loggingOut) return;
    _loggingOut = true;
    await ref.read(authControllerProvider.notifier).signOut();
    if (mounted) {
      try {
        showOkiToast(context, 'Сессия завершена из-за неактивности');
      } catch (_) {
        // No ScaffoldMessenger in this context: the logout itself is what
        // matters, the user lands on the login screen.
      }
    }
    _loggingOut = false;
  }

  @override
  Widget build(BuildContext context) {
    // Keep the inactivity timer in sync with sign-in/sign-out.
    ref.listen(authControllerProvider, (previous, next) {
      if (next.value != null) {
        _markActivity();
      } else {
        _timer?.cancel();
      }
    });
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _markActivity(),
      child: widget.child,
    );
  }
}
