import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/projects/domain/entities/project_member_entity.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';

class ProjectMemberTile extends StatelessWidget {
  const ProjectMemberTile({required this.member, super.key});

  final ProjectMemberEntity member;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final memberName = member.userName ?? context.l10n.assignDialogUnknownUser;
    final memberEmail =
        member.userEmail ?? context.l10n.profileUnavailableValue;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46.w,
            height: 46.w,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.22),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              memberName.isNotEmpty ? memberName[0].toUpperCase() : '?',
              style: context.textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          14.horizSpacing,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  memberName,
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                4.vertSpacing,
                Text(
                  memberEmail,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          12.horizSpacing,
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: _roleColor(context, member.role).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: _roleColor(context, member.role).withValues(alpha: 0.24),
              ),
            ),
            child: Text(
              _roleLabel(context, member.role),
              style: context.textTheme.labelLarge?.copyWith(
                color: _roleColor(context, member.role),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _roleColor(BuildContext context, String role) {
    final colorScheme = context.colorScheme;
    switch (role.toLowerCase()) {
      case 'manager':
        return colorScheme.primary;
      case 'viewer':
        return colorScheme.secondary;
      default:
        return colorScheme.tertiary;
    }
  }

  String _roleLabel(BuildContext context, String role) {
    switch (role.toLowerCase()) {
      case 'manager':
        return context.l10n.assignDialogRoleManager;
      case 'viewer':
        return context.l10n.assignDialogRoleViewer;
      default:
        return context.l10n.assignDialogRoleClient;
    }
  }
}
