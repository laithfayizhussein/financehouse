part of 'history_bloc.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

class HistoryStarted extends HistoryEvent {
  const HistoryStarted();
}

class HistoryRefreshed extends HistoryEvent {
  final Completer<void>? completer;

  const HistoryRefreshed({this.completer});
}

class HistoryMonthChanged extends HistoryEvent {
  /// `yyyy-MM`, or null for all months.
  final String? month;

  const HistoryMonthChanged(this.month);

  @override
  List<Object?> get props => [month];
}

class HistoryNextPageRequested extends HistoryEvent {
  const HistoryNextPageRequested();
}
