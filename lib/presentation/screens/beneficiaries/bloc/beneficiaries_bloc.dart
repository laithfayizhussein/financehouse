import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/rules/beneficiary_rules.dart';
import 'package:financehouse/domain/usecase/beneficiary/get_beneficiaries_usecase.dart';
import 'package:financehouse/domain/usecase/beneficiary/remove_beneficiary_usecase.dart';
import 'package:financehouse/domain/usecase/beneficiary/update_beneficiary_nickname_usecase.dart';
import 'package:financehouse/domain/usecase/top_up/watch_completed_top_ups_usecase.dart';
import 'package:financehouse/presentation/shared_blocs/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'beneficiaries_event.dart';
part 'beneficiaries_state.dart';

/// Active beneficiaries: load, edit nickname, remove. Adding goes through
/// `AddBeneficiaryCubit`, which reports back with [BeneficiaryAddedEvent].
class BeneficiariesBloc extends Bloc<BeneficiariesEvent, BeneficiariesState> {
  //***************************** USECASE *********************************//
  final GetBeneficiariesUsecase _getBeneficiaries;
  final UpdateBeneficiaryNicknameUsecase _updateNickname;
  final RemoveBeneficiaryUsecase _removeBeneficiary;
  StreamSubscription<TopUpTransactionResponse>? _topUps;

  BeneficiariesBloc({
    GetBeneficiariesUsecase? getBeneficiaries,
    UpdateBeneficiaryNicknameUsecase? updateNickname,
    RemoveBeneficiaryUsecase? removeBeneficiary,
    WatchCompletedTopUpsUsecase? watchTopUps,
  }) : _getBeneficiaries = getBeneficiaries ?? getIt(),
       _updateNickname = updateNickname ?? getIt(),
       _removeBeneficiary = removeBeneficiary ?? getIt(),
       super(const BeneficiariesState()) {
    //***************************** EVENTS *********************************//
    on<LoadBeneficiariesEvent>(_load, transformer: restartable());
    on<BeneficiaryAddedEvent>(_added);
    on<UpdateBeneficiaryNicknameEvent>(_updateNicknameHandler, transformer: droppable());
    on<RemoveBeneficiaryEvent>(_remove, transformer: droppable());
    on<BeneficiaryActionHandledEvent>((_, emit) => emit(state.copyWith(action: const BeneficiaryAction.idle())));

    // Monthly usage changes after a top-up.
    _topUps = (watchTopUps ?? getIt<WatchCompletedTopUpsUsecase>())().listen(
      (_) => add(const LoadBeneficiariesEvent()),
    );
  }

  //***************************** METHODS *********************************//

  Future<void> _load(LoadBeneficiariesEvent event, Emitter<BeneficiariesState> emit) async {
    if (!state.hasLoaded) emit(state.copyWith(status: LoadStatus.loading));
    final result = await _getBeneficiaries();
    switch (result) {
      case Success(:final data, :final cachedAt):
        emit(
          state.copyWith(
            status: LoadStatus.success,
            items: data.items.where((b) => b.isActive).toList(),
            maxActive: data.maxActive,
            cachedAt: () => cachedAt,
          ),
        );
      case Error(:final failure):
        emit(state.copyWith(status: state.hasLoaded ? LoadStatus.success : LoadStatus.failure, failure: failure));
    }
    event.completer?.complete();
  }

  void _added(BeneficiaryAddedEvent event, Emitter<BeneficiariesState> emit) {
    emit(state.copyWith(items: [...state.items, event.beneficiary]));
  }

  Future<void> _updateNicknameHandler(UpdateBeneficiaryNicknameEvent event, Emitter<BeneficiariesState> emit) async {
    emit(state.copyWith(action: const BeneficiaryAction(BeneficiaryActionType.edit, ActionStatus.inProgress)));
    final result = await _updateNickname(id: event.id, nickname: event.nickname);
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            items: [for (final b in state.items) b.id == data.id ? b.copyWith(nickname: data.nickname) : b],
            action: const BeneficiaryAction(BeneficiaryActionType.edit, ActionStatus.success),
          ),
        );
      case Error(:final failure):
        emit(state.copyWith(action: BeneficiaryAction(BeneficiaryActionType.edit, ActionStatus.failure, failure)));
    }
  }

  Future<void> _remove(RemoveBeneficiaryEvent event, Emitter<BeneficiariesState> emit) async {
    emit(state.copyWith(action: const BeneficiaryAction(BeneficiaryActionType.remove, ActionStatus.inProgress)));
    final result = await _removeBeneficiary(id: event.id);
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            items: state.items.where((b) => b.id != event.id).toList(),
            action: const BeneficiaryAction(BeneficiaryActionType.remove, ActionStatus.success),
          ),
        );
      case Error(:final failure):
        emit(state.copyWith(action: BeneficiaryAction(BeneficiaryActionType.remove, ActionStatus.failure, failure)));
    }
  }

  @override
  Future<void> close() async {
    await _topUps?.cancel();
    return super.close();
  }
}
