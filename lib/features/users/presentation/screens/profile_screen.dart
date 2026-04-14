import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/users/presentation/provider/auth_provider.dart';
import 'package:feedback_to_vfd/features/users/presentation/widgets/profile_hero_card.dart';
import 'package:feedback_to_vfd/features/users/presentation/widgets/profile_info_panel.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String path = '/profile';
  static const String name = 'Profile';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.profileTitle),
        actions: [
          IconButton(
            onPressed: () => context.read<AuthProvider>().logout(),
            icon: Icon(
              Icons.logout_rounded,
              color: context.colorScheme.error,
            ),
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.currentUser;
          if (user == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Text(
                  context.l10n.profileNotLoggedIn,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyLarge,
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileHeroCard(user: user),
                // 20.vertSpacing,
                // Text(
                //   context.l10n.profileSubtitle,
                //   style: context.textTheme.bodyMedium?.copyWith(
                //     color: context.colorScheme.onSurfaceVariant,
                //     height: 1.4,
                //   ),
                // ),
                20.vertSpacing,
                ProfileInfoPanel(user: user),
                28.vertSpacing,
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.yfdRedPure,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      elevation: 0,
                    ),
                    onPressed: () => authProvider.logout(),
                    child: Text(context.l10n.profileLogout),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
