import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_form.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_actions.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/picked_image_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New course" and "Edit course": the name, the months, the price a month, the description and
/// the status (as the web's form). A new course goes to one's own branch; a SuperAdmin's to the
/// branch picked in the profile. A new price counts for the students whose price is not locked yet
/// (`courses.md`, `PUT`).
class CourseFormSheet extends ConsumerStatefulWidget {
  const CourseFormSheet({super.key, this.course});

  /// The course to edit; `null` for a new one.
  final Course? course;

  static Future<void> create(BuildContext context) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => const CourseFormSheet(),
  );

  static Future<void> edit(BuildContext context, Course course) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => CourseFormSheet(course: course),
      );

  @override
  ConsumerState<CourseFormSheet> createState() => _CourseFormSheetState();
}

class _CourseFormSheetState extends ConsumerState<CourseFormSheet>
    with SheetSubmit<CourseFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.course?.name);
  late final _months = TextEditingController(
    text: widget.course?.durationInMonth?.toString(),
  );
  late final _price = TextEditingController(text: _priceText(widget.course));
  late final _description = TextEditingController(
    text: widget.course?.description,
  );
  late GroupStatus _status = widget.course?.status ?? GroupStatus.active;
  PickedFile? _image;

  /// 1500.0 from the server reads "1 500" in the field.
  static String? _priceText(Course? course) {
    final price = course?.price;
    return price == null ? null : formatAmountInput(price);
  }

  @override
  void dispose() {
    _name.dispose();
    _months.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit(int? centerId) async {
    if (!validateForm(_formKey)) return;
    final months = CourseFormRules.parseDuration(_months.text);
    final price = CourseFormRules.parsePrice(_price.text);
    if (months == null || price == null) return;
    final form = CourseForm(
      name: _name.text,
      description: _description.text,
      durationInMonth: months,
      price: price,
      status: _status,
      image: _image,
    );
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final course = widget.course;
    final actions = ref.read(courseActionsProvider);
    await submitAndClose(() async {
      if (course == null) {
        await actions.create(form, centerId: centerId);
        messenger.showSuccess(l10n.coursesCreated);
      } else {
        await actions.update(
          course.id,
          form,
          centerId: course.centerId ?? centerId,
        );
        messenger.showSuccess(l10n.studentSaved);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final course = widget.course;
    final isNew = course == null;
    final centerId = ref.watch(effectiveCenterIdProvider);
    final noBranch = isNew && centerId == null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly && !noBranch;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [
        _name.text,
        _months.text,
        _price.text,
        _description.text,
        _status,
        _image,
      ],
      child: AppSheetFrame(
        title: isNew ? l10n.coursesCreateTitle : l10n.coursesEditTitle,
        subtitle: isNew ? null : course.name,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (noBranch) ...[
                AppErrorPlate(message: l10n.coursesNoBranch),
                gap,
              ],
              AppTextField(
                controller: _name,
                label: l10n.coursesFieldName,
                hint: l10n.coursesFieldNameHint,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(CourseFormRules.nameMax),
                ],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => CourseFormRules.validName(value ?? '')
                    ? null
                    : l10n.coursesFieldNameMissing,
              ),
              gap,
              AppTextField(
                controller: _months,
                label: l10n.coursesFieldMonths,
                hint: l10n.coursesFieldMonthsHint,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    CourseFormRules.parseDuration(value ?? '') != null
                    ? null
                    : l10n.coursesFieldMonthsInvalid,
              ),
              gap,
              AppTextField(
                controller: _price,
                label: l10n.coursesFieldPrice,
                hint: '450',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: const [AmountInputFormatter()],
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    CourseFormRules.parsePrice(value ?? '') != null
                    ? null
                    : l10n.coursesFieldPriceInvalid,
              ),
              gap,
              AppTextField(
                controller: _description,
                label: l10n.coursesFieldDescription,
                hint: l10n.fieldOptional,
                enabled: enabled,
                minLines: 2,
                maxLines: 4,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    CourseFormRules.descriptionMax,
                  ),
                ],
                onChanged: (_) => clearSubmitError(),
              ),
              gap,
              PickedImageField(
                label: l10n.courseImageLabel,
                emptyText: l10n.courseImageNone,
                pickText: l10n.courseImagePick,
                removeText: l10n.courseImageRemove,
                value: _image,
                enabled: enabled,
                onChanged: (file) {
                  setState(() => _image = file);
                  clearSubmitError();
                },
              ),
              gap,
              AppChoiceChips<GroupStatus>(
                label: l10n.filterStatus,
                options: [
                  for (final status in GroupStatus.values)
                    AppSelectOption(value: status, label: status.label(l10n)),
                ],
                value: _status,
                enabled: enabled,
                onChanged: (status) {
                  setState(() => _status = status);
                  clearSubmitError();
                },
              ),
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: isNew
                        ? l10n.coursesCreateError
                        : l10n.coursesEditError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: isNew
                    ? l10n.coursesCreateSubmit
                    : l10n.studentSaveSubmit,
                loading: submitting,
                locked: isReadOnly,
                onPressed: noBranch || submitting
                    ? null
                    : () => _submit(centerId),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
