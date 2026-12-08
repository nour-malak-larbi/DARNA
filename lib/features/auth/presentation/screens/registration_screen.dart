import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/core/widgets/widgets.dart';

/// Registration screen (`03 — Authentication / 03 Registration`).
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
    super.key,
    required this.onBack,
    required this.onLoginTap,
    required this.onCreateAccount,
    this.isLoading = false,
    this.errorMessage,
  });

  final VoidCallback onBack;
  final VoidCallback onLoginTap;
  final void Function(String fullName, String email, String password)
      onCreateAccount;

  /// While the account is created: spinner on the button, taps ignored.
  final bool isLoading;

  /// Why creating the account failed (already translated).
  final String? errorMessage;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    final l10n = context.l10n;

    setState(() {
      _nameError = name.isEmpty ? l10n.validationFullName : null;
      _emailError = email.isEmpty ? l10n.validationEmailOrPhone : null;
      _passwordError = password.length < 8
          ? l10n.validationPasswordRule
          : null;
      _confirmError =
          confirm != password ? l10n.validationPasswordsMismatch : null;
    });

    if (_nameError == null &&
        _emailError == null &&
        _passwordError == null &&
        _confirmError == null) {
      widget.onCreateAccount(name, email, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: DarnaColors.ivory,
      body: Column(
        children: [
          // Sage hero header
          Container(
            width: double.infinity,
            height: 260,
            color: DarnaColors.sageTint,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                PositionedDirectional(
                  end: -20,
                  top: 60,
                  width: 240,
                  height: 220,
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Color(0x55D4AF37),
                          Color(0x00DCE7D8),
                        ],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 12,
                  top: 44,
                  width: 210,
                  height: 210,
                  child: Image.asset(
                    'assets/images/auth_register_3d.png',
                    fit: BoxFit.contain,
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: widget.onBack,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(end: 12),
                                child: MirrorInRtl(child: SvgPicture.asset(
                                  'assets/icons/arrow_left_dark.svg',
                                  width: 22,
                                  height: 22,
                                )),
                              ),
                            ),
                            Text(
                              l10n.registerEyebrow,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    fontSize: 11,
                                    letterSpacing: 1,
                                    color: DarnaColors.primary,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.registerTitle,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: DarnaColors.primary,
                                height: 1.25,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable form body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 20, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.registerSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          color: const Color(0xFF5A6B61),
                          height: 1.6,
                        ),
                  ),
                  const SizedBox(height: 16),
                  DarnaTextField(
                    label: l10n.registerFullName,
                    hintText: 'Maya Hassan',
                    controller: _nameController,
                    errorText: _nameError,
                  ),
                  const SizedBox(height: 14),
                  DarnaTextField(
                    label: l10n.authEmailOrPhone,
                    hintText: 'maya.hassan@example.com',
                    controller: _emailController,
                    errorText: _emailError,
                    suffixIconPath: 'assets/icons/mail.svg',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  DarnaTextField(
                    label: l10n.authPassword,
                    hintText: '••••••••••••',
                    controller: _passwordController,
                    errorText: _passwordError,
                    isPassword: true,
                  ),
                  if (_passwordError == null) ...[
                    const SizedBox(height: 6),
                    Text(
                      l10n.validationPasswordRule,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: DarnaColors.textPrimary,
                          ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  DarnaTextField(
                    label: l10n.registerConfirmPassword,
                    hintText: '••••••••••••',
                    controller: _confirmController,
                    errorText: _confirmError,
                    isPassword: true,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.registerTerms,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: DarnaColors.textPrimary,
                          height: 1.6,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: widget.onLoginTap,
                      child: Text(
                        l10n.registerLoginLink,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: DarnaColors.primary,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (widget.errorMessage != null) ...[
                    DarnaAlertBanner(
                      key: const ValueKey('auth-error'),
                      type: DarnaAlertType.error,
                      title: widget.errorMessage!,
                    ),
                    const SizedBox(height: 12),
                  ],
                  DarnaPrimaryButton(
                    label: l10n.registerCreateAccount,
                    isLoading: widget.isLoading,
                    onPressed: widget.isLoading ? null : _submit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
