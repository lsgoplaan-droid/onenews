import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with WidgetsBindingObserver {
  bool _loading = false;

  // Set to true while we are waiting for the OAuth browser to return.
  bool _oauthPending = false;

  // Listens for the deep-link callback URL from the OS.
  StreamSubscription<Uri>? _deepLinkSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _deepLinkSub?.cancel();
    super.dispose();
  }

  // ── App-lifecycle observer ───────────────────────────────────────────────
  // When the user comes back from the browser (app resumes), give
  // supabase_flutter's deep-link handler 3 s to complete the PKCE exchange.
  // If it succeeds, authStateProvider updates and the router navigates away.
  // If _deepLinkSub is still active after 3 s the user probably cancelled.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _oauthPending) {
      Future.delayed(const Duration(seconds: 3), () {
        if (!mounted) return;
        if (_oauthPending) {
          // Nothing arrived – user cancelled or deep link was missed.
          _cancelOAuth();
        }
      });
    }
  }

  // ── Deep-link handler ────────────────────────────────────────────────────
  // supabase_flutter handles the success path (?code=…) automatically.
  // BUT it only checks uri.fragment for errors, so it silently drops
  // Supabase PKCE errors that come as ?error=…&error_description=… query
  // params. We catch those here and show them to the user.
  void _onDeepLink(Uri uri) {
    if (!_oauthPending) return;
    _deepLinkSub?.cancel();
    _deepLinkSub = null;
    _oauthPending = false;

    final error = uri.queryParameters['error'];
    final errorDesc = uri.queryParameters['error_description'];

    if (error != null || errorDesc != null) {
      // Supabase returns errors as URL-encoded query params.
      final msg = (errorDesc ?? error ?? 'Authentication failed')
          .replaceAll('+', ' ')
          .replaceAll('%20', ' ');
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Sign-in failed: $msg'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 8),
        ));
      }
      return;
    }

    // Success (?code=…): supabase_flutter's own listener handles the exchange.
    // Wait briefly then force-refresh the auth provider so the router reacts.
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() => _loading = false);
      final session = Supabase.instance.client.auth.currentSession;
      if (session != null) {
        ref.invalidate(authStateProvider);
      } else {
        // Exchange may still be in progress – try one more time.
        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          ref.invalidate(authStateProvider);
        });
      }
    });
  }

  void _cancelOAuth() {
    _deepLinkSub?.cancel();
    _deepLinkSub = null;
    _oauthPending = false;
    if (mounted) setState(() => _loading = false);
  }

  // ── Sign-in helper ───────────────────────────────────────────────────────
  Future<void> _signIn(Future<void> Function() action) async {
    setState(() {
      _loading = true;
      _oauthPending = true;
    });

    // Subscribe BEFORE opening the browser so no event is missed.
    _deepLinkSub?.cancel();
    _deepLinkSub = AppLinks().uriLinkStream.listen((uri) {
      if (uri.host == 'login-callback') _onDeepLink(uri);
    });

    try {
      await action(); // Returns as soon as the browser is launched.
    } catch (e) {
      _cancelOAuth();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ));
      }
    }
    // _loading stays true while the browser is open.
    // _onDeepLink() or the lifecycle timeout resets it.
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final repo = ref.read(authRepositoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              Icon(
                Icons.newspaper_rounded,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'OneNews',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              Text(
                'Your world. Your news.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const Spacer(flex: 3),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else ...[
                _SocialButton(
                  label: 'Continue with Google',
                  icon: Icons.g_mobiledata_rounded,
                  color: const Color(0xFFDB4437),
                  onPressed: () => _signIn(repo.signInWithGoogle),
                ),
                const SizedBox(height: 12),
                _SocialButton(
                  label: 'Continue with Facebook',
                  icon: Icons.facebook_rounded,
                  color: const Color(0xFF1877F2),
                  onPressed: () => _signIn(repo.signInWithFacebook),
                ),
              ],
              const Spacer(),
              Text(
                'By signing in you agree to our Terms of Service.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
