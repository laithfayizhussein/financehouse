part of 'history_bloc.dart';

/// Tells the history screen that something happened. The data is in
/// [HistoryBloc].
///
/// No `Equatable` and no `const` on purpose: every emit must be a new object,
/// otherwise bloc skips it and the screen doesn't rebuild.
sealed class HistoryState {}

class HistoryInitialState extends HistoryState {}

class HistoryLoadingState extends HistoryState {}

/// The first page or a further page arrived.
class HistoryLoadedState extends HistoryState {}

class HistoryFailedState extends HistoryState {}

class HistoryLoadingMoreState extends HistoryState {}

class HistoryLoadMoreFailedState extends HistoryState {}
