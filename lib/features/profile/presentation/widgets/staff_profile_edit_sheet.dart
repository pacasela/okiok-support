import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/auth_models.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/oki_button.dart';
import '../../../../core/widgets/oki_feedback.dart';
import '../../../../core/widgets/oki_fields.dart';
import '../../../../core/widgets/oki_image.dart';
import '../../../../core/widgets/oki_sheet.dart';

/// Lets a staff member change their display name and avatar.
/// Both are visible to users in the support chat.
class StaffProfileEditSheet extends ConsumerStatefulWidget {
  const StaffProfileEditSheet({super.key, required this.user});

  final StaffUser user;

  @override
  ConsumerState<StaffProfileEditSheet> createState() => _StaffProfileEditSheetState();
}

class _StaffProfileEditSheetState extends ConsumerState<StaffProfileEditSheet> {
  late final _name = TextEditingController(text: widget.user.name);
  String? _avatarPath;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (picked != null && mounted) setState(() => _avatarPath = picked.path);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      showOkiToast(context, 'Укажите имя (минимум 2 символа)', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      String? avatarUrl;
      if (_avatarPath != null) avatarUrl = await repo.uploadImage(_avatarPath!);
      await repo.updateProfile(name: name, avatar: avatarUrl);
      await ref.read(authControllerProvider.notifier).refresh();
      if (!mounted) return;
      Navigator.of(context).pop();
      showOkiToast(context, 'Профиль обновлён');
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const OkiSheetHeader(
          title: 'Профиль сотрудника',
          subtitle: 'Имя и фото видны пользователям в поддержке',
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _avatarPath != null
                        ? ClipOval(
                            child: Image.file(
                              File(_avatarPath!),
                              width: 84,
                              height: 84,
                              fit: BoxFit.cover,
                            ),
                          )
                        : OkiAvatar(
                            imageUrl: widget.user.avatar,
                            name: widget.user.name,
                            size: 84,
                          ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: InkWell(
                        onTap: _pickAvatar,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: c.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.surface, width: 2),
                          ),
                          child: Icon(
                            Icons.photo_camera_outlined,
                            size: 15,
                            color: c.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: TextButton.icon(
                  onPressed: _pickAvatar,
                  icon: const Icon(Icons.image_outlined, size: 17),
                  label: const Text('Изменить фото'),
                ),
              ),
              const SizedBox(height: OkiSpacing.sm),
              OkiLabeledField(
                label: 'Имя',
                child: TextField(
                  controller: _name,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Как вас увидят пользователи',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
              ),
              Text(
                'Пользователи видят это имя и фотографию в чате обращения поддержки.',
                style: context.texts.bodySmall?.copyWith(color: c.muted),
              ),
              const SizedBox(height: OkiSpacing.lg),
              OkiButton(
                label: 'Сохранить',
                icon: Icons.save_rounded,
                loading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
