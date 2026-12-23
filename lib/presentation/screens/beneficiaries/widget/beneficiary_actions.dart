import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/domain/rules/nickname_validator.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/screens/top_up/top_up_launcher.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/widgets/app_bottom_sheet.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/app_text_field.dart';
import 'package:financehouse/presentation/widgets/beneficiary_avatar.dart';
import 'package:financehouse/presentation/widgets/card_list_item.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum _Action { topUp, edit, remove }

/// Design 2.5: top up, edit nickname, or remove (after a confirm dialog).
Future<void> showBeneficiaryActions(BuildContext context, BeneficiaryResponse beneficiary) async {
  final isOffline = context.read<ConnectivityCubit>().state.isOffline;
  final action = await showAppBottomSheet<_Action>(
    context,
    builder: (sheetContext) => _ActionsSheet(beneficiary: beneficiary, isOffline: isOffline),
  );
  if (action == null || !context.mounted) return;

  final bloc = context.read<BeneficiariesBloc>();
  switch (action) {
    case _Action.topUp:
      TopUpLauncher.start(context, beneficiary: beneficiary);
    case _Action.edit:
      final nickname = await showAppBottomSheet<String>(
        context,
        builder: (_) => _EditNicknameSheet(initial: beneficiary.nickname),
      );
      if (nickname != null && nickname.trim() != beneficiary.nickname) {
        bloc.add(UpdateBeneficiaryNicknameEvent(id: beneficiary.id, nickname: nickname));
      }
    case _Action.remove:
      final confirmed = await showConfirmDialog(
        context,
        title: context.tr('remove_beneficiary_title'),
        message: context.tr('remove_beneficiary_message', namedArgs: {'name': beneficiary.nickname}),
        confirmLabel: context.tr('remove'),
        cancelLabel: context.tr('cancel'),
        isDestructive: true,
      );
      if (confirmed) bloc.add(RemoveBeneficiaryEvent(beneficiary.id));
  }
}

class _ActionsSheet extends StatelessWidget {
  final BeneficiaryResponse beneficiary;
  final bool isOffline;

  const _ActionsSheet({required this.beneficiary, required this.isOffline});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final actions = [
      (_Action.topUp, Icons.phone_iphone_rounded, context.tr('top_up'), c.primary),
      (_Action.edit, Icons.edit_outlined, context.tr('edit_nickname'), c.primary),
      (_Action.remove, Icons.delete_outline_rounded, context.tr('remove_beneficiary'), c.error),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            BeneficiaryAvatar(name: beneficiary.nickname, colorSeed: beneficiary.id),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    beneficiary.nickname,
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    beneficiary.phoneNumber.formattedPhone,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 12.sp, color: c.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        16.verticalSpace,
        if (isOffline)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Text(
              context.tr('offline_action_disabled'),
              style: TextStyle(fontSize: 12.sp, color: c.muted),
            ),
          ),
        for (var i = 0; i < actions.length; i++)
          Opacity(
            opacity: isOffline ? 0.45 : 1,
            child: CardListItem(
              isFirst: i == 0,
              isLast: i == actions.length - 1,
              onTap: isOffline ? null : () => Navigator.pop(context, actions[i].$1),
              child: Row(
                children: [
                  Icon(actions[i].$2, size: 20, color: actions[i].$4),
                  12.horizontalSpace,
                  Text(
                    actions[i].$3,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: actions[i].$1 == _Action.remove ? c.error : c.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        14.verticalSpace,
        AppButton.ghost(text: context.tr('cancel'), onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}

class _EditNicknameSheet extends StatefulWidget {
  final String initial;

  const _EditNicknameSheet({required this.initial});

  @override
  State<_EditNicknameSheet> createState() => _EditNicknameSheetState();
}

class _EditNicknameSheetState extends State<_EditNicknameSheet> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.text;
    final error = NicknameValidator.validate(value);
    final length = NicknameValidator.length(value);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('edit_nickname'),
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
        ),
        14.verticalSpace,
        AppTextField(
          label: context.tr('nickname'),
          controller: _controller,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          inputFormatters: [LengthLimitingTextInputFormatter(40)],
          counter: '$length / ${NicknameValidator.maxLength}',
          counterIsError: error == NicknameError.tooLong,
          error: switch (error) {
            NicknameError.empty => context.tr('nickname_required'),
            NicknameError.tooLong => context.tr('nickname_too_long'),
            null => null,
          },
        ),
        AppButton(text: context.tr('save'), onPressed: error == null ? () => Navigator.pop(context, value.trim()) : null),
      ],
    );
  }
}
