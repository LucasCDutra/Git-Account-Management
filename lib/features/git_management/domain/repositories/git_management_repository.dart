import '../entities/git_management_entities.dart';

abstract class GitManagementRepository {
  Future<GitManagementSnapshot> loadData();

  Future<GitManagementSnapshot> saveAccount(GitAccount account);

  Future<GitManagementSnapshot> removeAccount(String accountId);

  Future<GitManagementSnapshot> saveFolderMapping(FolderMapping mapping);

  Future<GitManagementSnapshot> removeFolderMapping(String mappingId);

  Future<GitManagementSnapshot> selectActiveAccount(String? accountId);

  Future<void> applyGitIdentity({
    required String repositoryPath,
    required GitAccount account,
  });

  Future<GitIdentity> readGitIdentity({required String repositoryPath});
}
