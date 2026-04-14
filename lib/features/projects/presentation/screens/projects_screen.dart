import 'dart:async';

import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/projects/presentation/provider/projects_provider.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/add_project_dialog.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/project_card.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/projects_empty_state.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/projects_header_card.dart';
import 'package:feedback_to_vfd/features/users/presentation/provider/auth_provider.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:provider/provider.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  static const String path = '/projects';
  static const String name = 'ProjectsScreen';

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(context.read<ProjectsProvider>().loadProjects());
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.read<AuthProvider>().currentUser?.role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.projectsTitle),
      ),
      body: SafeArea(
        child: Consumer<ProjectsProvider>(
          builder: (context, projectsProvider, _) {
            if (projectsProvider.isLoading &&
                projectsProvider.projects.isEmpty) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            if (projectsProvider.projects.isEmpty) {
              return ProjectsEmptyState(
                isAdmin: isAdmin,
                onCreateProject: () {
                  unawaited(_showAddProjectDialog(context));
                },
              );
            }

            return RefreshIndicator.adaptive(
              onRefresh: () => projectsProvider.loadProjects(),
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
                children: [
                  ProjectsHeaderCard(
                    projectCount: projectsProvider.projects.length,
                    isAdmin: isAdmin,
                    onCreateProject: () {
                      unawaited(_showAddProjectDialog(context));
                    },
                  ),
                  20.vertSpacing,
                  ...projectsProvider.projects.map(
                    (project) => ProjectCard(project: project),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showAddProjectDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => const AddProjectDialog(),
    );
  }
}
