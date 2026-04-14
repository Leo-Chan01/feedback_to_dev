import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/users/domain/entities/user_entity.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';

class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({required this.user, super.key});

  final UserEntity user;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final displayName = user.name ?? context.l10n.profileAnonymousName;
    final displayEmail = user.email ?? context.l10n.profileAnonymousEmail;
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.profileTitle,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                8.vertSpacing,
                Text(
                  displayName,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                6.vertSpacing,
                Text(
                  displayEmail,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                16.vertSpacing,
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.24),
                    ),
                  ),
                  child: Text(
                    user.role == 'admin'
                        ? context.l10n.profileRoleAdmin
                        : context.l10n.profileRoleClient,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          18.horizSpacing,
          Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.24),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: context.textTheme.headlineMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
