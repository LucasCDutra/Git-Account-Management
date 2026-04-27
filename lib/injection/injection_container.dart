import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/theme/theme_cubit.dart';
import '../features/git_management/data/datasources/git_management_local_data_source.dart';
import '../features/git_management/data/repositories/git_management_repository_impl.dart';
import '../features/git_management/data/services/git_command_service.dart';
import '../features/git_management/domain/repositories/git_management_repository.dart';
import '../features/git_management/domain/usecases/git_management_usecases.dart';
import '../features/git_management/presentation/cubit/git_management_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (sl.isRegistered<GitManagementCubit>()) {
    await sl.reset();
  }

  final sharedPreferences = await SharedPreferences.getInstance();

  sl.registerSingleton<SharedPreferences>(sharedPreferences);
  sl.registerLazySingleton(
    () => GitManagementLocalDataSource(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton(GitCommandService.new);
  sl.registerLazySingleton<GitManagementRepository>(
    () => GitManagementRepositoryImpl(
      localDataSource: sl<GitManagementLocalDataSource>(),
      gitCommandService: sl<GitCommandService>(),
    ),
  );

  sl.registerLazySingleton(
    () => LoadGitManagementDataUseCase(sl<GitManagementRepository>()),
  );
  sl.registerLazySingleton(
    () => SaveGitAccountUseCase(sl<GitManagementRepository>()),
  );
  sl.registerLazySingleton(
    () => RemoveGitAccountUseCase(sl<GitManagementRepository>()),
  );
  sl.registerLazySingleton(
    () => SaveFolderMappingUseCase(sl<GitManagementRepository>()),
  );
  sl.registerLazySingleton(
    () => RemoveFolderMappingUseCase(sl<GitManagementRepository>()),
  );
  sl.registerLazySingleton(
    () => SelectActiveAccountUseCase(sl<GitManagementRepository>()),
  );
  sl.registerLazySingleton(
    () => ApplyGitIdentityUseCase(sl<GitManagementRepository>()),
  );
  sl.registerLazySingleton(
    () => ReadGitIdentityUseCase(sl<GitManagementRepository>()),
  );
  sl.registerFactory(() => ThemeCubit(sl<SharedPreferences>()));

  sl.registerFactory(
    () => GitManagementCubit(
      loadGitManagementData: sl<LoadGitManagementDataUseCase>(),
      saveGitAccount: sl<SaveGitAccountUseCase>(),
      removeGitAccount: sl<RemoveGitAccountUseCase>(),
      saveFolderMapping: sl<SaveFolderMappingUseCase>(),
      removeFolderMapping: sl<RemoveFolderMappingUseCase>(),
      selectActiveAccount: sl<SelectActiveAccountUseCase>(),
      applyGitIdentity: sl<ApplyGitIdentityUseCase>(),
      readGitIdentity: sl<ReadGitIdentityUseCase>(),
    ),
  );
}
