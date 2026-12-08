import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/core/widgets/widgets.dart';

/// Profile screen (`09 — Profile & Settings / 18 Profile`).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.onSettings,
    this.onOpenFamilySpace,
    this.onTabSelected,
    this.onHelp,
  });

  final VoidCallback? onSettings;
  final VoidCallback? onOpenFamilySpace;
  final ValueChanged<DarnaNavTab>? onTabSelected;
  final VoidCallback? onHelp;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  DarnaNavTab _tab = DarnaNavTab.profile;

  Future<void> _editProfile(FamilyState familyState) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DarnaColors.ivory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditProfileSheet(familyState: familyState),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Profile saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final familyState = context.watch<FamilyCubit>().state;
    final me = familyState.me;
    return Scaffold(
      backgroundColor: DarnaColors.ivory,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeroHeader(member: me, onSettings: widget.onSettings),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFC7E4DB), Colors.white],
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ProfileIdentityCard(
                        member: me,
                        onEdit: () => _editProfile(familyState),
                      ),
                      const SizedBox(height: 12),
                      _HouseholdCard(
                        familyState: familyState,
                        onOpenFamilySpace: widget.onOpenFamilySpace,
                      ),
                      const SizedBox(height: 12),
                      _ProfileRoutes(
                        onSettings: widget.onSettings,
                        onHelp: widget.onHelp,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Darna · Your home, better managed.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFFA0A8A2),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
            DarnaBottomNavBar(
              selectedTab: _tab,
              onTabSelected: (t) {
                setState(() => _tab = t);
                widget.onTabSelected?.call(t);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.member, this.onSettings});

  final Member member;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF0F4D46), Color(0xFF23B3A3)],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PROFILE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: DarnaColors.mutedGold,
                          height: 1.5,
                          letterSpacing: 1.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Your corner of home',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: DarnaColors.ivory,
                          height: 1.18,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onSettings,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E6F63),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      'assets/icons/settings_white.svg',
                      width: 20,
                      height: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: DarnaColors.mutedGold, width: 2),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      member.avatarAsset,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        member.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: DarnaColors.ivory,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E6F63),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/clock_3.svg',
                              width: 12,
                              height: 12,
                              colorFilter: const ColorFilter.mode(
                                DarnaColors.mutedGold,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              member.roleLabel,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: DarnaColors.mutedGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileIdentityCard extends StatelessWidget {
  const _ProfileIdentityCard({required this.member, required this.onEdit});

  final Member member;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DarnaColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DarnaColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260F4D46),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 2,
            width: double.infinity,
            decoration: BoxDecoration(
              color: DarnaColors.mutedGold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          _DetailRow(label: 'Email', value: member.email),
          const _Divider(),
          _DetailRow(
            label: 'Phone',
            value: member.phone.isEmpty ? 'Not added' : member.phone,
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onEdit,
            child: Container(
              height: 46,
              width: double.infinity,
              decoration: BoxDecoration(
                color: DarnaColors.ivory,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: DarnaColors.sageTint),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x260F4D46),
                    blurRadius: 7,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/pencil.svg',
                    width: 16,
                    height: 16,
                    colorFilter: const ColorFilter.mode(
                      DarnaColors.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Edit Profile',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: DarnaColors.primary,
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
}

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.familyState});

  final FamilyState familyState;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final _name = TextEditingController(text: widget.familyState.me.name);
  late final _email = TextEditingController(text: widget.familyState.me.email);
  late final _phone = TextEditingController(text: widget.familyState.me.phone);
  String? _nameError;
  String? _emailError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final familyState = widget.familyState;
    final name = _name.text.trim();
    final email = _email.text.trim().toLowerCase();
    setState(() {
      _nameError = name.isEmpty ? 'Enter your name.' : null;
      _emailError = !_emailPattern.hasMatch(email)
          ? 'Enter a valid email address.'
          : email != familyState.me.email.toLowerCase() &&
                  familyState.hasMemberWithEmail(email)
              ? 'This email belongs to another member.'
              : null;
    });
    if (_nameError != null || _emailError != null) return;
    await context
        .read<FamilyCubit>()
        .updateProfile(name: name, email: email, phone: _phone.text);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit profile',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: DarnaColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            DarnaTextField(
              key: const ValueKey('profile-name'),
              label: 'Full name',
              controller: _name,
              errorText: _nameError,
            ),
            const SizedBox(height: 12),
            DarnaTextField(
              key: const ValueKey('profile-email'),
              label: 'Email',
              controller: _email,
              errorText: _emailError,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            DarnaTextField(
              key: const ValueKey('profile-phone'),
              label: 'Phone · optional',
              hintText: '+213 …',
              controller: _phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            DarnaPrimaryButton(label: 'Save', onPressed: _save),
            const SizedBox(height: 10),
            DarnaSecondaryButton(
              label: 'Cancel',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: DarnaColors.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: DarnaColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      width: double.infinity,
      color: DarnaColors.border,
      margin: const EdgeInsets.symmetric(vertical: 8),
    );
  }
}

class _HouseholdCard extends StatelessWidget {
  const _HouseholdCard({required this.familyState, this.onOpenFamilySpace});

  final FamilyState familyState;
  final VoidCallback? onOpenFamilySpace;

  String get _peopleLine {
    final names = familyState.activeMembers.map((m) => m.firstName).toList();
    final count = names.length;
    final who = switch (count) {
      1 => names.first,
      2 => '${names[0]} and ${names[1]}',
      _ => '${names.sublist(0, count - 1).join(', ')} and ${names.last}',
    };
    return '$who · $count ${count == 1 ? 'person' : 'people'} sharing the everyday.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DarnaColors.sageTint,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260F4D46),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  familyState.householdName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                    height: 1.4,
                  ),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: DarnaColors.primary, width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(familyState.me.avatarAsset, fit: BoxFit.cover),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _peopleLine,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: DarnaColors.primary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onOpenFamilySpace,
            child: Container(
              height: 46,
              width: double.infinity,
              decoration: BoxDecoration(
                color: DarnaColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: DarnaColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/users_round.svg',
                    width: 16,
                    height: 16,
                    colorFilter: const ColorFilter.mode(
                      DarnaColors.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Open Family Space',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: DarnaColors.primary,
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
}

class _ProfileRoutes extends StatelessWidget {
  const _ProfileRoutes({this.onSettings, this.onHelp});

  final VoidCallback? onSettings;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Make Darna yours',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: DarnaColors.textPrimary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        _RouteRow(
          icon: 'assets/icons/settings_icon.svg',
          iconBg: DarnaColors.sageTint,
          title: 'Settings',
          subtitle: 'Reminders, currency, language and account',
          onTap: onSettings,
          showDivider: true,
        ),
        _RouteRow(
          icon: 'assets/icons/help_circle.svg',
          iconBg: DarnaColors.sageTint,
          title: 'Help & support',
          subtitle: 'A little guidance when you need it',
          onTap: onHelp,
          showDivider: false,
        ),
      ],
    );
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.showDivider = true,
  });

  final String icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: DarnaColors.border))
            : null,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(icon, width: 18, height: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: DarnaColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: DarnaColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              SvgPicture.asset(
                'assets/icons/chevron_right.svg',
                width: 16,
                height: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
