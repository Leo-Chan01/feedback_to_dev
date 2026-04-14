import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/projects/domain/entities/project_member_entity.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/project_member_tile.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';

class ProjectMembersSection extends StatelessWidget {
  const ProjectMembersSection({
    required this.members,
    required this.isLoading,
    required this.canAssign,
    required this.onAssign,
    super.key,
  });

  final List<ProjectMemberEntity> members;
  final bool isLoading;
  final bool canAssign;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: context.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.projectDetailMembersTitle(members.length),
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (canAssign)
                TextButton(
                  onPressed: onAssign,
                  child: Text(context.l10n.projectDetailAssignAction),
                ),
            ],
          ),
          8.vertSpacing,
          Text(
            context.l10n.projectDetailMembersSubtitle,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          18.vertSpacing,
          if (isLoading && members.isEmpty)
            const Center(child: CircularProgressIndicator.adaptive())
          else if (members.isEmpty)
            ProjectMembersEmptyState(
              canAssign: canAssign,
              onAssign: onAssign,
            )
          else
            Column(
              children: members
                  .map((member) => ProjectMemberTile(member: member))
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class ProjectMembersEmptyState extends StatelessWidget {
  const ProjectMembersEmptyState({
    required this.canAssign,
    required this.onAssign,
    super.key,
  });

  final bool canAssign;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.people_outline_rounded,
            size: 34.w,
            color: context.colorScheme.primary,
          ),
          14.vertSpacing,
          Text(
            context.l10n.projectDetailEmptyMembersTitle,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          8.vertSpacing,
          Text(
            canAssign
                ? context.l10n.projectDetailEmptyMembersAdminDescription
                : context.l10n.projectDetailEmptyMembersClientDescription,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          if (canAssign) ...[
            18.vertSpacing,
            ElevatedButton(
              onPressed: onAssign,
              child: Text(context.l10n.projectDetailAssignAction),
            ),
          ],
        ],
      ),
    );
  }
}
