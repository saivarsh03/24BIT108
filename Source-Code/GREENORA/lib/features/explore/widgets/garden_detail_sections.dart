import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../models/garden.dart';

/// Facilities grid displayed inside Garden Details.
class GardenFacilitiesSection extends StatelessWidget {
  const GardenFacilitiesSection({
    super.key,
    required this.facilities,
  });

  final List<GardenFacility> facilities;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final facility in facilities)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  facility.icon,
                  size: 18,
                  color: palette.terracottaAccent,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  facility.label,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Recurring activities and workshops list for a garden.
class GardenActivitiesSection extends StatelessWidget {
  const GardenActivitiesSection({
    super.key,
    required this.activities,
  });

  final List<GardenActivity> activities;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < activities.length; i++) ...[
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: palette.plumContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(
                  activities[i].icon,
                  size: 20,
                  color: theme.colorScheme.tertiary,
                ),
              ),
              title: Text(activities[i].title),
              subtitle: Text(activities[i].schedule),
            ),
            if (i != activities.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}

/// Horizontal preview of featured community members.
class GardenMembersSection extends StatelessWidget {
  const GardenMembersSection({
    super.key,
    required this.members,
    required this.totalCount,
    required this.isUserJoined,
  });

  final List<GardenMember> members;
  final int totalCount;
  final bool isUserJoined;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$totalCount active members',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (isUserJoined) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.plumContainer,
                      borderRadius: AppSpacing.chipRadius,
                    ),
                    child: Text(
                      'You joined',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.tertiary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 98,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: members.length + (isUserJoined ? 1 : 0),
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, index) {
                  final isYou = isUserJoined && index == 0;
                  final member = isYou
                      ? const GardenMember(name: 'You', role: 'Member')
                      : members[index - (isUserJoined ? 1 : 0)];
                  return SizedBox(
                    width: 68,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: isYou
                              ? AppColors.terracotta
                              : palette.peachContainer,
                          child: Text(
                            isYou ? 'Y' : member.initials,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: isYou
                                  ? AppColors.white
                                  : palette.terracottaAccent,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          member.name.split(' ').first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          member.role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
