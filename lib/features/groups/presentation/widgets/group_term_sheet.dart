import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_actions.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// What the term sheet does to the group.
enum GroupTermAction {
  /// An active group runs some months longer.
  extend,

  /// A finished group comes back to its planned end, or some months longer when that has passed.
  reactivate,
}

/// "Extend the group" and "Bring back": both are about the months the group runs. Extending always
/// asks for the months; bringing back asks only if the person chooses to extend the term.
class GroupTermSheet extends ConsumerStatefulWidget {
  const GroupTermSheet({super.key, required this.group, required this.action});

  final Group group;
  final GroupTermAction action;

  static Future<void> show(
    BuildContext context,
    Group group,
    GroupTermAction action,
  ) => showAppSheet<bool>(
    context,
    builder: (_) => GroupTermSheet(group: group, action: action),
  );

  /// The longest step at once; a longer term is a second extension.
  static const maxMonths = 24;

  @override
  ConsumerState<GroupTermSheet> createState() => _GroupTermSheetState();
}

class _GroupTermSheetState extends ConsumerState<GroupTermSheet>
    with SheetSubmit<GroupTermSheet> {
  int _months = 1;

  /// Bringing back: extend the term too. On by default once the planned end has passed: the
  /// server would refuse to bring the group back without new months.
  late bool _extend = _endPassed;

  bool get _endPassed {
    final end = widget.group.endDate;
    final now = dushanbeNow();
    return end != null && end.isBefore(DateTime(now.year, now.month, now.day));
  }

  bool get _isExtend => widget.action == GroupTermAction.extend;

  Future<void> _submit() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(groupActionsProvider);
    final id = widget.group.id;
    await submitAndClose(() async {
      if (_isExtend) {
        await actions.extend(id, _months);
        messenger.showSuccess(l10n.groupExtended);
      } else {
        await actions.reactivate(id, months: _extend ? _months : null);
        messenger.showSuccess(l10n.groupReactivated);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final end = widget.group.endDate;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return AppSheetFrame(
      title: _isExtend ? l10n.groupExtendAction : l10n.groupReactivateAction,
      subtitle: _isExtend
          ? (end == null
                ? widget.group.name
                : l10n.groupExtendSubtitle(formatDate(end)))
          : l10n.groupReactivateSubtitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_isExtend) ...[
            AppChoiceChips<bool>(
              label: l10n.groupTermMonths,
              options: [
                AppSelectOption(value: false, label: l10n.groupReactivateKeep),
                AppSelectOption(value: true, label: l10n.groupReactivateExtend),
              ],
              value: _extend,
              enabled: enabled,
              onChanged: (extend) {
                _extend = extend;
                clearSubmitError();
              },
            ),
            gap,
          ],
          if (_isExtend || _extend)
            AppLabeledField(
              label: l10n.groupMonths,
              enabled: enabled,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppStepper(
                  value: _months,
                  min: 1,
                  max: GroupTermSheet.maxMonths,
                  onChanged: enabled
                      ? (months) {
                          _months = months;
                          clearSubmitError();
                        }
                      : null,
                ),
              ),
            ),
          if (error != null) ...[
            gap,
            AppErrorPlate(
              message: formReasonMessage(
                l10n,
                error,
                fallback: _isExtend
                    ? l10n.groupExtendError
                    : l10n.groupReactivateError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: _isExtend
                ? l10n.groupExtendSubmit
                : l10n.groupReactivateSubmit,
            loading: submitting,
            locked: isReadOnly,
            onPressed: submitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}
