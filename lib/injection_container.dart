import 'package:feedback_to_vfd/features/feedback/data/data_sources/feedback_api_service.dart';
import 'package:feedback_to_vfd/features/feedback/data/data_sources/feedback_media_service.dart';
import 'package:feedback_to_vfd/features/feedback/data/repository/feedback_repository_impl.dart';
import 'package:feedback_to_vfd/features/feedback/domain/repository/feedback_repository.dart';
import 'package:feedback_to_vfd/features/feedback/domain/usecases/create_feedback_usecase.dart';
import 'package:feedback_to_vfd/features/feedback/domain/usecases/get_feedback_usecase.dart';
import 'package:feedback_to_vfd/features/feedback/domain/usecases/update_feedback_status_usecase.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/provider/feedback_composer_provider.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/provider/feedback_provider.dart';
import 'package:feedback_to_vfd/features/projects/data/data_sources/projects_api_service.dart';
import 'package:feedback_to_vfd/features/projects/data/repository/projects_repository_impl.dart';
import 'package:feedback_to_vfd/features/projects/domain/repository/projects_repository.dart';
import 'package:feedback_to_vfd/features/projects/domain/usecases/assign_project_member_usecase.dart';
import 'package:feedback_to_vfd/features/projects/domain/usecases/create_project_usecase.dart';
import 'package:feedback_to_vfd/features/projects/domain/usecases/get_clients_usecase.dart';
import 'package:feedback_to_vfd/features/projects/domain/usecases/get_project_members_usecase.dart';
import 'package:feedback_to_vfd/features/projects/domain/usecases/get_projects_usecase.dart';
import 'package:feedback_to_vfd/features/projects/presentation/provider/projects_provider.dart';
import 'package:feedback_to_vfd/features/users/data/data_sources/users_api_service.dart';
import 'package:feedback_to_vfd/features/users/data/repository/auth_repository_impl.dart';
import 'package:feedback_to_vfd/features/users/domain/repostitory/auth_repository.dart';
import 'package:feedback_to_vfd/features/users/domain/usecases/user_login_usecase.dart';
import 'package:feedback_to_vfd/features/users/presentation/provider/auth_provider.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

GetIt sl = GetIt.instance;

Future<void> getDependencies() async {
  if (sl.isRegistered<SupabaseClient>()) {
    return;
  }

  sl
    ..registerLazySingleton<SupabaseClient>(
      () => Supabase.instance.client,
    )
    ..registerLazySingleton(
      () => AuthProvider(loginUserUsecase: sl()),
    )
    // Data Sources
    ..registerLazySingleton<UsersApiService>(
      () => UsersApiServiceImpl(sl()),
    )
    ..registerLazySingleton<ProjectsApiService>(
      () => ProjectsApiServiceImpl(sl()),
    )
    ..registerLazySingleton<FeedbackApiService>(
      () => FeedbackApiServiceImpl(sl()),
    )
    ..registerLazySingleton<FeedbackMediaService>(
      FeedbackMediaServiceImpl.new,
    )
    // Repositories
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl(),
        supabase: sl(),
      ),
    )
    ..registerLazySingleton<ProjectsRepository>(
      () => ProjectsRepositoryImpl(sl()),
    )
    ..registerLazySingleton<FeedbackRepository>(
      () => FeedbackRepositoryImpl(sl()),
    )
    // Use Cases
    ..registerLazySingleton<UserLoginUsecase>(
      () => UserLoginUsecase(sl()),
    )
    ..registerLazySingleton(
      () => GetProjectsUsecase(sl()),
    )
    ..registerLazySingleton(
      () => CreateProjectUsecase(sl()),
    )
    ..registerLazySingleton(
      () => AssignProjectMemberUsecase(sl()),
    )
    ..registerLazySingleton(
      () => GetProjectMembersUsecase(sl()),
    )
    ..registerLazySingleton(
      () => GetClientsUsecase(sl()),
    )
    ..registerLazySingleton(
      () => GetFeedbackUsecase(sl()),
    )
    ..registerLazySingleton(
      () => CreateFeedbackUsecase(sl()),
    )
    ..registerLazySingleton(
      () => UpdateFeedbackStatusUsecase(sl()),
    )
    // Providers
    ..registerLazySingleton(
      () => ProjectsProvider(
        getProjectsUsecase: sl(),
        createProjectUsecase: sl(),
        assignMemberUsecase: sl(),
        getProjectMembersUsecase: sl(),
        getClientsUsecase: sl(),
      ),
    )
    ..registerLazySingleton(
      () => FeedbackProvider(
        getFeedbackUsecase: sl(),
        createFeedbackUsecase: sl(),
        updateFeedbackStatusUsecase: sl(),
        supabase: sl(),
      ),
    )
    ..registerLazySingleton(
      () => FeedbackComposerProvider(
        mediaService: sl(),
      ),
    );
}
