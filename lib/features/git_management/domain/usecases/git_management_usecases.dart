import '../entities/git_management_entities.dart';
import '../repositories/git_management_repository.dart';

class LoadGitManagementDataUseCase {
  const LoadGitManagementDataUseCase(this._repository);

  final GitManagementRepository _repository;

  Future<GitManagementSnapshot> call() {
    return _repository.loadData();
  }
}

class SaveGitAccountUseCase {
  const SaveGitAccountUseCase(this._repository);

  final GitManagementRepository _repository;

  Future<GitManagementSnapshot> call(GitAccount account) {
    return _repository.saveAccount(account);
  }
}

class RemoveGitAccountUseCase {
  const RemoveGitAccountUseCase(this._repository);

  final GitManagementRepository _repository;

  Future<GitManagementSnapshot> call(String accountId) {
    return _repository.removeAccount(accountId);
  }
}

class SaveFolderMappingUseCase {
  const SaveFolderMappingUseCase(this._repository);

  final GitManagementRepository _repository;

  Future<GitManagementSnapshot> call(FolderMapping mapping) {
    return _repository.saveFolderMapping(mapping);
  }
}

class RemoveFolderMappingUseCase {
  const RemoveFolderMappingUseCase(this._repository);

  final GitManagementRepository _repository;

  Future<GitManagementSnapshot> call(String mappingId) {
    return _repository.removeFolderMapping(mappingId);
  }
}

class SelectActiveAccountUseCase {
  const SelectActiveAccountUseCase(this._repository);

  final GitManagementRepository _repository;

  Future<GitManagementSnapshot> call(String? accountId) {
    return _repository.selectActiveAccount(accountId);
  }
}

class ApplyGitIdentityUseCase {
  const ApplyGitIdentityUseCase(this._repository);

  final GitManagementRepository _repository;

  Future<void> call({
    required String repositoryPath,
    required GitAccount account,
  }) {
    return _repository.applyGitIdentity(
      repositoryPath: repositoryPath,
      account: account,
    );
  }
}

class ReadGitIdentityUseCase {
  const ReadGitIdentityUseCase(this._repository);

  final GitManagementRepository _repository;

  Future<GitIdentity> call({required String repositoryPath}) {
    return _repository.readGitIdentity(repositoryPath: repositoryPath);
  }
}
