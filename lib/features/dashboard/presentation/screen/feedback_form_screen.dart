import 'dart:async';

import 'package:feedback_to_vfd/core/utils/custom_log_file.dart';
import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/feedback_form_media_panel.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/feedback_form_select_field.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/feedback_form_text_input.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/feedback_type_selector.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/provider/feedback_composer_provider.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/provider/feedback_provider.dart';
import 'package:feedback_to_vfd/features/projects/presentation/provider/projects_provider.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';
import 'package:feedback_to_vfd/shared/widgets/global_snackbar.dart';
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
        unawaited(projectsProvider.loadProjects());
      }
      unawaited(context.read<FeedbackComposerProvider>().reset());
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
    return Consumer3<
      ProjectsProvider,
      FeedbackProvider,
      FeedbackComposerProvider
    >(
      builder:
          (
            context,
            projectsProvider,
            feedbackProvider,
            composerProvider,
            child,
          ) {
            final projects = projectsProvider.projects;
            final effectiveProjectId =
                selectedProjectId ??
                (projects.isNotEmpty ? projects.first.id : null);

            return Scaffold(
              appBar: AppBar(
                title: Text(
                  context.l10n.feedbackFormTitle,
                  style: 18.w600.copyWith(color: AppColors.yfdWhite),
                ),
                elevation: 0,
                centerTitle: false,
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FeedbackTypeSelector(
                        selectedType: composerProvider.selectedType,
                        onTypeSelected: (value) {
                          unawaited(composerProvider.selectType(value));
                        },
                      ),
                      24.vertSpacing,
                      if (composerProvider.selectedType != 'text') ...[
                        FeedbackFormMediaPanel(
                          selectedType: composerProvider.selectedType,
                          selectedAttachment:
                              composerProvider.selectedAttachment,
                          isProcessing: composerProvider.isProcessing,
                          isRecording: composerProvider.isRecording,
                          onPickMedia: composerProvider.attachForSelectedType,
                          onToggleVoiceRecording:
                              composerProvider.toggleVoiceRecording,
                          onClear: () {
                            unawaited(composerProvider.reset());
                          },
                        ),
                        24.vertSpacing,
                      ],
                      if (projectsProvider.isLoading && projects.isEmpty)
                        const CircularProgressIndicator.adaptive()
                      else if (projects.isEmpty)
                        Text(
                          context.l10n.feedbackFormNoProjects,
                          style: 14.w400.copyWith(
                            color: AppColors.yfdDarkGrey03,
                          ),
                        )
                      else
                        FeedbackFormSelectField<String>(
                          label: context.l10n.feedbackFormProjectLabel,
                          icon: Icons.folder_open_outlined,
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
                      FeedbackFormTextInput(
                        label: context.l10n.feedbackFormIssueTitleLabel,
                        icon: Icons.subject_outlined,
                        controller: _titleController,
                        hintText: context.l10n.feedbackFormIssueTitleHint,
                        maxLines: 1,
                      ),
                      24.vertSpacing,
                      FeedbackFormSelectField<String>(
                        label: context.l10n.feedbackFormPriorityLabel,
                        icon: Icons.flag_outlined,
                        value: selectedPriority,
                        items: [
                          DropdownMenuItem(
                            value: 'low',
                            child: Text(context.l10n.feedbackFormPriorityLow),
                          ),
                          DropdownMenuItem(
                            value: 'medium',
                            child: Text(
                              context.l10n.feedbackFormPriorityMedium,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'high',
                            child: Text(context.l10n.feedbackFormPriorityHigh),
                          ),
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
                      FeedbackFormTextInput(
                        label: context.l10n.feedbackFormDescriptionLabel,
                        icon: Icons.notes_outlined,
                        controller: _descriptionController,
                        hintText: context.l10n.feedbackFormDescriptionHint,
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
                              : () {
                                  unawaited(
                                    _submitFeedback(
                                      feedbackProvider,
                                      composerProvider,
                                      effectiveProjectId,
                                    ),
                                  );
                                },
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
                                  context.l10n.feedbackFormSubmit,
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

  Future<void> _submitFeedback(
    FeedbackProvider feedbackProvider,
    FeedbackComposerProvider composerProvider,
    String projectId,
  ) async {
    if (_titleController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty) {
      GlobalSnackBar.showError(context.l10n.feedbackFormValidationMessage);
      return;
    }

    if (composerProvider.selectedType != 'text' &&
        composerProvider.selectedAttachment == null) {
      GlobalSnackBar.showError(
        context.l10n.feedbackFormAttachmentRequiredMessage,
      );
      return;
    }

    final wasSubmitted = await feedbackProvider.createFeedback(
      projectId: projectId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      type: composerProvider.selectedType,
      priority: selectedPriority,
      attachment: composerProvider.selectedAttachment,
    );

    if (!mounted) {
      return;
    }

    if (!wasSubmitted) {
      kLogs(
        'Feedback form submission failed for projectId=$projectId '
        'with user-facing message=${feedbackProvider.submissionErrorMessage}',
        name: 'FeedbackFormScreen._submitFeedback',
        level: 1000,
      );
      GlobalSnackBar.showError(
        feedbackProvider.submissionErrorMessage ??
            context.l10n.feedbackFormSubmissionError,
      );
      return;
    }

    _titleController.clear();
    _descriptionController.clear();
    await composerProvider.reset();

    if (!mounted) {
      return;
    }

    context.goNamed('Dashboard');
  }
}
