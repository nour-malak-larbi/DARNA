import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:darna_app/core/services/notification_service.dart';
import 'package:darna_app/features/profile/logic/notifications_cubit.dart';
import 'package:darna_app/core/theme/darna_colors.dart';
import 'package:darna_app/core/utils/l10n.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/features/profile/data/models/app_settings.dart';
import 'package:darna_app/features/profile/logic/settings_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Settings screen (`09 — Profile & Settings / 19 Settings`).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.onBack,
    this.onTabSelected,
    this.onLogOut,
  });

  final VoidCallback? onBack;
  final ValueChanged<DarnaNavTab>? onTabSelected;
  final VoidCallback? onLogOut;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  DarnaNavTab _tab = DarnaNavTab.profile;

  /// Sheet result for "follow the phone's language".
  static const _phoneLanguage = 'phone';

  /// Rows for features after the MVP say so instead of doing nothing.
  void _comingSoon(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickLanguage(String? current) async {
    final l10n = context.l10n;
    final settings = context.read<SettingsCubit>();
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: DarnaColors.ivory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l10n.settingsChooseLanguage,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: DarnaColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              for (final code in [null, ...appLanguageNames.keys])
                ListTile(
                  key: ValueKey('language-${code ?? _phoneLanguage}'),
                  title: Text(code == null
                      ? l10n.settingsLanguagePhone
                      : appLanguageNames[code]!),
                  trailing: code == current
                      ? const Icon(Icons.check, color: DarnaColors.primary)
                      : null,
                  onTap: () =>
                      Navigator.of(sheetContext).pop(code ?? _phoneLanguage),
                ),
            ],
          ),
        ),
      ),
    );
    if (choice == null) return;
    await settings.setLocale(choice == _phoneLanguage ? null : choice);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final l10n = context.l10n;
    final language = settings.languageCode;
    Widget toggle(SettingsToggle t) => _Toggle(
          value: settings.isOn(t),
          onChanged: (v) => context.read<SettingsCubit>().setToggle(t, v),
        );
    return Scaffold(
      backgroundColor: DarnaColors.ivory,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 30,
                    height: 40,
                    child: GestureDetector(
                      onTap: widget.onBack,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: MirrorInRtl(child: SvgPicture.asset(
                          'assets/icons/arrow_left_dark.svg',
                          width: 22,
                          height: 22,
                        )),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsEyebrow,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2E6F63),
                            height: 1.5,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.settingsTitle,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: DarnaColors.primary,
                            height: 1.18,
                            letterSpacing: -0.9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _PushSection(),
                      const SizedBox(height: 12),
                      _Section(
                        title: l10n.settingsNudge,
                        children: [
                          _PreferenceRow(
                            title: l10n.settingsBillReminders,
                            subtitle: l10n.settingsBillRemindersSub,
                            trailing: toggle(SettingsToggle.billReminders),
                            showDivider: true,
                          ),
                          _PreferenceRow(
                            title: l10n.settingsFamilyAssignments,
                            subtitle: l10n.settingsFamilyAssignmentsSub,
                            trailing: toggle(SettingsToggle.familyAssignments),
                            showDivider: true,
                          ),
                          _PreferenceRow(
                            title: l10n.settingsTasksEvents,
                            subtitle: l10n.settingsTasksEventsSub,
                            trailing: toggle(SettingsToggle.tasksEvents),
                            showDivider: true,
                          ),
                          _PreferenceRow(
                            title: l10n.settingsWeeklySummary,
                            subtitle: l10n.settingsWeeklySummarySub,
                            trailing: toggle(SettingsToggle.weeklySummary),
                            showDivider: true,
                          ),
                          _PreferenceRow(
                            key: const ValueKey('settings-reminder-time'),
                            title: l10n.settingsReminderTime,
                            onTap: () => _comingSoon(l10n.messageRemindersComingSoon),
                            subtitle: l10n.settingsReminderTimeSub,
                            trailing: MirrorInRtl(child: SvgPicture.asset(
                              'assets/icons/chevron_right.svg',
                              width: 18,
                              height: 18,
                            )),
                            showDivider: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Section(
                        title: l10n.settingsPreferences,
                        children: [
                          _PreferenceRow(
                            title: l10n.settingsCurrency,
                            subtitle: l10n.settingsCurrencySub,
                            // DZD is the only currency: information, no arrow.
                            trailing: const SizedBox.shrink(),
                            showDivider: true,
                          ),
                          _PreferenceRow(
                            key: const ValueKey('settings-language'),
                            title: l10n.settingsLanguage,
                            subtitle: language == null
                                ? l10n.settingsLanguagePhone
                                : appLanguageNames[language] ?? language,
                            onTap: () => _pickLanguage(language),
                            trailing: MirrorInRtl(child: SvgPicture.asset(
                              'assets/icons/chevron_right.svg',
                              width: 18,
                              height: 18,
                            )),
                            showDivider: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Section(
                        title: l10n.settingsPrivacyAccount,
                        children: [
                          _PreferenceRow(
                            key: const ValueKey('settings-privacy'),
                            title: l10n.settingsPrivacyData,
                            onTap: () => _comingSoon(l10n.messageComingSoon),
                            subtitle: l10n.settingsPrivacyDataSub,
                            trailing: MirrorInRtl(child: SvgPicture.asset(
                              'assets/icons/chevron_right.svg',
                              width: 18,
                              height: 18,
                            )),
                            showDivider: true,
                          ),
                          _PreferenceRow(
                            key: const ValueKey('settings-security'),
                            title: l10n.settingsSecurity,
                            onTap: () => _comingSoon(l10n.messageComingSoon),
                            subtitle: l10n.settingsSecuritySub,
                            trailing: MirrorInRtl(child: SvgPicture.asset(
                              'assets/icons/chevron_right.svg',
                              width: 18,
                              height: 18,
                            )),
                            showDivider: true,
                          ),
                          _PreferenceRow(
                            key: const ValueKey('settings-help'),
                            title: l10n.settingsHelp,
                            onTap: () => _comingSoon(l10n.messageHelpComingSoon),
                            subtitle: l10n.settingsHelpSub,
                            trailing: MirrorInRtl(child: SvgPicture.asset(
                              'assets/icons/chevron_right.svg',
                              width: 18,
                              height: 18,
                            )),
                            showDivider: true,
                          ),
                          _PreferenceRow(
                            key: const ValueKey('settings-terms'),
                            title: l10n.settingsTerms,
                            onTap: () => _comingSoon(l10n.messageComingSoon),
                            subtitle: l10n.settingsTermsSub,
                            trailing: MirrorInRtl(child: SvgPicture.asset(
                              'assets/icons/chevron_right.svg',
                              width: 18,
                              height: 18,
                            )),
                            showDivider: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _SettingsFooter(onLogOut: widget.onLogOut),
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

/// Push notifications: permission (with Allow) and this phone's token
/// (with Copy, for sending a test message from the Firebase console).
class _PushSection extends StatelessWidget {
  const _PushSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final push = context.watch<NotificationsCubit>().state;
    final status = switch (push.permission) {
      NotificationPermission.unsupported => l10n.settingsPushUnsupported,
      NotificationPermission.notAsked => l10n.settingsPushNotAsked,
      NotificationPermission.granted => l10n.settingsPushAllowed,
      NotificationPermission.denied => l10n.settingsPushDenied,
    };
    final canAsk = push.permission == NotificationPermission.notAsked ||
        push.permission == NotificationPermission.denied;
    final token = push.token;
    return _Section(
      title: l10n.settingsPush,
      children: [
        _PreferenceRow(
          key: const ValueKey('push-permission'),
          title: l10n.settingsPushPermission,
          subtitle: status,
          trailing: canAsk
              ? _SmallButton(
                  key: const ValueKey('push-allow'),
                  label: l10n.settingsPushAllow,
                  busy: push.asking,
                  onTap: () =>
                      context.read<NotificationsCubit>().requestPermission(),
                )
              : Icon(
                  push.permission == NotificationPermission.granted
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  size: 20,
                  color: DarnaColors.textSecondary,
                ),
          showDivider: push.isSupported,
        ),
        if (push.isSupported)
          _PreferenceRow(
            key: const ValueKey('push-token'),
            title: l10n.settingsPushToken,
            subtitle: token == null
                ? l10n.settingsPushNoToken
                // Long; the start is enough to recognise it.
                : token.length > 24
                    ? '${token.substring(0, 24)}…'
                    : token,
            trailing: token == null
                ? const SizedBox.shrink()
                : _SmallButton(
                    key: const ValueKey('push-copy'),
                    label: l10n.settingsPushCopy,
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: token));
                      messenger.showSnackBar(
                          SnackBar(content: Text(l10n.messageTokenCopied)));
                    },
                  ),
            showDivider: false,
          ),
      ],
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    super.key,
    required this.label,
    required this.onTap,
    this.busy = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: busy ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: DarnaColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: busy
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 18,
              decoration: BoxDecoration(
                color: DarnaColors.mutedGold,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: DarnaColors.primary,
                  height: 1.0,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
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
              BoxShadow(
                color: Color(0x1A0F4D46),
                blurRadius: 0,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Column(
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.showDivider = true,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget trailing;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: Color(0xFFF0EDE6)))
            : null,
      ),
      child: Row(
        children: [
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
          const SizedBox(width: 12),
          trailing,
        ],
      ),
    );
    return onTap == null
        ? row
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: row,
          );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: 42,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? DarnaColors.primary : DarnaColors.disabledSurface,
          borderRadius: BorderRadius.circular(100),
        ),
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _SettingsFooter extends StatelessWidget {
  const _SettingsFooter({this.onLogOut});

  final VoidCallback? onLogOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onLogOut,
          child: Container(
            height: 50,
            width: double.infinity,
            decoration: BoxDecoration(
              color: DarnaColors.primary,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x260F4D46),
                  blurRadius: 7,
                  offset: Offset(0, 4),
                ),
                BoxShadow(
                  color: Color(0x470F4D46),
                  blurRadius: 0,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              context.l10n.settingsLogOut,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.settingsFooter,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: DarnaColors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}