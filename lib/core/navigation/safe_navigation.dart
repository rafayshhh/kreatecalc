import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Safe back-navigation helpers that gracefully handle deep links, Web URLs,
/// and isolated widget trees where no back stack or [GoRouter] is present.
extension SafeNavigationExtension on BuildContext {
  /// Pops the current route if possible, or redirects to [fallback].
  void safePop({String fallback = '/tools'}) {
    final router = GoRouter.maybeOf(this);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(fallback);
      }
      return;
    }

    final navigator = Navigator.maybeOf(this);
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    }
  }

  /// Derives the default fallback destination for the current URI or route.
  void safeBackFromUri() {
    final router = GoRouter.maybeOf(this);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
        return;
      }
      final path = router.routerDelegate.currentConfiguration.uri.path;
      if (path.startsWith('/tools/category/')) {
        router.go('/tools');
      } else if (path.startsWith('/tools/')) {
        router.go('/tools');
      } else if (path.startsWith('/settings/')) {
        router.go('/settings');
      } else {
        router.go('/');
      }
      return;
    }

    final navigator = Navigator.maybeOf(this);
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    }
  }
}
