import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/presentation/screens/beneficiaries/beneficiaries_screen.dart';
import 'package:financehouse/presentation/screens/history/history_screen.dart';
import 'package:financehouse/presentation/screens/home/home_screen.dart';
import 'package:financehouse/presentation/screens/main/app_refresher.dart';
import 'package:financehouse/presentation/screens/main/main_tab_cubit.dart';
import 'package:financehouse/presentation/screens/profile/profile_screen.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/widgets/offline_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Bottom-navigation shell. Tabs stay alive in an [IndexedStack].
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => AppRefresher.refreshAll(context));
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<MainTabCubit>().state;
    return BlocListener<ConnectivityCubit, ConnectivityState>(
      // Auto refresh when the connection comes back.
      listenWhen: (previous, current) => previous.isOffline && current.isOnline,
      listener: (context, _) => AppRefresher.refreshAll(context),
      child: Scaffold(
        body: Column(
          children: [
            const OfflineBar(includeTopInset: true),
            Expanded(
              child: BlocBuilder<ConnectivityCubit, ConnectivityState>(
                buildWhen: (p, c) => p.isOffline != c.isOffline,
                // The offline bar already covers the status bar.
                builder: (context, connectivity) => MediaQuery.removePadding(
                  context: context,
                  removeTop: connectivity.isOffline,
                  child: IndexedStack(
                    index: tab.index,
                    children: const [HomeScreen(), BeneficiariesScreen(), HistoryScreen(), ProfileScreen()],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _BottomNav(current: tab),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final MainTab current;

  const _BottomNav({required this.current});

  static const _items = [
    (MainTab.home, Icons.home_outlined, Icons.home_rounded, 'nav_home'),
    (MainTab.beneficiaries, Icons.people_outline_rounded, Icons.people_rounded, 'nav_beneficiaries'),
    (MainTab.history, Icons.schedule_rounded, Icons.schedule_rounded, 'nav_history'),
    (MainTab.profile, Icons.person_outline_rounded, Icons.person_rounded, 'nav_profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(top: 8.h, bottom: 6.h),
          child: Row(
            children: [
              for (final (tab, icon, activeIcon, label) in _items)
                Expanded(
                  child: Semantics(
                    selected: tab == current,
                    button: true,
                    child: InkResponse(
                      onTap: () => context.read<MainTabCubit>().select(tab),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              tab == current ? activeIcon : icon,
                              size: 22.sp,
                              color: tab == current ? c.primary : const Color(0xFFA3AFB8),
                            ),
                            3.verticalSpace,
                            Text(
                              context.tr(label),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                                color: tab == current ? c.primary : const Color(0xFFA3AFB8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
