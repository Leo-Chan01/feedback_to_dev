import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/projects/domain/entities/project_entity.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:intl/intl.dart';

class ProjectDetailHeroCard extends StatelessWidget {
  const ProjectDetailHeroCard({required this.project, super.key});

  final ProjectEntity project;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isActive = project.status == 'active';
    final statusColor = isActive ? colorScheme.primary : colorScheme.secondary;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Text(
                  context.l10n.projectDetailOverviewTitle,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 7.h,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  isActive
                      ? context.l10n.projectsStatusActive
                      : context.l10n.projectsStatusArchived,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          14.vertSpacing,
          Text(
            project.name,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          10.vertSpacing,
          Text(
            project.description ?? context.l10n.projectDetailNoDescription,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          20.vertSpacing,
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: [
              ProjectDetailMetaChip(
                label: context.l10n.projectDetailStatusLabel,
                value: isActive
                    ? context.l10n.projectsStatusActive
                    : context.l10n.projectsStatusArchived,
              ),
              ProjectDetailMetaChip(
                label: context.l10n.projectDetailCreatedLabel,
                value: project.createdAt == null
                    ? context.l10n.projectsCreatedUnknown
                    : DateFormat('MMM d, yyyy').format(project.createdAt!),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProjectDetailMetaChip extends StatelessWidget {
  const ProjectDetailMetaChip({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          4.vertSpacing,
          Text(
            value,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
