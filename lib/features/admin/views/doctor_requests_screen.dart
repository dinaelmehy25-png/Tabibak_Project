import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../cubits/admin_cubit.dart';
import '../cubits/admin_state.dart';
import '../models/doctor_request.dart';
import 'doctor_details_dialog.dart';
import 'status_badge.dart';
import '../../../l10n/app_localizations.dart';

/// Doctor requests dashboard: an overview strip (pending / accepted /
/// suspended / rejected) that also switches the list, one work panel with
/// search + specialty filter, and a list of doctors.
class DoctorRequestsScreen extends StatefulWidget {
  const DoctorRequestsScreen({super.key});

  @override
  State<DoctorRequestsScreen> createState() => _DoctorRequestsScreenState();
}

class _DoctorRequestsScreenState extends State<DoctorRequestsScreen> {
  List<(DoctorRequestStatus, String, IconData)> _tabs(BuildContext context) => [
    (DoctorRequestStatus.pending, AppLocalizations.of(context)!.underReview, Icons.hourglass_top_rounded),
    (DoctorRequestStatus.approved, AppLocalizations.of(context)!.approved, Icons.verified_outlined),
    (DoctorRequestStatus.suspended, AppLocalizations.of(context)!.suspended, Icons.pause_circle_outline),
    (DoctorRequestStatus.rejected, AppLocalizations.of(context)!.rejected, Icons.cancel_outlined),
  ];

  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminCubit, AdminState>(
      listenWhen: (a, b) => a.messageId != b.messageId && b.message != null,
      listener: (context, s) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(s.message!),
            backgroundColor: s.isError ? AppColors.error : null,
          ));
      },
      builder: (context, state) {
        final tabs = _tabs(context);
        final status = tabs[_tab].$1;
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.doctorRequests),
            actions: [
              IconButton(
                tooltip: AppLocalizations.of(context)!.signOut2,
                onPressed: () => context.read<AdminCubit>().logout(),
                icon: const Icon(Icons.logout),
              ),
              IconButton(
                tooltip: AppLocalizations.of(context)!.refresh,
                onPressed: state.isLoading
                    ? null
                    : () => context.read<AdminCubit>().load(),
                icon: const Icon(Icons.refresh),
              ),
              // Line the buttons up with the 1000px dashboard panel (and keep
              // a small margin on narrow screens) instead of the screen edge.
              SizedBox(
                  width: ((MediaQuery.sizeOf(context).width - 1000) / 2 + 8)
                      .clamp(8.0, 600.0)),
            ],
          ),
          body: state.isLoading && state.requests.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : state.loadFailed && state.requests.isEmpty
              ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppLocalizations.of(context)!.couldNotLoadTheRequests3,
                    style: AppTextStyles.bodySecondary),
                const SizedBox(height: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(160, 48)),
                  onPressed: () => context.read<AdminCubit>().load(),
                  child: Text(AppLocalizations.of(context)!.retry),
                ),
              ],
            ),
          )
              : Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Overview(
                      state: state,
                      selected: _tab,
                      tabs: tabs,
                      onSelect: (i) => setState(() => _tab = i),
                    ),
                    const SizedBox(height: 16),
                    _Panel(
                      title: tabs[_tab].$2,
                      state: state,
                      status: status,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Four status tiles. Tapping one shows that group. Counts follow the
/// current search / specialty filter.
class _Overview extends StatelessWidget {
  const _Overview({
    required this.state,
    required this.selected,
    required this.tabs,
    required this.onSelect,
  });
  final AdminState state;
  final int selected;
  final List<(DoctorRequestStatus, String, IconData)> tabs;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 640 ? 4 : 2;
      const gap = 12.0;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var i = 0; i < tabs.length; i++)
            SizedBox(
              width: w,
              child: _StatTile(
                label: tabs[i].$2,
                icon: tabs[i].$3,
                count: state.visible(tabs[i].$1).length,
                selected: i == selected,
                attention: tabs[i].$1 == DoctorRequestStatus.pending &&
                    state.visible(tabs[i].$1).isNotEmpty,
                onTap: () => onSelect(i),
              ),
            ),
        ],
      );
    });
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.attention,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final int count;
  final bool selected;
  final bool attention;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.primary;
    return Semantics(
      button: true,
      selected: selected,
      label: AppLocalizations.of(context)!.str(label, count),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: selected ? AppColors.primary : AppColors.divider,
                  width: 1.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.18)
                        : AppColors.iconDisc,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: fg),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$count',
                          style: AppTextStyles.h2.copyWith(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              height: 1.2)),
                      Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (attention)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The work area: title, search, specialty filter and the list.
class _Panel extends StatefulWidget {
  const _Panel(
      {required this.title, required this.state, required this.status});
  final String title;
  final AdminState state;
  final DoctorRequestStatus status;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  final _c = TextEditingController();
  static const _all = '\u0000all';

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static OutlineInputBorder _border(Color c, [double w = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdminCubit>();
    final state = widget.state;
    final items = state.visible(widget.status);
    final specs = state.specialties;
    final fieldDecoration = InputDecoration(
      isDense: true,
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      enabledBorder: _border(AppColors.divider),
      focusedBorder: _border(AppColors.primary, 1.5),
      border: _border(AppColors.divider),
    );
    final search = TextField(
      controller: _c,
      onChanged: (v) {
        cubit.setQuery(v);
        setState(() {});
      },
      style: AppTextStyles.body,
      decoration: fieldDecoration.copyWith(
        hintText: AppLocalizations.of(context)!.searchByNameEmailOr,
        hintStyle: AppTextStyles.bodySecondary,
        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
        suffixIcon: _c.text.isEmpty
            ? null
            : IconButton(
          tooltip: AppLocalizations.of(context)!.clearSearch,
          icon: const Icon(Icons.close, size: 18),
          onPressed: () {
            _c.clear();
            cubit.setQuery('');
            setState(() {});
          },
        ),
      ),
    );
    final filter = LayoutBuilder(builder: (context, c) {
      final selected = state.specialty;
      return PopupMenuButton<String>(
        tooltip: AppLocalizations.of(context)!.filterBySpecialty,
        position: PopupMenuPosition.under,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        shadowColor: Colors.black26,
        constraints: BoxConstraints(
            minWidth: c.maxWidth, maxWidth: c.maxWidth, maxHeight: 360),
        onSelected: (v) => cubit.setSpecialty(v == _all ? null : v),
        itemBuilder: (_) => [
          for (final s in [_all, ...specs])
            PopupMenuItem<String>(
              value: s,
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s == _all ? AppLocalizations.of(context)!.allSpecialties : s,
                      textDirection:
                      s == _all ? TextDirection.rtl : TextDirection.ltr,
                      style: AppTextStyles.body.copyWith(
                          fontWeight: (s == _all ? selected == null : s == selected)
                              ? FontWeight.w700
                              : FontWeight.w400),
                    ),
                  ),
                  if (s == _all ? selected == null : s == selected)
                    const Icon(Icons.check, size: 18, color: AppColors.primary),
                ],
              ),
            ),
        ],
        child: InputDecorator(
          decoration: fieldDecoration.copyWith(
            prefixIcon: const Icon(Icons.medical_services_outlined,
                size: 20, color: AppColors.textSecondary),
            suffixIcon: const Icon(Icons.keyboard_arrow_down,
                color: AppColors.textSecondary),
          ),
          child: Text(selected ?? AppLocalizations.of(context)!.allSpecialties,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection:
              selected == null ? TextDirection.rtl : TextDirection.ltr,
              style: AppTextStyles.body),
        ),
      );
    });
    final clear = state.hasFilter
        ? TextButton.icon(
      onPressed: () {
        _c.clear();
        cubit.clearFilters();
        setState(() {});
      },
      icon: const Icon(Icons.filter_alt_off, size: 18),
      label: Text(AppLocalizations.of(context)!.clearFilter),
    )
        : null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: LayoutBuilder(builder: (context, c) {
              final narrow = c.maxWidth < 640;
              final head = Row(
                children: [
                  Text(widget.title, style: AppTextStyles.h3),
                  const SizedBox(width: 8),
                  Text(
                      state.hasFilter
                          ? AppLocalizations.of(context)!.results(items.length)
                          : '${items.length}',
                      style: AppTextStyles.bodySecondary),
                  const Spacer(),
                  if (clear != null) clear,
                ],
              );
              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    head,
                    const SizedBox(height: 10),
                    search,
                    const SizedBox(height: 10),
                    filter,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  head,
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(flex: 3, child: search),
                      const SizedBox(width: 12),
                      Expanded(flex: 2, child: filter),
                    ],
                  ),
                ],
              );
            }),
          ),
          const Divider(height: 1, color: AppColors.divider),
          if (items.isEmpty)
            _Empty(status: widget.status, filtered: state.hasFilter)
          else
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.divider),
              _DoctorRow(d: items[i]),
            ],
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.status, required this.filtered});
  final DoctorRequestStatus status;
  final bool filtered;

  String _text(BuildContext context) => switch (status) {
    DoctorRequestStatus.pending => AppLocalizations.of(context)!.noRequestsUnderReview,
    DoctorRequestStatus.approved => AppLocalizations.of(context)!.noApprovedDoctorsYet,
    DoctorRequestStatus.suspended => AppLocalizations.of(context)!.noSuspendedDoctors,
    DoctorRequestStatus.rejected => AppLocalizations.of(context)!.noRejectedRequests,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
                color: AppColors.primarySoft, shape: BoxShape.circle),
            child: Icon(filtered ? Icons.search_off : Icons.inbox_outlined,
                size: 28, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          Text(filtered ? AppLocalizations.of(context)!.noResultsMatchTheSearch : _text(context),
              style: AppTextStyles.bodySecondary),
        ],
      ),
    );
  }
}

class _DoctorRow extends StatelessWidget {
  const _DoctorRow({required this.d});
  final DoctorRequest d;

  @override
  Widget build(BuildContext context) {
    final bare = d.name.replaceFirst(RegExp(r'^د\.?\s*'), '').trim();
    final reason = (d.status == DoctorRequestStatus.rejected ||
        d.status == DoctorRequestStatus.suspended) &&
        (d.rejectionReason ?? '').isNotEmpty
        ? d.rejectionReason!
        : null;
    final avatar = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
          color: AppColors.iconDisc, shape: BoxShape.circle),
      child: Text(bare.isEmpty ? '؟' : bare.substring(0, 1),
          style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
    );
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(d.name,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.h3),
        Text(d.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
            style: AppTextStyles.bodySecondary),
        if (reason != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(reason,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(color: AppColors.error)),
          ),
      ],
    );
    final specialty = Text(d.specialty ?? AppLocalizations.of(context)!.specialtyNotProvided,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textDirection: TextDirection.ltr,
        style: AppTextStyles.body);
    return Semantics(
      button: true,
      label: '${d.name}، ${d.specialty ?? ''}',
      child: InkWell(
        onTap: () => showDoctorDetails(context, d.uid),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: LayoutBuilder(builder: (context, c) {
            if (c.maxWidth >= 640) {
              return Row(
                children: [
                  avatar,
                  const SizedBox(width: 12),
                  Expanded(flex: 5, child: identity),
                  const SizedBox(width: 12),
                  Expanded(
                      flex: 3,
                      child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: specialty)),
                  StatusBadge(status: d.status),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_left,
                      size: 20, color: AppColors.textSecondary),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                avatar,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      identity,
                      const SizedBox(height: 4),
                      Row(children: [
                        Expanded(
                            child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: specialty)),
                        const SizedBox(width: 8),
                        StatusBadge(status: d.status),
                      ]),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
