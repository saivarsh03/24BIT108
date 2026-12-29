import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../models/user_profile.dart';
import '../../../providers/image_picker_provider.dart';
import '../../../providers/profile_provider.dart';

/// Opens a modal sheet for editing profile details and selecting a profile photo.
Future<void> showEditProfileSheet(BuildContext context, UserProfile profile) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _EditProfileSheet(initialProfile: profile),
  );
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet({required this.initialProfile});

  final UserProfile initialProfile;

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _locationController;
  late final TextEditingController _emailController;
  Uint8List? _avatarBytes;
  bool _clearAvatar = false;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialProfile.name);
    _bioController = TextEditingController(text: widget.initialProfile.bio);
    _locationController =
        TextEditingController(text: widget.initialProfile.location);
    _emailController = TextEditingController(text: widget.initialProfile.email);
    _avatarBytes = widget.initialProfile.avatarBytes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required bool fromCamera}) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);

    try {
      final picker = ref.read(imagePickerServiceProvider);
      final selected = fromCamera
          ? await picker.pickFromCamera()
          : await picker.pickFromGallery();
      if (!mounted) return;
      if (selected != null) {
        setState(() {
          _avatarBytes = selected.bytes;
          _clearAvatar = false;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Could not select photo on this device.'),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref.read(userProfileProvider.notifier).updateProfile(
          name: _nameController.text,
          bio: _bioController.text,
          location: _locationController.text,
          email: _emailController.text,
          avatarBytes: _avatarBytes,
          clearAvatar: _clearAvatar,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Profile updated!')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('Edit Profile', style: theme.textTheme.headlineSmall),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Avatar & photo selection buttons
                Center(
                  child: _avatarBytes != null
                      ? ClipOval(
                          child: Image.memory(
                            _avatarBytes!,
                            width: 84,
                            height: 84,
                            fit: BoxFit.cover,
                            semanticLabel: 'Profile photo preview',
                          ),
                        )
                      : CircleAvatar(
                          radius: 42,
                          backgroundColor: palette.peachContainer,
                          child: Text(
                            widget.initialProfile.initials,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: palette.terracottaAccent,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (_isPicking)
                  const Center(child: CircularProgressIndicator())
                else
                  Wrap(
                    spacing: AppSpacing.sm,
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: () => _pickPhoto(fromCamera: false),
                        icon: const Icon(Icons.photo_library_outlined, size: 18),
                        label: const Text('Gallery'),
                      ),
                      TextButton.icon(
                        onPressed: () => _pickPhoto(fromCamera: true),
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Camera'),
                      ),
                      if (_avatarBytes != null)
                        TextButton.icon(
                          onPressed: () => setState(() {
                            _avatarBytes = null;
                            _clearAvatar = true;
                          }),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Remove'),
                        ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.md),

                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Please enter your name.';
                    if (trimmed.length < 2) {
                      return 'Name must be at least 2 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Neighborhood / Location',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty || !trimmed.contains('@')) {
                      return 'Please enter a valid email address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _bioController,
                  maxLines: 3,
                  maxLength: 180,
                  decoration: const InputDecoration(
                    labelText: 'Short Bio',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: const Text('Save Profile'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
