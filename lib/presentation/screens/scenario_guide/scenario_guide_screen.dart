import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/application/style/text_style.dart';
import 'package:financehouse/data/mock/mock_scenario.dart';
import 'package:financehouse/managers/app_settings_manager.dart';
import 'package:financehouse/presentation/screens/main/app_refresher.dart';
import 'package:financehouse/presentation/widgets/app_bottom_sheet.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/app_card.dart';
import 'package:financehouse/presentation/widgets/page_app_bar.dart';
import 'package:financehouse/presentation/widgets/status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One entry of the guide: what a scenario sets up, how to try it, and the
/// acceptance criterion it demonstrates. Texts live in assets/language under
/// `guide_<key>_*`.
class _GuideEntry {
  final String key;
  final MockScenario? scenario;
  final int steps;

  const _GuideEntry(this.key, this.scenario, this.steps);
}

const _entries = [
  _GuideEntry('default', MockScenario.defaultScenario, 3),
  _GuideEntry('verified', MockScenario.verified, 3),
  _GuideEntry('lowBalance', MockScenario.lowBalance, 2),
  _GuideEntry('fullBeneficiaries', MockScenario.fullBeneficiaries, 3),
  _GuideEntry('totalLimitReached', MockScenario.totalLimitReached, 2),
  _GuideEntry('empty', MockScenario.empty, 3),
  // Not a data scenario: the "Simulate offline" switch in Profile.
  _GuideEntry('offline', null, 3),
];

/// Explains every mock scenario to a reviewer: what it sets up, what to do
/// and what should happen.
class ScenarioGuideScreen extends StatefulWidget {
  const ScenarioGuideScreen({super.key});

  @override
  State<ScenarioGuideScreen> createState() => _ScenarioGuideScreenState();
}

class _ScenarioGuideScreenState extends State<ScenarioGuideScreen> {
  final AppSettingsManager _settings = getIt();

  Future<void> _use(MockScenario scenario) async {
    if (scenario == _settings.scenario) return;
    await _settings.setScenario(scenario);
    if (!mounted) return;
    setState(() {});
    showAppSnackBar(context, context.tr('scenario_switched', namedArgs: {'name': scenario.id}));
    await AppRefresher.refreshAll(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageAppBar(title: context.tr('scenario_guide')),
            Expanded(child: _list()),
          ],
        ),
      ),
    );
  }

  Widget _list() => ListView.separated(
    padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 24.h),
    itemCount: _entries.length + 1,
    separatorBuilder: (_, _) => 12.verticalSpace,
    itemBuilder: (context, index) {
      if (index == 0) {
        return Text(context.tr('guide_intro'), style: context.normal.copyWith(color: context.colors.muted));
      }
      final entry = _entries[index - 1];
      return _GuideCard(
        entry: entry,
        isCurrent: entry.scenario == _settings.scenario,
        onUse: entry.scenario == null ? null : () => _use(entry.scenario!),
      );
    },
  );
}

class _GuideCard extends StatelessWidget {
  final _GuideEntry entry;
  final bool isCurrent;
  final VoidCallback? onUse;

  const _GuideCard({required this.entry, required this.isCurrent, required this.onUse});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final k = 'guide_${entry.key}';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(context.tr('${k}_title'), style: context.large)),
              if (isCurrent) StatusChip(label: context.tr('guide_current'), tone: ChipTone.ok, icon: Icons.check_rounded),
            ],
          ),
          if (entry.scenario != null) Text(entry.scenario!.id, textDirection: TextDirection.ltr, style: context.small),
          10.verticalSpace,
          _Label(context.tr('guide_rule')),
          Text(context.tr('${k}_rule'), style: context.normal),
          10.verticalSpace,
          _Label(context.tr('guide_setup')),
          Text(context.tr('${k}_setup'), style: context.normal),
          10.verticalSpace,
          _Label(context.tr('guide_steps')),
          for (var i = 1; i <= entry.steps; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 20.w,
                    child: Text('$i.', style: context.smallBold.copyWith(color: c.primary)),
                  ),
                  Expanded(child: Text(context.tr('${k}_step_$i'), style: context.normal)),
                ],
              ),
            ),
          6.verticalSpace,
          _Label(context.tr('guide_expected')),
          Text(context.tr('${k}_expected'), style: context.normal),
          if (onUse != null && !isCurrent) ...[
            12.verticalSpace,
            AppButton.ghost(text: context.tr('guide_use'), icon: Icons.play_arrow_rounded, onPressed: onUse),
          ],
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 2.h),
    child: Text(text, style: context.smallBold.copyWith(color: context.colors.muted)),
  );
}
