import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Join a household with an invite code (needs an online account).
class JoinHouseholdScreen extends StatefulWidget {
  const JoinHouseholdScreen({super.key, this.onBack, this.onJoined});

  final VoidCallback? onBack;

  /// Called with the household's name after joining.
  final ValueChanged<String>? onJoined;

  @override
  State<JoinHouseholdScreen> createState() => _JoinHouseholdScreenState();
}

class _JoinHouseholdScreenState extends State<JoinHouseholdScreen> {
  final _code = TextEditingController();
  String? _codeError;
  String? _joinError;
  bool _joining = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final l10n = context.l10n;
    final code = _code.text.trim();
    setState(() {
      _codeError = code.isEmpty ? l10n.joinValidation : null;
      _joinError = null;
    });
    if (_codeError != null || _joining) return;
    setState(() => _joining = true);
    try {
      final household = await context.read<FamilyCubit>().joinHousehold(code);
      if (!mounted) return;
      widget.onJoined?.call(household);
    } catch (e) {
      if (!mounted) return;
      setState(() => _joinError = l10n.errorOf(e));
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: DarnaColors.ivory,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: widget.onBack,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: MirrorInRtl(
                    child: SvgPicture.asset(
                      'assets/icons/arrow_left_dark.svg',
                      width: 22,
                      height: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.joinTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: DarnaColors.primary,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.joinIntro,
                style: const TextStyle(
                  fontSize: 14,
                  color: DarnaColors.textPrimary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              DarnaTextField(
                key: const ValueKey('join-code'),
                label: l10n.joinCodeLabel,
                hintText: 'DARNA-XXXXXX',
                controller: _code,
                errorText: _codeError,
              ),
              const SizedBox(height: 18),
              if (_joinError != null) ...[
                DarnaAlertBanner(
                  key: const ValueKey('join-error'),
                  type: DarnaAlertType.error,
                  title: _joinError!,
                ),
                const SizedBox(height: 12),
              ],
              DarnaPrimaryButton(
                label: l10n.joinButton,
                isLoading: _joining,
                onPressed: _joining ? null : _join,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
