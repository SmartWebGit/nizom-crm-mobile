import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/profile_account_actions.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_picked_photo.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// Modal bottom sheet for updating a profile picture: by default the signed-in person's own via
/// `PUT /api/User/profile-picture` (multipart/form-data, field `profilePicture`), or anyone else's
/// through [upload] (the staff changing a student's photo). Matches the web's
/// `UpdateProfilePictureModal`.
class UpdateProfilePictureSheet extends ConsumerStatefulWidget {
  const UpdateProfilePictureSheet({
    super.key,
    this.picker,
    this.currentImageUrl,
    this.userName = '',
    this.upload,
    this.title,
  });

  /// 5 megabytes limit in bytes (web validation: max 5MB).
  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  final ImagePicker? picker;
  final String? currentImageUrl;
  final String userName;

  /// Sends the picked photo somewhere else than the person's own profile.
  final Future<void> Function(Uint8List bytes, String fileName)? upload;

  /// The sheet's title when the picture is not a person's photo ("Group picture").
  final String? title;

  static Future<bool> show(
    BuildContext context, {
    ImagePicker? picker,
    String? currentImageUrl,
    String userName = '',
    Future<void> Function(Uint8List bytes, String fileName)? upload,
    String? title,
  }) async {
    final updated = await showAppSheet<bool>(
      context,
      builder: (_) => UpdateProfilePictureSheet(
        picker: picker,
        currentImageUrl: currentImageUrl,
        userName: userName,
        upload: upload,
        title: title,
      ),
    );
    return updated ?? false;
  }

  @override
  ConsumerState<UpdateProfilePictureSheet> createState() =>
      _UpdateProfilePictureSheetState();
}

class _UpdateProfilePictureSheetState
    extends ConsumerState<UpdateProfilePictureSheet>
    with SheetSubmit<UpdateProfilePictureSheet> {
  late final ImagePicker _picker;

  /// Side of the photo in the sheet.
  static const double _photoSize = 112;

  Uint8List? _previewBytes;
  String? _fileName;

  @override
  void initState() {
    super.initState();
    _picker = widget.picker ?? ImagePicker();
  }

  Future<void> _pickImage(ImageSource source) async {
    clearSubmitError();
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (bytes.length > UpdateProfilePictureSheet.maxFileSizeBytes) {
        if (mounted) showSubmitError(context.l10n.photoFileSizeExceeded);
        return;
      }

      final name = picked.name.isNotEmpty
          ? picked.name
          : (picked.path.isNotEmpty
                ? picked.path.split(RegExp(r'[\\/]')).last
                : '');

      if (mounted) {
        setState(() {
          _previewBytes = bytes;
          _fileName = name.isNotEmpty ? name : 'avatar.jpg';
        });
      }
    } on Object catch (error) {
      // The camera or the gallery failed: the plate says the photo could not be changed.
      if (mounted) showSubmitError(error);
    }
  }

  /// Back to the choice of the source.
  void _dropPreview() {
    setState(() {
      _previewBytes = null;
      _fileName = null;
    });
    clearSubmitError();
  }

  Future<void> _upload() async {
    final bytes = _previewBytes;
    if (bytes == null) return;
    final fileName = _fileName ?? 'avatar.jpg';
    final upload = widget.upload;
    await submitAndClose(
      () => upload != null
          ? upload(bytes, fileName)
          : ref
                .read(profileAccountActionsProvider)
                .updatePhoto(bytes: bytes, fileName: fileName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    final preview = _previewBytes;

    return AppSheetFrame(
      title: widget.title ?? l10n.profileChangePhoto,
      subtitle: preview == null
          ? l10n.photoSheetSubtitle
          : l10n.photoPreviewSubtitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The photo as it is now, or the one just picked, in the same place and size.
          Center(
            child: preview == null
                ? UserAvatar(
                    name: widget.userName,
                    imageUrl: widget.currentImageUrl,
                    radius: _photoSize / 2,
                  )
                : ProfilePickedPhoto(bytes: preview, size: _photoSize),
          ),
          const SizedBox(height: AppSpacing.s4),
          if (error != null) ...[
            AppErrorPlate(
              // A file too big comes as our own text; anything else as a refusal.
              message: error is String
                  ? error
                  : formErrorMessage(
                      l10n,
                      error,
                      fallback: l10n.updateProfilePictureError,
                    ),
            ),
            const SizedBox(height: AppSpacing.s3),
          ],
          if (preview != null) ...[
            AppButton(
              label: l10n.photoUpload,
              icon: LucideIcons.check,
              loading: submitting,
              locked: isReadOnly,
              onPressed: submitting ? null : _upload,
            ),
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: l10n.photoPickAnother,
              variant: AppButtonVariant.outline,
              onPressed: submitting ? null : _dropPreview,
            ),
          ] else ...[
            ProfileRow(
              icon: LucideIcons.camera,
              title: l10n.photoSourceCamera,
              subtitle: l10n.photoSourceCameraHint,
              locked: isReadOnly,
              onTap: () => _pickImage(ImageSource.camera),
            ),
            const SizedBox(height: AppSpacing.s1h),
            ProfileRow(
              icon: LucideIcons.images,
              title: l10n.photoSourceGallery,
              subtitle: l10n.photoSourceGalleryHint,
              locked: isReadOnly,
              onTap: () => _pickImage(ImageSource.gallery),
            ),
          ],
        ],
      ),
    );
  }
}
