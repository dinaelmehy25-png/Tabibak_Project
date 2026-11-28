import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/status_badge.dart';
import 'doctor_navigation.dart';
import '../../../core/widgets/custom_button.dart';
class ClinicAssistantsScreen extends StatefulWidget {
  const ClinicAssistantsScreen({super.key});

  @override
  State<ClinicAssistantsScreen> createState() => _ClinicAssistantsScreenState();
}

class _ClinicAssistantsScreenState extends State<ClinicAssistantsScreen> {
  static const int _inviteTtl = 24 * 60 * 60;

  String _inviteCode = 'SHIFAA-8921-MNF';
  int _secondsLeft = _inviteTtl - 18;
  Timer? _countdownTimer;
  final List<_Assistant> _assistants = [
    _Assistant(
      id: 1,
      name: 'سارة محمود أحمد',
      since: '15 أغسطس 2026',
      presence: 'نشط الآن',
      permissions: const ['إدارة الطابور', 'الحجز اليدوي', 'تأكيد الطلبات'],
    ),
    _Assistant(
      id: 2,
      name: 'نورهان عادل فتحي',
      since: '2 سبتمبر 2026',
      presence: 'آخر ظهور منذ ساعتين',
      permissions: const ['إدارة الطابور', 'الحجز اليدوي'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _secondsLeft <= 0) return;
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    String two(int value) => value.toString().padLeft(2, '0');
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    return '${two(hours)}:${two(minutes)}:${two(secs)}';
  }

  String _makeInviteCode() {
    final number = 1000 + Random().nextInt(9000);
    return 'SHIFAA-$number-MNF';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    return parts.first.substring(0, 1) +
        (parts.length > 1 ? parts[1].substring(0, 1) : '');
  }

  void _showMessage(String message) {
    AppToast.show(context, message);
  }

  Future<void> _copyInviteCode() async {
    await Clipboard.setData(ClipboardData(text: _inviteCode));
    if (mounted) _showMessage('تم نسخ رمز الدعوة');
  }

  void _regenerateCode() {
    setState(() {
      _inviteCode = _makeInviteCode();
      _secondsLeft = _inviteTtl;
    });
    _showMessage('تم توليد رمز جديد، والرمز السابق لم يعد صالحاً');
  }

  void _toggleAssistant(_Assistant assistant) {
    setState(() => assistant.enabled = !assistant.enabled);
    _showMessage(
      assistant.enabled
          ? 'تم تفعيل صلاحيات ${assistant.name}'
          : 'تم إيقاف صلاحيات ${assistant.name}',
    );
  }

  void _revokeAssistant(_Assistant assistant) {
    setState(() => _assistants.removeWhere((item) => item.id == assistant.id));
    _showMessage('تم سحب وصول ${assistant.name}');
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: const DoctorBottomNav(currentIndex: 2),
        body: Stack(
          children: [
            const AppBackground(child: SizedBox.expand()),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 32),
                    children: [
                      _buildHeader(),
                      _buildInviteCard(),
                      _buildAssistantsSection(),
                      _buildSecurityNotice(),
                    ],
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoundIconButton(
            icon: Icons.arrow_forward_rounded,
            tooltip: 'رجوع',
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                _showMessage('لا توجد شاشة سابقة');
              }
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إدارة مساعدي العيادة',
                  style: AppTextStyles.h2.copyWith(
                    color: AppColors.primary,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'ربط وإدارة حسابات المساعدين المصرح لهم ببرج الأطباء',
                  style: AppTextStyles.bodySecondary.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInviteCard() {
    final isExpiringSoon = _secondsLeft < 3600;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [AppColors.headerGradientStart, AppColors.headerGradientEnd],
          ),
          borderRadius: BorderRadius.circular(AppTheme.radius),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowTeal,
              blurRadius: 14,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '🔑 رمز دعوة مساعد جديد (Clinic Code)',
              style: AppTextStyles.h3.copyWith(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.20),
                border: Border.all(
                  color: Colors.white.withOpacity(.55),
                  width: 1.5,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Column(
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: SelectableText(
                      _inviteCode,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isExpiringSoon
                          ? Colors.white
                          : Colors.white.withOpacity(.16),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      '⏳ ينتهي الرمز خلال 24 ساعة',
                      style: AppTextStyles.caption.copyWith(
                        color: isExpiringSoon
                            ? AppColors.accent
                            : Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      text: 'المتبقي ',
                      children: [
                        TextSpan(
                          text: _formatDuration(_secondsLeft),
                          style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white.withOpacity(.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final stackButtons = constraints.maxWidth < 360;
                final copyButton = _HeroButton(
                  label: '📋 نسخ الرمز',
                  foreground: AppColors.primary,
                  background: Colors.white,
                  onPressed: _copyInviteCode,
                );
              
                if (stackButtons) {
                  return Column(
                    children: [
                      copyButton,
                      const SizedBox(height: 8),
                  
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: copyButton),
               
                    
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _regenerateCode,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text('إعادة توليد رمز جديد'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(44),
                side: BorderSide(color: Colors.white.withOpacity(.65)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: AppTextStyles.body.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'الرمز القديم يتوقف عن العمل فور توليد رمز جديد.',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: Colors.white.withOpacity(.82),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssistantsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'المساعدون المرتبطون حالياً (${_assistants.length})',
            style: AppTextStyles.h3.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 12),
          if (_assistants.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: AppColors.fieldBorder,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.handshake_outlined,
                    size: 34,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'لا يوجد مساعدون مرتبطون',
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'شارك رمز الدعوة بالأعلى ليربط المساعد حسابه بعيادتك.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySecondary,
                  ),
                ],
              ),
            )
          else
            ..._assistants.map(
              (assistant) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AssistantCard(
                  assistant: assistant,
                  initials: _initials(assistant.name),
                  onToggle: () => _toggleAssistant(assistant),
                  onRevoke: () => _revokeAssistant(assistant),
                  onCancelRevoke: () => setState(
                    () => assistant.confirmingRevoke = false,
                  ),
                  onAskRevoke: () => setState(
                    () => assistant.confirmingRevoke = true,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSecurityNotice() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          border: Border.all(color: AppColors.badgeBorder),
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملاحظة أمنية',
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.accent,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'إدخال رمز الدعوة يمنح المساعد صلاحية الوصول لإدارة طابور الانتظار والحجوزات فقط، ولا يمكنه الاطلاع على الروشتات أو السجلات الطبية الخاصة بالمرضى.',
                    style: AppTextStyles.bodySecondary.copyWith(
                      color: AppColors.accent,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Assistant {
  _Assistant({
    required this.id,
    required this.name,
    required this.since,
    required this.presence,
    required this.permissions,
  });

  final int id;
  final String name;
  final String since;
  final String presence;
  final List<String> permissions;
  bool enabled = true;
  bool confirmingRevoke = false;
}

class _AssistantCard extends StatelessWidget {
  const _AssistantCard({
    required this.assistant,
    required this.initials,
    required this.onToggle,
    required this.onRevoke,
    required this.onCancelRevoke,
    required this.onAskRevoke,
  });

  final _Assistant assistant;
  final String initials;
  final VoidCallback onToggle;
  final VoidCallback onRevoke;
  final VoidCallback onCancelRevoke;
  final VoidCallback onAskRevoke;

  @override
  Widget build(BuildContext context) {
    final disabled = !assistant.enabled;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.fieldBorder),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowInk,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(
                size: 48,
                initials: initials,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          assistant.name,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        StatusBadge(
                          disabled ? 'موقوف مؤقتاً' : assistant.presence,
                          tone: disabled ? BadgeTone.muted : BadgeTone.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'مرتبط منذ ${assistant.since}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: assistant.permissions.map((permission) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: disabled ? Colors.transparent : AppColors.primarySoft,
                  border: Border.all(color: AppColors.primary),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  permission,
                  style: AppTextStyles.caption.copyWith(
                    color: disabled
                        ? AppColors.textDisabled
                        : AppColors.primary,
                    fontWeight: FontWeight.w600,
                    decoration:
                        disabled ? TextDecoration.lineThrough : null,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تفعيل / إيقاف الصلاحيات',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      disabled
                          ? 'الوصول موقوف حتى تعيد التفعيل'
                          : 'المساعد يستطيع العمل الآن',
                      style: AppTextStyles.caption.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              Switch(
                value: assistant.enabled,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.primary,
                activeTrackColor: AppColors.primarySoft,
                inactiveThumbColor: AppColors.textDisabled,
                inactiveTrackColor: AppColors.offBackground,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (assistant.confirmingRevoke)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'سيتم سحب وصول ${assistant.name} فوراً، ولن يعود إلا برمز دعوة جديد.',
                    style: AppTextStyles.bodySecondary.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          label: 'تأكيد السحب',
                          onPressed: onRevoke,
                          variant: ButtonVariant.danger,
                          height: 42,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onCancelRevoke,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(42),
                            side: const BorderSide(
                              color: AppColors.fieldBorder,
                            ),
                          ),
                          child: const Text('تراجع'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            OutlinedButton.icon(
              onPressed: onAskRevoke,
              icon: const Icon(Icons.link_off_rounded, size: 18),
              label: const Text('إلغاء الربط / سحب الوصول'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                minimumSize: const Size.fromHeight(44),
                side: const BorderSide(color: AppColors.error, width: 1.2),
                textStyle: AppTextStyles.body.copyWith(
                  color: AppColors.error,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.label,
    required this.foreground,
    required this.background,
    required this.onPressed,
  });

  final String label;
  final Color foreground;
  final Color background;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: AppTextStyles.body.copyWith(
            color: foreground,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label),
        ),
      ),
    );
  }
}
