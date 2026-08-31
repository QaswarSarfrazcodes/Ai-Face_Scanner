import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'routes.dart';

/// Catches `aifacescanner://login-callback/...` links (Supabase email
/// confirmation / password-reset emails) and finishes the auth flow
/// natively in the app instead of leaving the user stuck on a browser
/// page. Requires the Supabase Dashboard's Authentication -> URL
/// Configuration -> Redirect URLs to include
/// `aifacescanner://login-callback/`.
class DeepLinkHandler {
  DeepLinkHandler._();
  static final DeepLinkHandler instance = DeepLinkHandler._();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;

  Future<void> init() async {
    final initial = await _appLinks.getInitialLink();
    if (initial != null) _handle(initial);
    _sub = _appLinks.uriLinkStream.listen(_handle, onError: (_) {});
  }

  void dispose() => _sub?.cancel();

  Future<void> _handle(Uri uri) async {
    if (uri.scheme != 'aifacescanner') return;
    final type = _extractType(uri);

    try {
      await Supabase.instance.client.auth.getSessionFromUrl(uri);
    } catch (_) {
      return;
    }

    if (type == 'recovery') {
      appRouter.go('/set-new-password');
    } else if (type == 'signup') {
      await Supabase.instance.client.auth.signOut();
      appRouter.go('/login');
    }
  }

  String? _extractType(Uri uri) {
    if (uri.queryParameters.containsKey('type')) {
      return uri.queryParameters['type'];
    }
    if (uri.fragment.isEmpty) return null;
    return Uri.tryParse('?${uri.fragment}')?.queryParameters['type'];
  }
}
