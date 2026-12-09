import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/appointmemt_model_demo/appointment_model.dart';
import 'package:tabibak/features/patient/cubit/payment_cuibt_state/payment_cubit.dart';
import 'package:tabibak/features/patient/cubit/payment_cuibt_state/payment_state.dart';
import '../models/paymemt_sccess_model_demo/payment_model.dart';
import 'paymob_webview_screen.dart';
import 'package:tabibak/core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

class PaymentScreen extends StatelessWidget {
  final String selectedDate;
  final String selectedTime;
  final double consultationFee;
  final String? appointmentId;
  final AppointmentModel? appointment;

  PaymentScreen({
    Key? key,
    required this.selectedDate,
    required this.selectedTime,
    this.consultationFee = 0.0,
    this.appointmentId,
    this.appointment,
  }) : super(key: key);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  static const Color _primaryTeal = AppColors.primary;
  static const Color _darkTeal = Color(0xFF113F42);
  static const Color _softTealBg = Color(0xFFEAF5F5);
  static const Color _screenBg = Color(0xFFF4F8F8);
  static const Color _mutedText = Color(0xFF7A8B94);
  static const Color _bodyText = Color(0xFF5A6B6B);
  static const Color _errorRed = Color(0xFFC0392B);

  AppointmentModel _currentModel(PaymentInitial state) {
    return PaymentModel.buildCurrentModel(
      appointment: appointment,
      appointmentId: appointmentId,
      selectedDate: selectedDate,
      selectedTime: selectedTime,
      totalAmount: state.totalAmount,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: BlocProvider(
        create: (context) => PaymentCubit(amount: consultationFee),
        child: Scaffold(
          backgroundColor: _screenBg,
          appBar: _buildCustomAppBar(context),
          body: LayoutBuilder(
            builder: (context, constraints) {
              return BlocBuilder<PaymentCubit, PaymentState>(
                builder: (context, state) {
                  if (state is PaymentInitial) {
                    return SafeArea(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    // ممنوع تبقى سالبة (شاشة صغيرة أو كيبورد مفتوح) وإلا بيحصل assertion
                                    minHeight: (constraints.maxHeight - 100) > 0
                                        ? constraints.maxHeight - 100
                                        : 0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _buildSummaryCard(context, state),
                                      const SizedBox(height: 16),
                                      _buildPaymentMethodsList(context, state),
                                      const SizedBox(height: 16),
                                      if (state.selectedMethod == 'card') ...[
                                        _buildPaymobEmbeddedForm(
                                            context, state),
                                        const SizedBox(height: 16),
                                      ] else if (state.selectedMethod ==
                                          'wallet') ...[
                                        _buildWalletForm(),
                                        const SizedBox(height: 16),
                                      ],
                                      _buildSecurityNotice(context),
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            _buildBottomStickyBar(context, state),
                          ],
                        ),
                      ),
                    );
                  }
                  return const Center(
                    child: CircularProgressIndicator(color: _primaryTeal),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildCustomAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _softTealBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _primaryTeal, width: 1.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🔐', style: TextStyle(fontSize: 10)),
                      SizedBox(width: 3),
                      Text(
                        AppLocalizations.of(context)!.s256BitEncrypted,
                        style: TextStyle(
                          color: _primaryTeal,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            AppLocalizations.of(context)!
                                .completeSecurePaymentViaPaymob,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _primaryTeal,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                        Text('🔒', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _showCancelConfirmationDialog(context),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: _primaryTeal, width: 1.8),
                    ),
                    child: const Icon(Icons.close_rounded,
                        color: _primaryTeal, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCancelConfirmationDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Directionality(
          textDirection: Directionality.of(context),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _primaryTeal,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  AppLocalizations.of(context)!.cancelThePayment,
                  style: TextStyle(
                    color: _darkTeal,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.yourTimeWillBeHeld,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _mutedText,
                    fontSize: 13,
                    fontFamily: 'Cairo',
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: _primaryTeal, width: 1.8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            AppLocalizations.of(context)!.continuePayment,
                            style: TextStyle(
                              color: _primaryTeal,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _errorRed,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          child: Text(
                            AppLocalizations.of(context)!.yesCancel,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(BuildContext context, PaymentInitial state) {
    final model = _currentModel(state);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _primaryTeal, width: 1.8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _softTealBg,
                  border: Border.all(color: _primaryTeal, width: 2.0),
                ),
                child: const Center(
                  child: Text(
                    '👨‍⚕️',
                    style: TextStyle(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            model.doctorName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _darkTeal,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '(${LocaleCubit.dv(model.specialty)})',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _mutedText,
                              fontSize: 13,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text('📅', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            AppLocalizations.of(context)!.at(
                                LocaleCubit.dv(model.dateText),
                                LocaleCubit.dv(model.timeText)),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _mutedText,
                              fontSize: 12,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFFD5E8E8), thickness: 1.2),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.consultationFee2,
                  style: TextStyle(
                    color: _mutedText,
                    fontSize: 14,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!
                    .egp(state.consultationFee.toInt()),
                style: const TextStyle(
                  color: _darkTeal,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.electronicServiceFee,
                  style: TextStyle(
                    color: _mutedText,
                    fontSize: 14,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.egp(state.serviceFee.toInt()),
                style: const TextStyle(
                  color: _darkTeal,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              35,
              (index) => Expanded(
                child: Container(
                  height: 1.2,
                  color: index.isEven
                      ? const Color(0xFF9AC9C9)
                      : Colors.transparent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.totalDue,
                  style: TextStyle(
                    color: _darkTeal,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.egp(state.totalAmount.toInt()),
                style: const TextStyle(
                  color: _primaryTeal,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsList(BuildContext context, PaymentInitial state) {
    return Column(
      children: [
        _paymentMethodTile(
          context: context,
          state: state,
          id: 'card',
          title: AppLocalizations.of(context)!.debitCreditCards,
          subtitle: 'Visa / Mastercard',
          iconWidget: const Text('💳', style: TextStyle(fontSize: 22)),
          isSelected: state.selectedMethod == 'card',
        ),
        const SizedBox(height: 10),
        _paymentMethodTile(
          context: context,
          state: state,
          id: 'wallet',
          title: AppLocalizations.of(context)!.eWallets,
          subtitle: '...Vodafone Cash, InstaPay',
          iconWidget: const Text('📱', style: TextStyle(fontSize: 22)),
          isSelected: state.selectedMethod == 'wallet',
        ),
      ],
    );
  }

  Widget _paymentMethodTile({
    required BuildContext context,
    required PaymentInitial state,
    required String id,
    required String title,
    required String subtitle,
    required Widget iconWidget,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () async {
        BlocProvider.of<PaymentCubit>(context).selectPaymentMethod(id);
        await PaymentModel.persistSelectedMethod(
          method: id,
          currentModel: _currentModel(state),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? _softTealBg : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _primaryTeal,
            width: isSelected ? 2.0 : 1.8,
          ),
        ),
        child: Row(
          children: [
            iconWidget,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _darkTeal,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: _mutedText,
                      fontSize: 11,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: _primaryTeal,
                  width: 1.8,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: _primaryTeal,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymobEmbeddedForm(BuildContext context, PaymentInitial state) {
    return const _CardEmbeddedFormWidget();
  }

  Widget _buildWalletForm() {
    return const _WalletFormWidget();
  }

  Widget _buildSecurityNotice(BuildContext context) {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            _badge('Vodafone Cash', Colors.red, Colors.white),
            _badge('meeza', const Color(0xFF0D3B66), Colors.white),
            _badge('🔴🟡', Colors.white, Colors.black, border: true),
            _badge('VISA', const Color(0xFF1A1F71), Colors.white),
            _badge('paymob', _primaryTeal, Colors.white),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          AppLocalizations.of(context)!.allFinancialTransactionsAreFully,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF6B7A7E),
            fontSize: 12,
            fontFamily: 'Cairo',
            height: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppLocalizations.of(context)!.thisIsADemoDesign,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF8E9BAE),
            fontSize: 11,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }

  Widget _badge(String text, Color bg, Color textCol, {bool border = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: border ? Border.all(color: Colors.grey[300]!) : null,
      ),
      child: Text(text,
          style: TextStyle(
              color: textCol, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildBottomStickyBar(BuildContext context, PaymentInitial state) {
    final pendingModel = _currentModel(state).withPaymentPending();
    final resolvedAppointmentId = PaymentModel.resolveAppointmentId(
      explicitId: appointmentId,
      model: pendingModel,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(
          top: BorderSide(color: _primaryTeal, width: 1.6),
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 10, offset: Offset(0, -3))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryTeal,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  await PaymentModel.recordGatewayAttempt(
                    method: state.selectedMethod,
                    totalAmount: state.totalAmount,
                    pendingModel: pendingModel,
                    resolvedAppointmentId: resolvedAppointmentId,
                  );
                  if (!context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymobWebviewScreen(
                        selectedDate: pendingModel.dateText,
                        selectedTime: pendingModel.timeText,
                        appointmentId: resolvedAppointmentId,
                        appointment: pendingModel,
                      ),
                    ),
                  );
                } else {
                  HapticFeedback.heavyImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)!.pleaseCheckTheEntriesIn,
                        style: TextStyle(fontFamily: 'Cairo'),
                      ),
                      backgroundColor: Colors.redAccent,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🔓', style: TextStyle(fontSize: 15)),
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context)!
                        .payEgpNow(state.totalAmount.toInt()),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _showCancelConfirmationDialog(context),
            child: Text(
              AppLocalizations.of(context)!.cancelAndReturnToAppointments,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _bodyText,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildPaymobFormHeader(BuildContext context) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF39C12),
              borderRadius: BorderRadius.circular(4),
            ),
            child:
                const Icon(Icons.lock_rounded, size: 10, color: Colors.white),
          ),
          const SizedBox(width: 6),
          Text(
            AppLocalizations.of(context)!.embeddedPaymentFormPaymob,
            style: TextStyle(
              color: PaymentScreen._bodyText,
              fontSize: 12,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: PaymentScreen._primaryTeal,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          'paymob',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            fontFamily: 'Cairo',
          ),
        ),
      ),
    ],
  );
}

class _CardEmbeddedFormWidget extends StatefulWidget {
  const _CardEmbeddedFormWidget({Key? key}) : super(key: key);

  @override
  State<_CardEmbeddedFormWidget> createState() =>
      _CardEmbeddedFormWidgetState();
}

class _CardEmbeddedFormWidgetState extends State<_CardEmbeddedFormWidget> {
  bool _saveCardInfo = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PaymentScreen._primaryTeal, width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPaymobFormHeader(context),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.cardholderName,
            style: TextStyle(
              color: PaymentScreen._primaryTeal,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 6),
          _ValidatedBorderTextField(
            hintText: '',
            initialValue: '',
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.name,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return AppLocalizations.of(context)!.cardholderNameIsRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.cardNumber,
            style: TextStyle(
              color: PaymentScreen._primaryTeal,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 6),
          _ValidatedBorderTextField(
            hintText: '0000 0000 0000 0000',
            textAlign: TextAlign.left,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.number,
            maxLength: 19,
            suffixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7F8),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFDDE5E5)),
                    ),
                    child: const Text(
                      '🔴🟡',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1F71),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'VISA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return AppLocalizations.of(context)!.cardNumberIsRequired;
              }
              String cleanNumber = value.replaceAll(' ', '');
              if (cleanNumber.length != 16 ||
                  int.tryParse(cleanNumber) == null) {
                return AppLocalizations.of(context)!.cardNumberMustBe16;
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.expiryDateMmYy,
                      style: TextStyle(
                        color: PaymentScreen._primaryTeal,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 6),
                    _ValidatedBorderTextField(
                      hintText: 'MM/YY',
                      textAlign: TextAlign.left,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.datetime,
                      maxLength: 5,
                      validator: (value) {
                        if (value == null ||
                            !value.contains('/') ||
                            value.length != 5) {
                          return AppLocalizations.of(context)!.invalidDate;
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.securityCodeCvv,
                      style: TextStyle(
                        color: PaymentScreen._primaryTeal,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 6),
                    _ValidatedBorderTextField(
                      hintText: '•••',
                      isPassword: true,
                      textAlign: TextAlign.left,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      validator: (value) {
                        if (value == null ||
                            value.length != 3 ||
                            int.tryParse(value) == null) {
                          return AppLocalizations.of(context)!.invalidCode;
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              setState(() {
                _saveCardInfo = !_saveCardInfo;
              });
            },
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: _saveCardInfo
                        ? PaymentScreen._primaryTeal
                        : Colors.white,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: PaymentScreen._primaryTeal,
                      width: 1.8,
                    ),
                  ),
                  child: _saveCardInfo
                      ? const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context)!.saveCardDetailsForLater,
                    style: TextStyle(
                      color: PaymentScreen._bodyText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletFormWidget extends StatefulWidget {
  const _WalletFormWidget({Key? key}) : super(key: key);

  @override
  State<_WalletFormWidget> createState() => _WalletFormWidgetState();
}

class _WalletFormWidgetState extends State<_WalletFormWidget> {
  String selectedWallet = 'vodafone';

  // عناوين حقول المحافظ (نصوص واجهة، مش بيانات تجريبية).
  final Map walletLabels = {
    'vodafone': AppLocalizations.of(context)!.vodafoneCashWalletNumber010,
    'instapay': AppLocalizations.of(context)!.instapayAddressOrNumberIpa,
    'orange': AppLocalizations.of(context)!.orangeCashWalletNumber012,
    'etisalat': AppLocalizations.of(context)!.etisalatCashWalletNumber011,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PaymentScreen._primaryTeal, width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPaymobFormHeader(context),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildWalletOptionTile(
                  id: 'vodafone',
                  title: AppLocalizations.of(context)!.vodafoneCash,
                  isSelected: selectedWallet == 'vodafone',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildWalletOptionTile(
                  id: 'instapay',
                  title: AppLocalizations.of(context)!.instapay,
                  isSelected: selectedWallet == 'instapay',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildWalletOptionTile(
                  id: 'orange',
                  title: AppLocalizations.of(context)!.orangeCash,
                  isSelected: selectedWallet == 'orange',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildWalletOptionTile(
                  id: 'etisalat',
                  title: AppLocalizations.of(context)!.etisalatCash,
                  isSelected: selectedWallet == 'etisalat',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            walletLabels[selectedWallet]?.toString() ??
                AppLocalizations.of(context)!.mobileWalletNumber,
            style: const TextStyle(
              color: PaymentScreen._primaryTeal,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 8),
          _ValidatedBorderTextField(
            key: ValueKey(selectedWallet),
            hintText: selectedWallet == 'instapay'
                ? 'name@instapay'
                : (selectedWallet == 'vodafone'
                    ? '010XXXXXXXX'
                    : selectedWallet == 'orange'
                        ? '012XXXXXXXX'
                        : '011XXXXXXXX'),
            textAlign: TextAlign.left,
            textDirection: TextDirection.ltr,
            keyboardType: selectedWallet == 'instapay'
                ? TextInputType.emailAddress
                : TextInputType.phone,
            maxLength: selectedWallet == 'instapay' ? 30 : 11,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return AppLocalizations.of(context)!
                    .pleaseEnterTheRequiredDetails;
              }
              final cleanVal = value.trim();
              if (selectedWallet == 'vodafone') {
                final vfRegExp = RegExp(r'^010[0-9]{8}$');
                if (!vfRegExp.hasMatch(cleanVal)) {
                  return AppLocalizations.of(context)!
                      .pleaseEnterAValidVodafone;
                }
              } else if (selectedWallet == 'orange') {
                final orangeRegExp = RegExp(r'^012[0-9]{8}$');
                if (!orangeRegExp.hasMatch(cleanVal)) {
                  return AppLocalizations.of(context)!.pleaseEnterAValidOrange;
                }
              } else if (selectedWallet == 'etisalat') {
                final etisalatRegExp = RegExp(r'^011[0-9]{8}$');
                if (!etisalatRegExp.hasMatch(cleanVal)) {
                  return AppLocalizations.of(context)!
                      .pleaseEnterAValidEtisalat;
                }
              } else if (selectedWallet == 'instapay') {
                if (cleanVal.length < 5) {
                  return AppLocalizations.of(context)!
                      .pleaseEnterAValidInstapay;
                }
              }
              return null;
            },
            suffixIcon: const Icon(
              Icons.phone_android_rounded,
              color: PaymentScreen._primaryTeal,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.youWillGetAMessage,
            style: TextStyle(
              color: PaymentScreen._bodyText,
              fontSize: 11,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletOptionTile({
    required String id,
    required String title,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedWallet = id;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? PaymentScreen._softTealBg : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: PaymentScreen._primaryTeal,
            width: isSelected ? 1.8 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: PaymentScreen._primaryTeal,
                  width: 1.6,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: PaymentScreen._primaryTeal,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: PaymentScreen._darkTeal,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValidatedBorderTextField extends StatefulWidget {
  final String hintText;
  final String? initialValue;
  final bool isPassword;
  final TextAlign textAlign;
  final TextDirection? textDirection;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final int? maxLength;
  final String? Function(String?)? validator;

  const _ValidatedBorderTextField({
    Key? key,
    required this.hintText,
    this.initialValue,
    this.isPassword = false,
    this.textAlign = TextAlign.left,
    this.textDirection,
    this.suffixIcon,
    this.keyboardType,
    this.maxLength,
    this.validator,
  }) : super(key: key);

  @override
  State<_ValidatedBorderTextField> createState() =>
      _ValidatedBorderTextFieldState();
}

class _ValidatedBorderTextFieldState extends State<_ValidatedBorderTextField> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.initialValue ?? '',
      validator: widget.validator,
      builder: (FormFieldState<String> fieldState) {
        final bool hasError = fieldState.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Focus(
              onFocusChange: (hasFocus) {
                setState(() {
                  _hasFocus = hasFocus;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: _hasFocus
                      ? Border.all(
                          color: PaymentScreen._primaryTeal, width: 1.8)
                      : null,
                ),
                padding: _hasFocus ? const EdgeInsets.all(2) : EdgeInsets.zero,
                child: Container(
                  decoration: BoxDecoration(
                    color: _hasFocus ? Colors.white : PaymentScreen._softTealBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: hasError
                          ? PaymentScreen._errorRed
                          : PaymentScreen._primaryTeal,
                      width: _hasFocus ? 1.8 : 1.8,
                    ),
                  ),
                  child: TextFormField(
                    initialValue: widget.initialValue,
                    obscureText: widget.isPassword,
                    textAlign: widget.textAlign,
                    textDirection: widget.textDirection,
                    keyboardType: widget.keyboardType,
                    maxLength: widget.maxLength,
                    onChanged: (val) {
                      fieldState.didChange(val);
                    },
                    style: const TextStyle(
                      color: PaymentScreen._bodyText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Cairo',
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: widget.hintText,
                      hintStyle: const TextStyle(
                        color: Color(0xFFB0C4C4),
                        fontSize: 12,
                        fontFamily: 'Cairo',
                      ),
                      suffixIcon: widget.suffixIcon,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorStyle: const TextStyle(
                        height: 0,
                        fontSize: 0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 4),
              Text(
                fieldState.errorText!,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: PaymentScreen._errorRed,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
