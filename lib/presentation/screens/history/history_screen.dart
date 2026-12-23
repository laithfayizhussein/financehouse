import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/application/style/text_style.dart';
import 'package:financehouse/presentation/screens/history/bloc/history_bloc.dart';
import 'package:financehouse/presentation/screens/history/widget/history_tile.dart';
import 'package:financehouse/presentation/screens/history/widget/month_filter.dart';
import 'package:financehouse/presentation/shared_blocs/load_status.dart';
import 'package:financehouse/presentation/widgets/card_list_item.dart';
import 'package:financehouse/presentation/widgets/empty_state.dart';
import 'package:financehouse/presentation/widgets/error_view.dart';
import 'package:financehouse/presentation/widgets/page_app_bar.dart';
import 'package:financehouse/presentation/widgets/shimmer_effect.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 5.1: grouped by day, month filter, infinite scroll.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HistoryBloc>();
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          PageAppBar(title: context.tr('nav_history'), showBack: false),
          Padding(
            padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 14.h),
            child: BlocSelector<HistoryBloc, HistoryState, (List<DateTime>, String?)>(
              selector: (_) => (bloc.months, bloc.month),
              builder: (context, data) => MonthFilter(
                months: data.$1,
                selected: data.$2,
                onChanged: (month) => bloc.add(HistoryMonthChanged(month)),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, _) {
                if (bloc.items.isEmpty) {
                  if (bloc.status.isFailure) {
                    return ErrorView(failure: bloc.failure, onRetry: () => bloc.add(const HistoryRefreshed()));
                  }
                  if (bloc.status.isLoading || bloc.status == LoadStatus.initial) return const _HistoryShimmer();
                  return EmptyState(message: context.tr('no_history'));
                }
                return RefreshIndicator(
                  onRefresh: () {
                    final done = Completer<void>();
                    bloc.add(HistoryRefreshed(completer: done));
                    return done.future;
                  },
                  child: CustomScrollView(
                    controller: bloc.scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        sliver: SliverList.builder(
                          itemCount: bloc.sections.length,
                          itemBuilder: (context, index) => switch (bloc.sections[index]) {
                            HistoryHeaderRow(:final day, :final kind) => _DayHeader(day: day, kind: kind),
                            HistoryItemRow(:final item, :final isFirstInDay, :final isLastInDay) => CardListItem(
                              key: ValueKey(item.id),
                              isFirst: isFirstInDay,
                              isLast: isLastInDay,
                              child: HistoryTile(item: item),
                            ),
                          },
                        ),
                      ),
                      SliverToBoxAdapter(child: _Footer(bloc: bloc)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final DateTime day;
  final DayKind kind;

  const _DayHeader({required this.day, required this.kind});

  @override
  Widget build(BuildContext context) {
    final label = switch (kind) {
      DayKind.today => context.tr('today'),
      DayKind.yesterday => context.tr('yesterday'),
      // `day` is already a UAE calendar date.
      DayKind.other => DateFormatter.fullDate(day.subtract(const Duration(hours: 4)), context.locale.languageCode),
    };
    return Padding(
      padding: EdgeInsets.only(top: 14.h, bottom: 6.h),
      child: Text(label.toUpperCase(), style: context.label),
    );
  }
}

class _Footer extends StatelessWidget {
  final HistoryBloc bloc;

  const _Footer({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget child;
    if (bloc.isLoadingMore) {
      child = const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.4));
    } else if (bloc.loadMoreFailure != null) {
      child = TextButton.icon(
        onPressed: () => bloc.add(const HistoryNextPageRequested()),
        icon: const Icon(Icons.refresh_rounded),
        label: Text(context.tr('load_more_failed')),
      );
    } else if (bloc.hasReachedMax) {
      child = Text(
        bloc.cachedAt != null ? context.tr('history_offline_end') : context.tr('history_end'),
        style: TextStyle(fontSize: 12.sp, color: c.muted),
      );
    } else {
      child = const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Center(child: child),
    );
  }
}

class _HistoryShimmer extends StatelessWidget {
  const _HistoryShimmer();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 18.w),
    child: ShimmerLoading(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerEffect(width: 70, height: 10),
          10.verticalSpace,
          for (var i = 0; i < 6; i++) ...[const ShimmerEffect(height: 58, radius: 14), 8.verticalSpace],
        ],
      ),
    ),
  );
}
