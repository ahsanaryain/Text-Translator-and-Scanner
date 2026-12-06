import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../../widgets/auth_page_shell.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    required this.authService,
    required this.user,
    super.key,
  });

  final AuthService authService;
  final AppUser user;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _isChecking = false;
  bool _isSending = false;
  bool _isSigningOut = false;
  String? _feedback;
  String? _error;

  Future<void> _checkVerification() async {
    if (_isChecking) {
      return;
    }

    setState(() {
      _isChecking = true;
      _feedback = null;
      _error = null;
    });

    try {
      final isVerified = await widget.authService.reloadCurrentUser();
      if (!mounted) {
        return;
      }

      setState(() {
        _feedback = isVerified
            ? 'Email verified. Opening your account…'
            : 'It is not verified yet. Open the email link, then try again.';
      });
    } on AuthFailure catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError(
        'The account status could not be refreshed. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  Future<void> _resendVerificationEmail() async {
    if (_isSending) {
      return;
    }

    setState(() {
      _isSending = true;
      _feedback = null;
      _error = null;
    });

    try {
      await widget.authService.sendEmailVerification();
      if (!mounted) {
        return;
      }

      setState(() {
        _feedback =
            'Verification email sent. Check your inbox and spam folder.';
      });
    } on AuthFailure catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('The verification email could not be sent. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    if (_isSigningOut) {
      return;
    }

    setState(() {
      _isSigningOut = true;
      _error = null;
    });

    try {
      await widget.authService.signOut();
    } on AuthFailure catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('Logout failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      _error = message;
      _feedback = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.user.email?.trim();
    final emailLabel = email == null || email.isEmpty
        ? 'your email address'
        : email;
    final secondaryText = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB7C8E8)
        : const Color(0xFF55708F);

    return AuthPageShell(
      title: 'Verify your email',
      subtitle: 'One quick step helps keep your account secure.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFF087BFF).withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.mark_email_read_outlined,
                color: Color(0xFF087BFF),
                size: 34,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Verify the account email address',
            textAlign: TextAlign.center,
            style: TextStyle(color: secondaryText, height: 1.5),
          ),
          const SizedBox(height: 6),
          SelectableText(
            emailLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, height: 1.5),
          ),
          const SizedBox(height: 14),
          Text(
            'Check your inbox for the verification email and choose “Verify email address”. If it has not arrived, request another below. Then return here and confirm your status.',
            textAlign: TextAlign.center,
            style: TextStyle(color: secondaryText, height: 1.55),
          ),
          if (_feedback != null) ...[
            const SizedBox(height: 16),
            Text(
              _feedback!,
              key: const ValueKey('verification-feedback'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF067647),
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              key: const ValueKey('verification-error'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFB42318),
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton.icon(
            key: const ValueKey('check-email-verification-button'),
            onPressed: _isChecking || _isSending || _isSigningOut
                ? null
                : _checkVerification,
            icon: _isChecking
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.verified_outlined),
            label: Text(_isChecking ? 'Checking…' : 'I have verified'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const ValueKey('resend-verification-button'),
            onPressed: _isSending || _isChecking || _isSigningOut
                ? null
                : _resendVerificationEmail,
            icon: _isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
            label: Text(_isSending ? 'Sending…' : 'Resend verification email'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            key: const ValueKey('verification-signout-button'),
            onPressed: _isSigningOut || _isChecking || _isSending
                ? null
                : _signOut,
            icon: const Icon(Icons.logout_rounded),
            label: Text(_isSigningOut ? 'Signing out…' : 'Sign out'),
          ),
        ],
      ),
    );
  }
}
