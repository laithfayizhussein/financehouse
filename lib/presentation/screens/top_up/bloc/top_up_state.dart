part of 'top_up_bloc.dart';

/// Tells the screens that something happened. The data is in [TopUpBloc].
///
/// No `Equatable` and no `const` on purpose: every emit must be a new object,
/// otherwise bloc skips it and the screen doesn't rebuild.
sealed class TopUpState {}

class TopUpInitialState extends TopUpState {}

/// Limits, beneficiary or amount changed.
class TopUpUpdatedState extends TopUpState {}

class TopUpProcessingState extends TopUpState {}

class TopUpSucceedState extends TopUpState {}

class TopUpFailedState extends TopUpState {}
