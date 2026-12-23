part of 'history_bloc.dart';

enum DayKind { today, yesterday, other }

sealed class HistoryRow extends Equatable {
  const HistoryRow();
}

class HistoryHeaderRow extends HistoryRow {
  /// UAE calendar day.
  final DateTime day;
  final DayKind kind;

  const HistoryHeaderRow(this.day, this.kind);

  @override
  List<Object?> get props => [day, kind];
}

class HistoryItemRow extends HistoryRow {
  final TopUpTransactionResponse item;
  final bool isFirstInDay;
  final bool isLastInDay;

  const HistoryItemRow(
    this.item, {
    this.isFirstInDay = false,
    this.isLastInDay = false,
  });

  @override
  List<Object?> get props => [item, isFirstInDay, isLastInDay];
}
