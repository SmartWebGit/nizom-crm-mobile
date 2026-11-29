import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

import 'profile_icon_tile.dart';
import 'profile_sheet_error.dart';
import 'profile_sheet_frame.dart';

/// Modal bottom sheet for updating the user's profile picture via
/// `PUT /api/User/profile-picture` (multipart/form-data, field `profilePicture`).
/// Matches the web's `UpdateProfilePictureModal`.
class UpdateProfilePictureSheet extends ConsumerStatefulWidget {
  const UpdateProfilePictureSheet({
    super.key,
    this.picker,
    this.currentImageUrl,
    this.userName = '',
  });

  /// 5 megabytes limit in bytes (web validation: max 5MB).
  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  final ImagePicker? picker;
  final String? currentImageUrl;
  final String userName;

  static Future<bool> show(
    BuildContext context, {
    ImagePicker? picker,
    String? currentImageUrl,
    String userName = '',
  }) async {
    final updated = await showAppSheet<bool>(
      context,
      builder: (_) => UpdateProfilePictureSheet(
        picker: picker,
        currentImageUrl: currentImageUrl,
        userName: userName,
      ),
    );
    return updated ?? false;
  }

  @override
  ConsumerState<UpdateProfilePictureSheet> createState() =>
      _UpdateProfilePictureSheetState();
}

class _UpdateProfilePictureSheetState
    extends ConsumerState<UpdateProfilePictureSheet> {
  late final ImagePicker _picker;

  /// Side of the picked photo.
  static const double _previewSize = 112;

  Uint8List? _previewBytes;
  String? _fileName;
  bool _submitting = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _picker = widget.picker ?? ImagePicker();
  }

  String _errorMessage(AppLocalizations l10n, Object error) {
    if (error is String) return error;
    if (error is! ApiException) return l10n.updateProfilePictureError;
    return switch (error.kind) {
      ApiErrorKind.noConnection => l10n.errorNoConnection,
      ApiErrorKind.tooManyRequests => l10n.errorTooManyRequests,
      ApiErrorKind.server => l10n.errorServer,
      ApiErrorKind.badGateway => l10n.errorBadGateway,
      ApiErrorKind.serviceUnavailable => l10n.errorServiceUnavailable,
      ApiErrorKind.forbidden => l10n.errorForbidden,
      _ => l10n.updateProfilePictureError,
    };
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _error = null);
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
        if (mounted) {
          setState(() {
            _error = context.l10n.photoFileSizeExceeded;
          });
        }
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
    } catch (e) {
      if (mounted) {
        setState(() => _error = e);
      }
    }
  }

  Future<void> _upload() async {
    final bytes = _previewBytes;
    if (bytes == null || _submitting) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final multipart = MultipartFile.fromBytes(
        bytes,
        filename: _fileName ?? 'avatar.jpg',
      );
      await ref.read(userRepositoryProvider).updateProfilePicture(multipart);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = _error;
    final hasPreview = _previewBytes != null;

    return ProfileSheetFrame(
      title: l10n.profileChangePhoto,
      subtitle: l10n.updateProfilePictureHint,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            ProfileSheetError(message: _errorMessage(l10n, error)),
            const SizedBox(height: AppSpacing.s3),
          ],
          if (hasPreview) ...[
            Center(
              child: ClipRRect(
                borderRadius: AppRadius.lgBorder,
                child: Image.memory(
                  _previewBytes!,
                  fit: BoxFit.cover,
                  width: _previewSize,
                  height: _previewSize,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.person_outline_rounded,
                    size: _previewSize,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: l10n.photoUpload,
              loading: _submitting,
              onPressed: (isReadOnly || _submitting) ? null : _upload,
            ),
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: l10n.cancel,
              variant: AppButtonVariant.outline,
              onPressed: _submitting
                  ? null
                  : () => setState(() {
                      _previewBytes = null;
                      _fileName = null;
                    }),
            ),
          ] else ...[
            // Stretch: a label that wraps to two lines must not make its card taller than the other.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _SourceCard(
                      icon: Icons.photo_camera_outlined,
                      label: l10n.photoSourceCamera,
                      onTap: isReadOnly
                          ? null
                          : () => _pickImage(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: _SourceCard(
                      icon: Icons.photo_library_outlined,
                      label: l10n.photoSourceGallery,
                      onTap: isReadOnly
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Take a photo" / "Pick from the gallery": a row-card with an icon over its words.
class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// `null` while the subscription is paused.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppTile.custom(
      onTap: onTap,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileIconTile(icon: icon),
            const SizedBox(height: AppSpacing.s2),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: onTap == null
                    ? theme.colorScheme.onSurfaceVariant
                    : null,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
