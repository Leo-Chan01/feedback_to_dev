import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/users/domain/entities/user_entity.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:feedback_to_vfd/shared/widgets/global_snackbar.dart';
import 'package:flutter/services.dart';

class ProfileInfoPanel extends StatelessWidget {
  const ProfileInfoPanel({required this.user, super.key});

  final UserEntity user;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.profileDetailsTitle,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          16.vertSpacing,
          ProfileInfoRow(
            icon: Icons.badge_outlined,
            label: context.l10n.profileRoleLabel,
            value: user.role == 'admin'
                ? context.l10n.profileRoleAdmin
                : context.l10n.profileRoleClient,
          ),
          14.vertSpacing,
          GestureDetector(
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: user.accessId ?? ''));
              GlobalSnackBar.showSuccess(
                //
                // ignore: use_build_context_synchronously
                '${context.l10n.profileAccessIdCopied} ${user.accessId}',
              );
            },
            child: ProfileInfoRow(
              icon: Icons.key_outlined,
              label: context.l10n.profileAccessIdLabel,
              value: user.accessId ?? context.l10n.profileUnavailableValue,
            ),
          ),
          14.vertSpacing,
          ProfileInfoRow(
            icon: Icons.verified_user_outlined,
            label: context.l10n.profileStatusLabel,
            value: user.isActive == true
                ? context.l10n.profileStatusActive
                : context.l10n.profileStatusInactive,
          ),
        ],
      ),
    );
  }
}

class ProfileInfoRow extends StatelessWidget {
  const ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Row(
      children: [
        Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.22),
            ),
          ),
          child: Icon(icon, color: colorScheme.primary, size: 20.w),
        ),
        14.horizSpacing,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
        ),
      ],
    );
  }
}
