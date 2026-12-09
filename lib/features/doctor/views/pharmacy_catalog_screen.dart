import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabibak/features/doctor/cubit/pharmacy_logic/medicine_guide_cubit.dart';
import 'package:tabibak/features/doctor/models/pharmacy/drug_model.dart';
import 'package:tabibak/features/doctor/models/pharmacy/drug_repository.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';


String _disclaimer(BuildContext context) =>
    AppLocalizations.of(context)!.informationAndPricesAreFor;

String _price(double value) => value.toStringAsFixed(2);

/// دليل الأدوية والبدائل المصرية. المنطق في [MedicineGuideCubit]،
/// والداتا من [AssetDrugRepository] (egyptian-drugs.json).
class MedicineGuideScreen extends StatelessWidget {
  const MedicineGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          MedicineGuideCubit(repository: AssetDrugRepository())..init(),
      child: const _MedicineGuideView(),
    );
  }
}

class _MedicineGuideView extends StatefulWidget {
  const _MedicineGuideView();

  @override
  State<_MedicineGuideView> createState() => _MedicineGuideViewState();
}

class _MedicineGuideViewState extends State<_MedicineGuideView> {
  final _search = TextEditingController();

  static const _categories = [
    (DrugCategory.all, '💊 الكل'),
    (DrugCategory.antibiotic, '🦠 مضادات حيوية'),
    (DrugCategory.chronic, '🩸 أدوية الضغط والسكر'),
    (DrugCategory.pain, '🩺 مسكنات ومضادات التهاب'),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openAlternatives(DrugModel drug) {
    final cubit = context.read<MedicineGuideCubit>();
    cubit.openAlternatives(drug);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.overlay,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const _AlternativesSheet(),
      ),
    ).whenComplete(cubit.closeAlternatives);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MedicineGuideCubit, MedicineGuideState>(
      buildWhen: (p, c) =>
          p.query != c.query ||
          p.category != c.category ||
          p.status != c.status ||
          p.results != c.results ||
          p.picked != c.picked ||
          p.confirmed != c.confirmed ||
          p.limit != c.limit,
      builder: (context, state) {
        if (state.confirmed) return _confirmation(context, state);
        return Directionality(
          textDirection: Directionality.of(context),
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: AppBackground(
              child: Stack(children: [
                SafeArea(
                  bottom: false,
                  child: CustomScrollView(slivers: [
                    SliverToBoxAdapter(child: _header()),
                    SliverToBoxAdapter(child: _pickedBadge(state)),
                    SliverToBoxAdapter(child: _searchField(context, state)),
                    SliverToBoxAdapter(child: _filters(context, state)),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 145),
                      sliver: _body(context, state),
                    ),
                  ]),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _bottomBar(context, state),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, MedicineGuideState state) {
    final cubit = context.read<MedicineGuideCubit>();

    if (state.status == MedicineGuideStatus.failure) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Column(children: [
            Text(state.errorMessage ?? AppLocalizations.of(context)!.anErrorOccurred,
                style: AppTextStyles.bodySecondary),
            const SizedBox(height: 12),
            CustomButton(label: AppLocalizations.of(context)!.retry, onPressed: cubit.retry),
          ]),
        ),
      );
    }
    if (state.showPrompt) {
      return SliverToBoxAdapter(
        child: EmptyState(
          title: AppLocalizations.of(context)!.startBySearchingForA,
          message: AppLocalizations.of(context)!.typeTheMedicineNameIn,
          icon: Icons.search_rounded,
        ),
      );
    }
    if (state.results.isEmpty) {
      if (state.status == MedicineGuideStatus.loading) {
        return const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }
      return SliverToBoxAdapter(
        child: EmptyState(
          title: AppLocalizations.of(context)!.noMedicinesMatchTheSearch,
          message: AppLocalizations.of(context)!.tryChangingTheSearchTerm,
          icon: Icons.search_off_rounded,
        ),
      );
    }

    final count = state.results.length;
    return SliverList.separated(
      itemCount: count + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        if (i == count) {
          return Column(children: [
            if (state.hasMore)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CustomButton(
                  label: AppLocalizations.of(context)!.showMore,
                  variant: ButtonVariant.outline,
                  height: 44,
                  onPressed: cubit.loadMore,
                ),
              ),
            Text(_disclaimer(context),
                textAlign: TextAlign.center, style: AppTextStyles.caption),
          ]);
        }
        final drug = state.results[i];
        return _MedicineCard(
          drug: drug,
          selected: state.isPicked(drug.id),
          onAdd: () => cubit.togglePicked(drug),
          onAlternatives: () => _openAlternatives(drug),
        );
      },
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Row(children: [
          RoundIconButton(
              icon: Icons.arrow_forward_rounded,
              onPressed: () => Navigator.maybePop(context)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(AppLocalizations.of(context)!.egyptianMedicineAndAlternativesGuide,
                  style: AppTextStyles.h3.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w700))),
        ]),
      );

  Widget _pickedBadge(MedicineGuideState state) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(30)),
            child: Text(AppLocalizations.of(context)!.medicinesAddedToThePrescription(state.picked.length),
                style: AppTextStyles.caption.copyWith(
                    color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ),
      );

  Widget _searchField(BuildContext context, MedicineGuideState state) {
    final cubit = context.read<MedicineGuideCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: _search,
        onChanged: cubit.onQueryChanged,
        style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context)!.searchByMedicineNameOr,
          hintStyle: AppTextStyles.bodySecondary
              .copyWith(color: AppColors.textSecondary),
          prefixIcon:
              const Icon(Icons.search_rounded, color: AppColors.textSecondary),
          suffixIcon: state.query.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _search.clear();
                    cubit.onQueryChanged('');
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
          filled: true,
          fillColor: Theme.of(context).cardColor,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              borderSide: const BorderSide(color: AppColors.fieldBorder)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              borderSide: const BorderSide(color: AppColors.fieldBorder)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5)),
        ),
      ),
    );
  }

  Widget _filters(BuildContext context, MedicineGuideState state) {
    final cubit = context.read<MedicineGuideCubit>();
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: AppColors.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
            children: _categories.map((c) {
          final selected = state.category == c.$1;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ChoiceChip(
              label: Text(LocaleCubit.dv(c.$2)),
              selected: selected,
              showCheckmark: false,
              onSelected: (_) => cubit.selectCategory(c.$1),
              labelStyle: AppTextStyles.bodySecondary.copyWith(
                color: selected ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              selectedColor: AppColors.primary,
              backgroundColor: Theme.of(context).cardColor,
              side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.fieldBorder,
                  width: 1.2),
              shape: const StadiumBorder(),
            ),
          );
        }).toList()),
      ),
    );
  }

  Widget _bottomBar(BuildContext context, MedicineGuideState state) {
    final cubit = context.read<MedicineGuideCubit>();
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: .1),
              blurRadius: 16,
              offset: const Offset(0, -4))
        ],
      ),
      child: Row(children: [
        Expanded(
            child: Text(AppLocalizations.of(context)!.medicinesSelected(state.picked.length),
                style: AppTextStyles.body.copyWith(
                    color: AppColors.textPrimary, fontWeight: FontWeight.w700))),
        const SizedBox(width: 10),
        Expanded(
          child: CustomButton(
            label: AppLocalizations.of(context)!.confirmPrescription,
            icon: Icons.assignment_turned_in_outlined,
            expanded: true,
            height: 48,
            onPressed: state.picked.isEmpty ? null : cubit.confirm,
          ),
        ),
      ]),
    );
  }

  Widget _confirmation(BuildContext context, MedicineGuideState state) {
    final cubit = context.read<MedicineGuideCubit>();
    return Directionality(
      textDirection: Directionality.of(context),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              const SizedBox(height: 28),
              const CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.check_rounded,
                      color: Colors.white, size: 34)),
              const SizedBox(height: 14),
              Text(AppLocalizations.of(context)!.medicinesAddedToThePrescription2(state.picked.length),
                  style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
                  textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(AppLocalizations.of(context)!.previewOfTheListThat,
                  style: AppTextStyles.bodySecondary
                      .copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center),
              const SizedBox(height: 22),
              Expanded(
                  child: SectionCard(
                      padding: EdgeInsets.zero,
                      child: ListView.separated(
                        itemCount: state.picked.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, color: AppColors.divider),
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                              '${i + 1}. ${state.picked[i].displayName}',
                              style: AppTextStyles.body.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ))),
              const SizedBox(height: 14),
              if (Navigator.of(context).canPop())
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CustomButton(
                    label: AppLocalizations.of(context)!.addToPrescriptionAndGo,
                    icon: Icons.assignment_turned_in_outlined,
                    expanded: true,
                    height: 48,
                    onPressed: () {
                      final picked = List<DrugModel>.from(state.picked);
                      cubit.clearPicked();
                      Navigator.of(context).pop(picked);
                    },
                  ),
                ),
              SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: cubit.backToGuide,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary, width: 1.4),
                      textStyle: AppTextStyles.button,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radius)),
                    ),
                    child: Text(AppLocalizations.of(context)!.backToTheGuide),
                  )),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({
    required this.drug,
    required this.selected,
    required this.onAdd,
    required this.onAlternatives,
  });

  final DrugModel drug;
  final bool selected;
  final VoidCallback onAdd;
  final VoidCallback onAlternatives;

  @override
  Widget build(BuildContext context) {
    final n = drug.alternativesCount;
    return SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(drug.displayName,
          style: AppTextStyles.body.copyWith(
              color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
      if (drug.scientificName.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text.rich(TextSpan(children: [
          TextSpan(
              text: AppLocalizations.of(context)!.activeIngredient,
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.textSecondary)),
          TextSpan(
              text: drug.scientificName,
              style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w700)),
        ])),
      ],
      if (drug.manufacturer.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(AppLocalizations.of(context)!.manufacturer(drug.manufacturer), style: AppTextStyles.caption),
      ],
      const SizedBox(height: 12),
      Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (drug.route.isNotEmpty)
              _Pill(
                  text: drug.route,
                  bg: AppColors.primarySoft,
                  fg: AppColors.textSecondary),
            if (drug.drugClass.isNotEmpty)
              _Pill(
                  text: drug.drugClass,
                  bg: Colors.white,
                  fg: AppColors.textSecondary,
                  border: AppColors.divider),
            Text(
                drug.hasPrice
                    ? AppLocalizations.of(context)!.egp(_price(drug.priceEgp!))
                    : AppLocalizations.of(context)!.priceNotAvailable,
                style: AppTextStyles.h3.copyWith(
                    color: AppColors.secondary, fontWeight: FontWeight.w800)),
          ]),
      const SizedBox(height: 12),
      SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: n == 0 ? null : onAlternatives,
            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            label: Text(n == 0
                ? AppLocalizations.of(context)!.noAlternativesWithTheSame
                : AppLocalizations.of(context)!.showAlternativesWithTheSame(n)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.secondary,
              backgroundColor: AppColors.primarySoft,
              side: BorderSide(color: AppColors.primary.withValues(alpha: .25)),
              textStyle: AppTextStyles.bodySecondary
                  .copyWith(fontWeight: FontWeight.w700),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius)),
            ),
          )),
      const SizedBox(height: 8),
      CustomButton(
        label: selected ? AppLocalizations.of(context)!.removeFromThePrescription : AppLocalizations.of(context)!.addToTheCurrentPrescription,
        icon: selected ? Icons.check_circle_outline_rounded : Icons.add_rounded,
        variant: selected ? ButtonVariant.outline : ButtonVariant.primary,
        onPressed: onAdd,
        height: 46,
      ),
    ]));
  }
}

class _AlternativesSheet extends StatelessWidget {
  const _AlternativesSheet();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MedicineGuideCubit>();
    return Directionality(
      textDirection: Directionality.of(context),
      child: SafeArea(
        top: false,
        child: BlocBuilder<MedicineGuideCubit, MedicineGuideState>(
          buildWhen: (p, c) =>
              p.alternativesOf != c.alternativesOf ||
              p.alternatives != c.alternatives ||
              p.alternativesLoading != c.alternativesLoading ||
              p.picked != c.picked,
          builder: (context, state) {
            final original = state.alternativesOf;
            if (original == null) return const SizedBox.shrink();
            return Container(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * .78),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(8))),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                      child: Text(AppLocalizations.of(context)!.egyptianAlternativesAndEquivalents,
                          style: AppTextStyles.h3
                              .copyWith(color: AppColors.textPrimary))),
                  IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded,
                          color: AppColors.textSecondary)),
                ]),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppTheme.radius)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.originalMedicine,
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text(
                            '${original.displayName}${original.hasPrice ? ' · ${_price(original.priceEgp!)} ${AppLocalizations.of(context)!.egp}' : ''}',
                            style: AppTextStyles.body.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700)),
                        Text(original.scientificName,
                            textDirection: TextDirection.ltr,
                            style: AppTextStyles.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700)),
                      ]),
                ),
                if (state.alternativesLoading)
                  const Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator())
                else if (state.alternatives.isEmpty)
                  Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(AppLocalizations.of(context)!.noAlternativesWithTheSame,
                          style: AppTextStyles.bodySecondary))
                else
                  Flexible(
                      child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: state.alternatives.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final alt = state.alternatives[i];
                      final selected = state.isPicked(alt.id);
                      final saving = alt.savingVs(original);
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            border: Border.all(color: AppColors.divider),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radius)),
                        child: Row(children: [
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(alt.displayName,
                                    style: AppTextStyles.bodySecondary.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Text(
                                    [
                                      alt.hasPrice
                                          ? AppLocalizations.of(context)!.egp(_price(alt.priceEgp!))
                                          : AppLocalizations.of(context)!.priceNotAvailable,
                                      if (saving != null && saving > 0)
                                        AppLocalizations.of(context)!.saveEgp(_price(saving)),
                                    ].join('   ·   '),
                                    style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700)),
                              ])),
                          const SizedBox(width: 8),
                          Flexible(
                              child: selected
                                  ? OutlinedButton(
                                      onPressed: () => cubit.togglePicked(alt),
                                      style: OutlinedButton.styleFrom(
                                          foregroundColor: AppColors.primary,
                                          side: const BorderSide(
                                              color: AppColors.primary)),
                                      child: Text(AppLocalizations.of(context)!.selected3),
                                    )
                                  : ElevatedButton(
                                      onPressed: () => cubit.togglePicked(alt),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white),
                                      child: Text(AppLocalizations.of(context)!.selectAsAlternative),
                                    )),
                        ]),
                      );
                    },
                  )),
                const SizedBox(height: 10),
                Text(
                    AppLocalizations.of(context)!.alternativesShareTheSameActive(_disclaimer(context)),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption),
              ]),
            );
          },
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(
      {required this.text, required this.bg, required this.fg, this.border});
  final String text;
  final Color bg;
  final Color fg;
  final Color? border;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          border: border == null ? null : Border.all(color: border!),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(text,
            style: AppTextStyles.caption
                .copyWith(color: fg, fontWeight: FontWeight.w700)),
      );
}
