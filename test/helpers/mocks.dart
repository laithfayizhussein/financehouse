import 'package:financehouse/domain/usecase/beneficiary/add_beneficiary_usecase.dart';
import 'package:financehouse/domain/usecase/beneficiary/get_beneficiaries_usecase.dart';
import 'package:financehouse/domain/usecase/beneficiary/remove_beneficiary_usecase.dart';
import 'package:financehouse/domain/usecase/beneficiary/update_beneficiary_nickname_usecase.dart';
import 'package:financehouse/domain/usecase/top_up/get_top_up_history_usecase.dart';
import 'package:financehouse/domain/usecase/top_up/submit_top_up_usecase.dart';
import 'package:financehouse/domain/usecase/top_up/watch_completed_top_ups_usecase.dart';
import 'package:financehouse/domain/usecase/user/get_user_usecase.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:mocktail/mocktail.dart';

class MockGetBeneficiaries extends Mock implements GetBeneficiariesUsecase {}

class MockUpdateNickname extends Mock implements UpdateBeneficiaryNicknameUsecase {}

class MockRemoveBeneficiary extends Mock implements RemoveBeneficiaryUsecase {}

class MockAddBeneficiary extends Mock implements AddBeneficiaryUsecase {}

class MockSubmitTopUp extends Mock implements SubmitTopUpUsecase {}

class MockGetHistory extends Mock implements GetTopUpHistoryUsecase {}

class MockGetUser extends Mock implements GetUserUsecase {}

class MockWatchTopUps extends Mock implements WatchCompletedTopUpsUsecase {}

void registerFallbacks() {
  registerFallbackValue(Money.zero);
}
