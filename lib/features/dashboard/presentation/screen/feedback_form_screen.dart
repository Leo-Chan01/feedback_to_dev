import 'package:feedback_to_vfd/core/helpers/extensions/num_extension.dart';
import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/provider/feedback_provider.dart';
import 'package:feedback_to_vfd/features/projects/presentation/provider/projects_provider.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';
import 'package:provider/provider.dart';

class FeedbackFormScreen extends StatefulWidget {
  const FeedbackFormScreen({super.key});

  static const String path = '/feedback';
  static const String name = 'UnifiedFeedback';

  @override
  State<FeedbackFormScreen> createState() => _FeedbackFormScreenState();
}

class _FeedbackFormScreenState extends State<FeedbackFormScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? selectedProjectId;
  String selectedPriority = 'medium';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final projectsProvider = context.read<ProjectsProvider>();
      if (projectsProvider.projects.isEmpty) {
        projectsProvider.loadProjects();
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProjectsProvider, FeedbackProvider>(
      builder: (context, projectsProvider, feedbackProvider, child) {
        final projects = projectsProvider.projects;
        final effectiveProjectId =
            selectedProjectId ??
            (projects.isNotEmpty ? projects.first.id : null);

        return Scaffold(
          backgroundColor: AppColors.yfdBackgrundColor,
          appBar: AppBar(
            title: Text(
              'Report an issue',
              style: 18.w600.copyWith(color: AppColors.yfdWhite),
            ),
            backgroundColor: AppColors.yfdBackgrundColor,
            elevation: 0,
            centerTitle: false,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Project',
                    style: 14.w500.copyWith(color: AppColors.yfdDarkGrey03),
                  ),
                  8.vertSpacing,
                  if (projectsProvider.isLoading && projects.isEmpty)
                    const CircularProgressIndicator.adaptive()
                  else if (projects.isEmpty)
                    Text(
                      'No projects are assigned to your account yet.',
                      style: 14.w400.copyWith(color: AppColors.yfdDarkGrey03),
                    )
                  else
                    _buildDropdown<String>(
                      value: effectiveProjectId,
                      items: projects
                          .map(
                            (project) => DropdownMenuItem<String>(
                              value: project.id,
                              child: Text(
                                project.name,
                                style: 14.w500.copyWith(
                                  color: AppColors.yfdWhite,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedProjectId = value;
                        });
                      },
                    ),
                  24.vertSpacing,
                  Text(
                    'Issue title',
                    style: 14.w500.copyWith(color: AppColors.yfdDarkGrey03),
                  ),
                  8.vertSpacing,
                  _buildTextField(
                    controller: _titleController,
                    hintText: 'Example: Login button is unresponsive',
                    maxLines: 1,
                  ),
                  24.vertSpacing,
                  Text(
                    'Priority',
                    style: 14.w500.copyWith(color: AppColors.yfdDarkGrey03),
                  ),
                  8.vertSpacing,
                  _buildDropdown<String>(
                    value: selectedPriority,
                    items: const [
                      DropdownMenuItem(value: 'low', child: Text('Low')),
                      DropdownMenuItem(value: 'medium', child: Text('Medium')),
                      DropdownMenuItem(value: 'high', child: Text('High')),
                    ],
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        selectedPriority = value;
                      });
                    },
                  ),
                  24.vertSpacing,
                  Text(
                    'Description',
                    style: 14.w500.copyWith(color: AppColors.yfdDarkGrey03),
                  ),
                  8.vertSpacing,
                  _buildTextField(
                    controller: _descriptionController,
                    hintText:
                        'Describe what happened, what you expected, and how to reproduce it.',
                    maxLines: 6,
                  ),
                  40.vertSpacing,
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          feedbackProvider.isSubmitting ||
                              effectiveProjectId == null
                          ? null
                          : () => _submitFeedback(
                              context,
                              feedbackProvider,
                              effectiveProjectId,
                            ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.yfdPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 18.h),
                        elevation: 0,
                      ),
                      child: feedbackProvider.isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Submit Feedback',
                              style: 16.bold.copyWith(
                                color: AppColors.yfdWhite,
                              ),
                            ),
                    ),
                  ),
                  20.vertSpacing,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required int maxLines,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: 14.w400.copyWith(color: AppColors.yfdWhite),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: 14.w400.copyWith(color: AppColors.yfdLightGrey10),
        filled: true,
        fillColor: AppColors.yfdGrey06,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.yfdGrey04),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.yfdGrey04),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.yfdPrimary),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.yfdGrey06,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.yfdGrey04),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          dropdownColor: AppColors.yfdGrey06,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.yfdDarkGrey03,
          ),
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Future<void> _submitFeedback(
    BuildContext context,
    FeedbackProvider feedbackProvider,
    String projectId,
  ) async {
    if (_titleController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete the title and description.'),
        ),
      );
      return;
    }

    await feedbackProvider.createFeedback(
      projectId: projectId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: selectedPriority,
    );

    if (!mounted) {
      return;
    }

    _titleController.clear();
    _descriptionController.clear();
    context.goNamed('Dashboard');
  }
}
