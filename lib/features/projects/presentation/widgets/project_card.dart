import 'dart:async';

import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/projects/domain/entities/project_entity.dart';
import 'package:feedback_to_vfd/features/projects/presentation/screens/project_detail_screen.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:intl/intl.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({required this.project, super.key});
  final ProjectEntity project;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isActive = project.status == 'active';

    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Material(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: () {
            unawaited(
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => ProjectDetailScreen(project: project),
                ),
              ),
            );
          },
          child: Padding(
            padding: EdgeInsets.all(18.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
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
                14.vertSpacing,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        project.name,
                        style: context.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    12.horizSpacing,
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 7.h,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: (isActive
                                  ? colorScheme.primary
                                  : colorScheme.secondary)
                              .withValues(alpha: 0.25),
                        ),
                        color: (isActive
                                ? colorScheme.primary
                                : colorScheme.secondary)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        isActive
                            ? context.l10n.projectsStatusActive
                            : context.l10n.projectsStatusArchived,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: isActive
                              ? colorScheme.primary
                              : colorScheme.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                12.vertSpacing,
                Text(
                  project.description ??
                      context.l10n.projectsDescriptionFallback,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                16.vertSpacing,
                Row(
                  children: [
                    Icon(
                      Icons.schedule_outlined,
                      size: 16.w,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    8.horizSpacing,
                    Expanded(
                      child: Text(
                        project.createdAt == null
                            ? context.l10n.projectsCreatedUnknown
                            : context.l10n.projectsCreatedLabel(
                                DateFormat('MMM d, yyyy').format(
                                  project.createdAt!,
                                ),
                              ),
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Container(
                      width: 34.w,
                      height: 34.w,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: colorScheme.primary,
                        size: 18.w,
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
