import 'dart:async';

import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/projects/presentation/provider/projects_provider.dart';
import 'package:feedback_to_vfd/features/users/domain/entities/user_entity.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:provider/provider.dart';

class AssignMemberDialog extends StatefulWidget {
  const AssignMemberDialog({required this.projectId, super.key});
  final String projectId;

  @override
  State<AssignMemberDialog> createState() => _AssignMemberDialogState();
}

class _AssignMemberDialogState extends State<AssignMemberDialog> {
  UserEntity? _selectedUser;
  String _selectedRole = 'client';
  final List<String> _roles = ['client', 'manager', 'viewer'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(context.read<ProjectsProvider>().loadAllClients());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Consumer<ProjectsProvider>(
        builder: (context, provider, _) {
          final colorScheme = context.colorScheme;

          return Container(
            padding: EdgeInsets.all(22.w),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                    context.l10n.projectDetailAssignAction,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                14.vertSpacing,
                Text(
                  context.l10n.assignDialogTitle,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                8.vertSpacing,
                Text(
                  context.l10n.assignDialogSubtitle,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                20.vertSpacing,
                if (provider.isLoading && provider.allClients.isEmpty)
                  SizedBox(
                    height: 120.h,
                    child: Center(
                      child: CircularProgressIndicator.adaptive(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colorScheme.primary,
                        ),
                      ),
                    ),
                  )
                else ...[
                  Text(
                    context.l10n.assignDialogClientLabel,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  8.vertSpacing,
                  DropdownButtonFormField<UserEntity>(
                    initialValue: _selectedUser,
                    items: provider.allClients.map((user) {
                      return DropdownMenuItem<UserEntity>(
                        value: user,
                        child: Text(
                          user.name ??
                              user.email ??
                              context.l10n.assignDialogUnknownUser,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedUser = value),
                    decoration: const InputDecoration(),
                  ),
                  16.vertSpacing,
                  Text(
                    context.l10n.assignDialogRoleLabel,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  8.vertSpacing,
                  DropdownButtonFormField<String>(
                    initialValue: _selectedRole,
                    items: _roles.map((role) {
                      return DropdownMenuItem<String>(
                        value: role,
                        child: Text(_roleLabel(context, role)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedRole = value!);
                    },
                    decoration: const InputDecoration(),
                  ),
                ],
                24.vertSpacing,
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(context.l10n.assignDialogCancel),
                      ),
                    ),
                    12.horizSpacing,
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _selectedUser == null
                            ? null
                            : () async {
                                await context
                                    .read<ProjectsProvider>()
                                    .assignMember(
                                      widget.projectId,
                                      _selectedUser!.id!,
                                      _selectedRole,
                                    );
                                if (context.mounted) {
                                  Navigator.pop(context);
                                }
                              },
                        child: Text(context.l10n.assignDialogAssign),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _roleLabel(BuildContext context, String role) {
    switch (role) {
      case 'manager':
        return context.l10n.assignDialogRoleManager;
      case 'viewer':
        return context.l10n.assignDialogRoleViewer;
      default:
        return context.l10n.assignDialogRoleClient;
    }
  }
}
