import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../models/garden.dart';
import '../../../providers/gardens_provider.dart';
import '../../../providers/location_provider.dart';
import '../../../services/location_service.dart';

/// Interactive OpenStreetMap explorer with garden markers, zoom controls,
/// marker selection preview card, labelled sample coordinates, current-location
/// permission handling, and an offline-friendly Map/List toggle.
class GardensMapScreen extends ConsumerStatefulWidget {
  const GardensMapScreen({super.key});

  @override
  ConsumerState<GardensMapScreen> createState() => _GardensMapScreenState();
}

class _GardensMapScreenState extends ConsumerState<GardensMapScreen> {
  final MapController _mapController = MapController();

  static const LatLng _sampleCenter = LatLng(37.7755, -122.4110);
  static const double _defaultZoom = 13.0;
  static const double _minZoom = 3.0;
  static const double _maxZoom = 18.0;

  double _currentZoom = _defaultZoom;
  String? _selectedGardenId;
  bool _showListView = false;
  bool _locating = false;
  LatLng? _userLocation;
  LocationResult? _locationBanner;

  @override
  void initState() {
    super.initState();
    final gardens = ref.read(gardensProvider);
    if (gardens.isNotEmpty) {
      _selectedGardenId = gardens.first.id;
    }
  }

  void _zoomBy(double delta) {
    final next = (_currentZoom + delta).clamp(_minZoom, _maxZoom);
    final center = _tryCurrentCenter();
    setState(() => _currentZoom = next);
    _safeMove(center, next);
  }

  LatLng _tryCurrentCenter() {
    try {
      return _mapController.camera.center;
    } catch (_) {
      return _sampleCenter;
    }
  }

  void _safeMove(LatLng center, double zoom) {
    try {
      _mapController.move(center, zoom);
    } catch (_) {
      // MapController may not yet be attached during first frame/list view.
    }
  }

  void _fitAllGardens(List<Garden> gardens) {
    if (gardens.isEmpty) return;
    setState(() => _currentZoom = _defaultZoom);
    try {
      final bounds = LatLngBounds.fromPoints([
        for (final g in gardens) LatLng(g.latitude, g.longitude),
        ?_userLocation,
      ]);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(48, 96, 48, 220),
        ),
      );
    } catch (_) {
      _safeMove(_sampleCenter, _defaultZoom);
    }
  }

  void _selectGarden(Garden garden) {
    setState(() => _selectedGardenId = garden.id);
    _safeMove(LatLng(garden.latitude, garden.longitude), _currentZoom < 14 ? 14 : _currentZoom);
  }

  Future<void> _locateUser() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _locationBanner = null;
    });

    final service = ref.read(locationServiceProvider);
    final result = await service.fetchCurrentLocation();
    if (!mounted) return;

    setState(() {
      _locating = false;
      if (result.isGranted) {
        _userLocation = result.position;
        _currentZoom = 14.2;
        _safeMove(result.position!, _currentZoom);
      } else {
        _locationBanner = result;
      }
    });
  }

  Future<void> _openDirections(Garden garden) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${garden.latitude},${garden.longitude}',
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        AppSnackBar.show(
          context,
          'Could not open maps for ${garden.name}.',
          tone: SnackTone.error,
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(
          context,
          'Directions unavailable for ${garden.name}.',
          tone: SnackTone.error,
        );
      }
    }
  }

  String _formatCoords(Garden garden) {
    return 'Sample: ${garden.latitude.toStringAsFixed(4)}, ${garden.longitude.toStringAsFixed(4)}';
  }

  String _displayDistance(Garden garden, LocationService service) {
    if (_userLocation != null) {
      final km = service.distanceKm(
        _userLocation!,
        LatLng(garden.latitude, garden.longitude),
      );
      return '${km.toStringAsFixed(1)} km away';
    }
    return '${garden.distanceKm.toStringAsFixed(1)} km (sample)';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final gardens = ref.watch(gardensProvider);
    final locationService = ref.watch(locationServiceProvider);

    final selectedGarden = gardens.isEmpty
        ? null
        : gardens.firstWhere(
            (g) => g.id == _selectedGardenId,
            orElse: () => gardens.first,
          );

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Garden Map', style: theme.textTheme.headlineSmall),
        actions: [
          IconButton(
            tooltip: _showListView ? 'Show map view' : 'Show list view',
            onPressed: () => setState(() => _showListView = !_showListView),
            icon: Icon(
              _showListView ? Icons.map_outlined : Icons.list_alt_rounded,
            ),
          ),
        ],
      ),
      body: _showListView
          ? _GardensListView(
              gardens: gardens,
              selectedId: selectedGarden?.id,
              formatCoords: _formatCoords,
              formatDistance: (g) => _displayDistance(g, locationService),
              onSelect: (g) => context.push(AppRoutes.gardenDetailPath(g.id)),
            )
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _sampleCenter,
                    initialZoom: _defaultZoom,
                    minZoom: _minZoom,
                    maxZoom: _maxZoom,
                    onPositionChanged: (position, _) {
                      if (position.zoom != _currentZoom) {
                        _currentZoom = position.zoom;
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.greenora.greenora',
                      errorTileCallback: (tile, error, stackTrace) {},
                    ),
                    MarkerLayer(
                      markers: [
                        for (final garden in gardens)
                          Marker(
                            point: LatLng(garden.latitude, garden.longitude),
                            width: 148,
                            height: 64,
                            alignment: Alignment.topCenter,
                            child: _GardenMarkerPin(
                              name: garden.name,
                              isSelected: garden.id == selectedGarden?.id,
                              onTap: () => _selectGarden(garden),
                            ),
                          ),
                        if (_userLocation != null)
                          Marker(
                            point: _userLocation!,
                            width: 28,
                            height: 28,
                            child: const _UserLocationDot(),
                          ),
                      ],
                    ),
                  ],
                ),

                // Top sample coordinates pill & permission status banner
                Positioned(
                  top: AppSpacing.md,
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.94),
                          borderRadius: AppSpacing.chipRadius,
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: AppColors.mutedPlum,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                'Labelled sample coordinates · OpenStreetMap',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.darkCocoa,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_locationBanner != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _LocationStatusBanner(
                          result: _locationBanner!,
                          onDismiss: () =>
                              setState(() => _locationBanner = null),
                          onOpenSettings: () =>
                              locationService.openAppSettings(),
                        ),
                      ],
                    ],
                  ),
                ),

                // Right-side zoom & location controls
                Positioned(
                  right: AppSpacing.lg,
                  top: 112,
                  child: Column(
                    children: [
                      _MapControlButton(
                        tooltip: 'Zoom in',
                        icon: Icons.add_rounded,
                        onPressed: () => _zoomBy(1),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _MapControlButton(
                        tooltip: 'Zoom out',
                        icon: Icons.remove_rounded,
                        onPressed: () => _zoomBy(-1),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _MapControlButton(
                        tooltip: 'Fit all gardens',
                        icon: Icons.fit_screen_rounded,
                        onPressed: () => _fitAllGardens(gardens),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _MapControlButton(
                        tooltip: 'Use current location',
                        icon: _locating
                            ? null
                            : _userLocation != null
                                ? Icons.my_location_rounded
                                : Icons.location_searching_rounded,
                        isHighlighted: _userLocation != null,
                        onPressed: _locateUser,
                      ),
                    ],
                  ),
                ),

                // Bottom selected garden preview card
                if (selectedGarden != null)
                  Positioned(
                    left: AppSpacing.lg,
                    right: AppSpacing.lg,
                    bottom: AppSpacing.lg,
                    child: SafeArea(
                      top: false,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: _SelectedGardenCard(
                            garden: selectedGarden,
                            coordLabel: _formatCoords(selectedGarden),
                            distanceLabel: _displayDistance(
                              selectedGarden,
                              locationService,
                            ),
                            onDetails: () => context.push(
                              AppRoutes.gardenDetailPath(selectedGarden.id),
                            ),
                            onDirections: () => _openDirections(selectedGarden),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _GardenMarkerPin extends StatelessWidget {
  const _GardenMarkerPin({
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shortName = name.split(' ').take(2).join(' ');

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.darkCocoa
                  : AppColors.white.withValues(alpha: 0.94),
              borderRadius: AppSpacing.chipRadius,
              border: Border.all(
                color: isSelected ? AppColors.darkCocoa : AppColors.borderLight,
              ),
            ),
            child: Text(
              shortName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.white : AppColors.darkCocoa,
              ),
            ),
          ),
          const SizedBox(height: 2),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: isSelected ? 36 : 30,
            height: isSelected ? 36 : 30,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.terracotta : AppColors.mutedPlum,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkCocoa.withValues(alpha: 0.28),
                  blurRadius: isSelected ? 10 : 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.yard_rounded,
              color: AppColors.white,
              size: isSelected ? 18 : 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserLocationDot extends StatelessWidget {
  const _UserLocationDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.terracotta.withValues(alpha: 0.24),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: AppColors.terracotta,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white, width: 2.5),
        ),
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.tooltip,
    required this.onPressed,
    this.icon,
    this.isHighlighted = false,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<GreenoraPalette>()!;

    return Material(
      color: isHighlighted ? AppColors.terracotta : AppColors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 44,
            height: 44,
            child: icon == null
                ? Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: palette.terracottaAccent,
                      ),
                    ),
                  )
                : Icon(
                    icon,
                    size: 22,
                    color:
                        isHighlighted ? AppColors.white : AppColors.darkCocoa,
                  ),
          ),
        ),
      ),
    );
  }
}

class _LocationStatusBanner extends StatelessWidget {
  const _LocationStatusBanner({
    required this.result,
    required this.onDismiss,
    required this.onOpenSettings,
  });

  final LocationResult result;
  final VoidCallback onDismiss;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: palette.plumContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 18,
            color: theme.colorScheme.tertiary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              result.message ?? 'Location unavailable.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          if (result.status == LocationStatus.deniedForever)
            TextButton(
              onPressed: onOpenSettings,
              child: const Text('Settings'),
            ),
          IconButton(
            tooltip: 'Dismiss location message',
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 16),
          ),
        ],
      ),
    );
  }
}

class _SelectedGardenCard extends StatelessWidget {
  const _SelectedGardenCard({
    required this.garden,
    required this.coordLabel,
    required this.distanceLabel,
    required this.onDetails,
    required this.onDirections,
  });

  final Garden garden;
  final String coordLabel;
  final String distanceLabel;
  final VoidCallback onDetails;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                GreenoraImage(
                  networkUrl: garden.photo.networkUrl,
                  fallbackAsset: garden.photo.assetPath,
                  fallbackIcon: garden.photo.fallbackIcon,
                  width: 72,
                  height: 72,
                  memCacheWidth: 220,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  semanticLabel: garden.name,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        garden.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${garden.category.label} · $distanceLabel',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        coordLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.terracottaAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDirections,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    icon: const Icon(Icons.directions_rounded, size: 18),
                    label: const Text('Directions'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onDetails,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('View Details'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GardensListView extends StatelessWidget {
  const _GardensListView({
    required this.gardens,
    required this.selectedId,
    required this.formatCoords,
    required this.formatDistance,
    required this.onSelect,
  });

  final List<Garden> gardens;
  final String? selectedId;
  final String Function(Garden) formatCoords;
  final String Function(Garden) formatDistance;
  final ValueChanged<Garden> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return ListView.separated(
      padding: AppSpacing.screenPadding,
      itemCount: gardens.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final garden = gardens[index];
        final isSelected = garden.id == selectedId;
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.cardRadius,
            side: BorderSide(
              color: isSelected ? AppColors.terracotta : palette.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            leading: GreenoraImage(
              networkUrl: garden.photo.networkUrl,
              fallbackAsset: garden.photo.assetPath,
              fallbackIcon: garden.photo.fallbackIcon,
              width: 56,
              height: 56,
              memCacheWidth: 180,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            title: Text(garden.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatDistance(garden)),
                Text(
                  formatCoords(garden),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: palette.terracottaAccent,
                  ),
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => onSelect(garden),
          ),
        );
      },
    );
  }
}
