import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/family/data/models/member.dart';

/// Invite Member screen (`06 — Family Space / Invite Member`).
class InviteMemberScreen extends StatefulWidget {
  const InviteMemberScreen({
    super.key,
    this.onBack,
    this.onDone,
    this.onShare,
  });

  final VoidCallback? onBack;

  /// "Back to Family Space" after the invitation is created.
  final VoidCallback? onDone;

  /// "Share code": opens the phone's share sheet (WhatsApp, SMS, email…)
  /// with this subject and ready-made message holding the code. Without
  /// it, only "Copy code" is shown.
  final void Function(String subject, String message)? onShare;

  @override
  State<InviteMemberScreen> createState() => _InviteMemberScreenState();
}

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class _InviteMemberScreenState extends State<InviteMemberScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  MemberRole _role = MemberRole.member;
  String? _nameError;
  String? _emailError;
  Member? _sent;
  bool _sending = false;

  /// Why the invitation could not be created (e.g. no connection).
  String? _sendError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final familyState = context.read<FamilyCubit>().state;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final l10n = context.l10n;
    setState(() {
      _nameError = name.isEmpty ? l10n.validationName : null;
      _emailError = !_emailPattern.hasMatch(email)
          ? l10n.validationEmail
          : familyState.hasMemberWithEmail(email)
              ? l10n.validationAlreadyMember
              : null;
    });
    if (_nameError != null || _emailError != null || _sending) return;
    setState(() {
      _sending = true;
      _sendError = null;
    });
    try {
      final member = await context
          .read<FamilyCubit>()
          .inviteMember(name: name, email: email, role: _role);
      if (!mounted) return;
      setState(() => _sent = member);
    } catch (e) {
      if (!mounted) return;
      setState(() => _sendError = l10n.errorOf(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final familyState = context.watch<FamilyCubit>().state;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F4D46), Color(0xFFC7E4DB), Colors.white],
            stops: [0.0, 0.32, 0.6],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHero(familyState),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.inviteIntro,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: DarnaColors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_sent == null) ...[
                        _field(
                          context.l10n.inviteName,
                          _nameController,
                          fieldKey: 'invite-name',
                          errorText: _nameError,
                        ),
                        const SizedBox(height: 14),
                        _field(
                          context.l10n.forgotEmailLabel,
                          _emailController,
                          fieldKey: 'invite-email',
                          errorText: _emailError,
                          suffixIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 14),
                        _roleField(),
                        const SizedBox(height: 14),
                        _whatTheySeeAlert(),
                        const SizedBox(height: 16),
                        if (_sendError != null) ...[
                          DarnaAlertBanner(
                            key: const ValueKey('invite-error'),
                            type: DarnaAlertType.error,
                            title: _sendError!,
                          ),
                          const SizedBox(height: 12),
                        ],
                        _primaryButton(context.l10n.inviteSend, _send),
                      ] else ...[
                        _InvitationSentCard(member: _sent!),
                        const SizedBox(height: 12),
                        _shareButtons(_sent!, familyState.householdName),
                        const SizedBox(height: 16),
                        _primaryButton(context.l10n.inviteBackToFamily, widget.onDone),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Share code" and "Copy code" for the new invitation.
  Widget _shareButtons(Member member, String household) {
    final l10n = context.l10n;
    final code = member.inviteCode ?? '';
    final onShare = widget.onShare;
    final copy = OutlinedButton.icon(
      key: const ValueKey('invite-copy'),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        await Clipboard.setData(ClipboardData(text: code));
        messenger.showSnackBar(
            SnackBar(content: Text(l10n.messageInviteCopied)));
      },
      icon: const Icon(Icons.copy_rounded, size: 18),
      label: Text(l10n.inviteCopyButton),
      style: OutlinedButton.styleFrom(
        foregroundColor: DarnaColors.primary,
        side: const BorderSide(color: DarnaColors.primary),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
    if (onShare == null) return copy;
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            key: const ValueKey('invite-share'),
            onPressed: () => onShare(
              l10n.inviteShareSubject,
              l10n.inviteShareMessage(member.firstName, household, code),
            ),
            icon: const Icon(Icons.share_rounded, size: 18),
            label: Text(l10n.inviteShareButton),
            style: FilledButton.styleFrom(
              backgroundColor: DarnaColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: copy),
      ],
    );
  }

  Widget _buildHero(FamilyState familyState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: widget.onBack,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 30,
                  height: 36,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: MirrorInRtl(child: SvgPicture.asset(
                      'assets/icons/arrow_left_white.svg',
                      width: 22,
                      height: 22,
                    )),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  context.l10n.inviteTo(familyState.householdName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFA8C5B8),
                    height: 1.5,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            context.l10n.inviteTitle,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: DarnaColors.ivory,
              height: 1.13,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              height: 110,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0F4D46), Color(0xFF2E6F63)],
                ),
              ),
              child: Stack(
                children: [
                  PositionedDirectional(
                    start: -40,
                    top: -60,
                    child: Container(
                      width: 260,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DarnaColors.mutedGold.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: 0,
                    child: Container(height: 2, color: DarnaColors.mutedGold),
                  ),
                  Align(
                    alignment: AlignmentDirectional.bottomEnd,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 24, bottom: 14),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/home/member_avatar.png',
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: DarnaColors.textPrimary,
        height: 1.5,
      ),
    );
  }

  static const _inputStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: DarnaColors.textPrimary,
    height: 1.5,
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    String? fieldKey,
    String? errorText,
    IconData? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: errorText != null
                  ? DarnaColors.errorForeground
                  : DarnaColors.border,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            key: fieldKey == null ? null : ValueKey(fieldKey),
            controller: controller,
            keyboardType: keyboardType,
            style: _inputStyle,
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              suffixIcon: suffixIcon == null
                  ? null
                  : Icon(suffixIcon, size: 18, color: DarnaColors.textSecondary),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: DarnaColors.errorForeground,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }

  Widget _roleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context.l10n.inviteRole),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: DarnaColors.border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<MemberRole>(
              key: const ValueKey('invite-role'),
              value: _role,
              isExpanded: true,
              isDense: true,
              style: _inputStyle,
              items: [
                DropdownMenuItem(
                  value: MemberRole.member,
                  child: Text(context.l10n.inviteRoleMember),
                ),
                DropdownMenuItem(
                  value: MemberRole.admin,
                  child: Text(context.l10n.inviteRoleAdmin),
                ),
              ],
              onChanged: (r) => setState(() => _role = r!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _whatTheySeeAlert() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Color(0xFFEAF0F4),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 20, color: Color(0xFF345A71)),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.inviteWhatTheySee,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF345A71),
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  context.l10n.inviteWhatTheySeeBody,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: DarnaColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton(String label, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A6358), Color(0xFF0F4D46)],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x330F4D46),
              blurRadius: 7,
              offset: Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _InvitationSentCard extends StatelessWidget {
  const _InvitationSentCard({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context) {
    const secondary = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: DarnaColors.textSecondary,
      height: 1.5,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DarnaColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F09351B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: const BoxDecoration(
              color: Color(0xFFEAF2EA),
              borderRadius: BorderRadius.all(Radius.circular(6)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check, size: 12, color: Color(0xFF245D40)),
                SizedBox(width: 4),
                Text(
                  context.l10n.inviteSent,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF245D40),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFDCE7D8),
                child: Icon(Icons.person, size: 18, color: Color(0xFF254C3B)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: DarnaColors.textPrimary,
                        height: 1.4,
                      ),
                    ),
                    Text(context.l10n.invitePendingAcceptance, style: secondary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: DarnaColors.ivory,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: DarnaColors.mutedGold.withValues(alpha: 0.5)),
            ),
            child: Text(
              context.l10n.inviteShareCode(member.inviteCode ?? ''),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: DarnaColors.primary,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.invitePlaceAtHome(member.firstName),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: DarnaColors.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.inviteSentBody(member.firstName),
            style: secondary,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: Text(context.l10n.inviteStatus, style: secondary)),
              Text(
                context.l10n.invitePendingAcceptance,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: DarnaColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
