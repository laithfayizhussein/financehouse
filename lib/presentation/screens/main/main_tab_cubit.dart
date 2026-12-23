import 'package:flutter_bloc/flutter_bloc.dart';

enum MainTab { home, beneficiaries, history, profile }

class MainTabCubit extends Cubit<MainTab> {
  MainTabCubit() : super(MainTab.home);

  void select(MainTab tab) => emit(tab);
}
