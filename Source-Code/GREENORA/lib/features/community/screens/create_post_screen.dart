import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/garden_photos.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../providers/community_provider.dart';
import '../../../providers/image_picker_provider.dart';
import '../../../services/image_picker_service.dart';

/// Fullscreen Create Post flow with title & description validation,
/// device-selected gardening photos, live image preview, cancel, and publish.
class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedTopic = 'Planting';
  SelectedImageData? _deviceImage;
  GardenPhoto? _curatedPhoto;
  bool _isPickingImage = false;

  static const List<String> _topics = [
    'Planting',
    'Harvest',
    'Tips',
  ];

  bool get _hasDraft =>
      _titleController.text.trim().isNotEmpty ||
      _descriptionController.text.trim().isNotEmpty ||
      _deviceImage != null ||
      _curatedPhoto != null;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);

    final picker = ref.read(imagePickerServiceProvider);
    try {
      final result = fromCamera
          ? await picker.pickFromCamera()
          : await picker.pickFromGallery();

      if (!mounted) return;
      if (result != null) {
        setState(() {
          _deviceImage = result;
          _curatedPhoto = null;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                fromCamera
                    ? 'Camera is unavailable on this device.'
                    : 'Could not open your photo gallery.',
              ),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _removeImage() {
    setState(() {
      _deviceImage = null;
      _curatedPhoto = null;
    });
  }

  Future<void> _handleCancel() async {
    if (!_hasDraft) {
      if (mounted) context.pop(false);
      return;
    }

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard post?'),
        content: const Text(
          'Your title, description, and selected photo will not be saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep Editing'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (shouldDiscard == true && mounted) {
      context.pop(false);
    }
  }

  void _handlePublish() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    ref.read(communityFeedProvider.notifier).addPost(
          title: _titleController.text,
          body: _descriptionController.text,
          topic: _selectedTopic,
          photo: _curatedPhoto,
          localImageBytes: _deviceImage?.bytes,
        );

    context.pop(true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Your post is now live in the Community feed!'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final hasImage = _deviceImage != null || _curatedPhoto != null;

    return Scaffold(
      appBar: AppBar(
        leading: TextButton(
          onPressed: _handleCancel,
          child: const Text('Cancel'),
        ),
        leadingWidth: 84,
        title: Text('Create Post', style: theme.textTheme.titleLarge),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: FilledButton(
              onPressed: _handlePublish,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              ),
              child: const Text('Publish'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                children: [
                  // Topic selector
                  Text('Topic', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final topic in _topics)
                        ChoiceChip(
                          label: Text(topic),
                          selected: _selectedTopic == topic,
                          onSelected: (_) =>
                              setState(() => _selectedTopic = topic),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Title field
                  TextFormField(
                    controller: _titleController,
                    maxLength: 80,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Post Title',
                      hintText: 'e.g., Fresh basil harvest from the balcony',
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Please enter a post title.';
                      }
                      if (trimmed.length < 3) {
                        return 'Title must be at least 3 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Description field
                  TextFormField(
                    controller: _descriptionController,
                    minLines: 4,
                    maxLines: 7,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      alignLabelWithHint: true,
                      hintText:
                          'Share what you planted, learned, or harvested today...',
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Please write a description for your post.';
                      }
                      if (trimmed.length < 10) {
                        return 'Description must be at least 10 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Device photo picker section
                  Row(
                    children: [
                      Text(
                        'Gardening Photo',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '(Optional)',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  if (hasImage)
                    _ImagePreviewCard(
                      deviceImage: _deviceImage,
                      curatedPhoto: _curatedPhoto,
                      onRemove: _removeImage,
                      onChange: () => _pickImage(fromCamera: false),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: palette.creamSurface,
                        borderRadius: AppSpacing.cardRadius,
                        border: Border.all(
                          color: palette.border,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: AppSpacing.huge,
                            color: palette.terracottaAccent,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Add a photo from your device',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (_isPickingImage)
                            const Padding(
                              padding: EdgeInsets.all(AppSpacing.sm),
                              child: CircularProgressIndicator(),
                            )
                          else
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              alignment: WrapAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      _pickImage(fromCamera: false),
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(0, 44),
                                  ),
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Choose from Gallery'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => _pickImage(fromCamera: true),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 44),
                                  ),
                                  icon: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Take Photo'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),

                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Or pick a sample garden photo',
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 68,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: GardenPhotos.all.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final photo = GardenPhotos.all[index];
                        final isSelected = _curatedPhoto?.id == photo.id;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _deviceImage = null;
                            _curatedPhoto = isSelected ? null : photo;
                          }),
                          child: Container(
                            width: 68,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusSm),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.terracotta
                                    : palette.border,
                                width: isSelected ? 2.5 : 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: GreenoraImage(
                              networkUrl: photo.networkUrl,
                              fallbackAsset: photo.assetPath,
                              fallbackIcon: photo.fallbackIcon,
                              memCacheWidth: 160,
                              semanticLabel: photo.title,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _handleCancel,
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _handlePublish,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Publish Post'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePreviewCard extends StatelessWidget {
  const _ImagePreviewCard({
    required this.deviceImage,
    required this.curatedPhoto,
    required this.onRemove,
    required this.onChange,
  });

  final SelectedImageData? deviceImage;
  final GardenPhoto? curatedPhoto;
  final VoidCallback onRemove;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = deviceImage?.name ?? curatedPhoto?.title ?? 'Selected photo';

    return Card(
      child: Column(
        children: [
          SizedBox(
            height: 220,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (deviceImage != null)
                  Image.memory(
                    deviceImage!.bytes,
                    fit: BoxFit.cover,
                    semanticLabel: 'Selected device photo preview',
                  )
                else if (curatedPhoto != null)
                  GreenoraImage(
                    networkUrl: curatedPhoto!.networkUrl,
                    fallbackAsset: curatedPhoto!.assetPath,
                    fallbackIcon: curatedPhoto!.fallbackIcon,
                    semanticLabel: curatedPhoto!.title,
                  ),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Material(
                    color: AppColors.white.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Remove photo',
                      onPressed: onRemove,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.darkCocoa,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                const Icon(Icons.image_outlined, size: 18),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: onChange,
                  child: const Text('Change'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
