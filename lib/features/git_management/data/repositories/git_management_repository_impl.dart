import '../../domain/entities/git_management_entities.dart';
import '../../domain/repositories/git_management_repository.dart';
import '../datasources/git_management_local_data_source.dart';
import '../services/git_command_service.dart';

class GitManagementRepositoryImpl implements GitManagementRepository {
  GitManagementRepositoryImpl({
    required GitManagementLocalDataSource localDataSource,
    required GitCommandService gitCommandService,
  }) : _localDataSource = localDataSource,
       _gitCommandService = gitCommandService;

  final GitManagementLocalDataSource _localDataSource;
  final GitCommandService _gitCommandService;

  @override
  Future<GitManagementSnapshot> loadData() async {
    return _buildSnapshot();
  }

  @override
  Future<GitManagementSnapshot> saveAccount(GitAccount account) async {
    final accounts = [..._localDataSource.loadAccounts()];
    final existingIndex = accounts.indexWhere((item) => item.id == account.id);

    if (existingIndex >= 0) {
      accounts[existingIndex] = account;
    } else {
      accounts.add(account);
    }

    await _localDataSource.saveAccounts(accounts);

    final selectedAccountId = _localDataSource.loadSelectedAccountId();
    if (selectedAccountId == null) {
      await _localDataSource.saveSelectedAccountId(account.id);
    }

    return _buildSnapshot();
  }

  @override
  Future<GitManagementSnapshot> removeAccount(String accountId) async {
    final accounts = _localDataSource
        .loadAccounts()
        .where((account) => account.id != accountId)
        .toList(growable: false);

    final mappings = _localDataSource
        .loadFolderMappings()
        .where((mapping) => mapping.accountId != accountId)
        .toList(growable: false);

    await _localDataSource.saveAccounts(accounts);
    await _localDataSource.saveFolderMappings(mappings);

    final selectedAccountId = _localDataSource.loadSelectedAccountId();
    if (selectedAccountId == accountId) {
      await _localDataSource.saveSelectedAccountId(
        accounts.isEmpty ? null : accounts.first.id,
      );
    }

    return _buildSnapshot();
  }

  @override
  Future<GitManagementSnapshot> saveFolderMapping(FolderMapping mapping) async {
    final mappings = [..._localDataSource.loadFolderMappings()];
    final existingIndex = mappings.indexWhere((item) => item.id == mapping.id);

    if (existingIndex >= 0) {
      mappings[existingIndex] = mapping;
    } else {
      mappings.add(mapping);
    }

    await _localDataSource.saveFolderMappings(mappings);
    return _buildSnapshot();
  }

  @override
  Future<GitManagementSnapshot> removeFolderMapping(String mappingId) async {
    final mappings = _localDataSource
        .loadFolderMappings()
        .where((mapping) => mapping.id != mappingId)
        .toList(growable: false);

    await _localDataSource.saveFolderMappings(mappings);
    return _buildSnapshot();
  }

  @override
  Future<GitManagementSnapshot> selectActiveAccount(String? accountId) async {
    await _localDataSource.saveSelectedAccountId(accountId);
    return _buildSnapshot();
  }

  @override
  Future<void> applyGitIdentity({
    required String repositoryPath,
    required GitAccount account,
  }) {
    return _gitCommandService.applyIdentity(
      repositoryPath: repositoryPath,
      account: account,
    );
  }

  @override
  Future<GitIdentity> readGitIdentity({required String repositoryPath}) {
    return _gitCommandService.readIdentity(repositoryPath: repositoryPath);
  }

  GitManagementSnapshot _buildSnapshot() {
    final accounts = _localDataSource.loadAccounts();
    final mappings = _localDataSource.loadFolderMappings();
    final selectedAccountId = _localDataSource.loadSelectedAccountId();
    final hasSelectedAccount = accounts.any(
      (account) => account.id == selectedAccountId,
    );

    return GitManagementSnapshot(
      accounts: accounts,
      folderMappings: mappings,
      selectedAccountId: hasSelectedAccount
          ? selectedAccountId
          : (accounts.isEmpty ? null : accounts.first.id),
    );
  }
}
