import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';

class ProjectsHeaderCard extends StatelessWidget {
  const ProjectsHeaderCard({
    required this.projectCount,
    required this.isAdmin,
    required this.onCreateProject,
    super.key,
  });

  final int projectCount;
  final bool isAdmin;
  final VoidCallback onCreateProject;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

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
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999.r),
            ),
            child: Text(
              context.l10n.projectsCountLabel(projectCount),
              style: context.textTheme.labelLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          16.vertSpacing,
          Text(
            context.l10n.projectsTitle,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          8.vertSpacing,
          Text(
            isAdmin
                ? context.l10n.projectsAdminSubtitle
                : context.l10n.projectsClientSubtitle,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          if (isAdmin) ...[
            20.vertSpacing,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onCreateProject,
                child: Text(context.l10n.projectsCreateButton),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
