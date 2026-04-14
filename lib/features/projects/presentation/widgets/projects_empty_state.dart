import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';

class ProjectsEmptyState extends StatelessWidget {
  const ProjectsEmptyState({
    required this.isAdmin,
    required this.onCreateProject,
    super.key,
  });

  final bool isAdmin;
  final VoidCallback onCreateProject;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(28.w),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(28.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.folder_copy_outlined,
                  color: colorScheme.primary,
                  size: 34.w,
                ),
              ),
              20.vertSpacing,
              Text(
                context.l10n.projectsEmptyTitle,
                textAlign: TextAlign.center,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              10.vertSpacing,
              Text(
                isAdmin
                    ? context.l10n.projectsEmptyAdminDescription
                    : context.l10n.projectsEmptyClientDescription,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              if (isAdmin) ...[
                24.vertSpacing,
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
        ),
      ),
    );
  }
}
