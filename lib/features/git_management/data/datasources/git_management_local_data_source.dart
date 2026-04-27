import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/git_management_entities.dart';

class GitManagementLocalDataSource {
  GitManagementLocalDataSource(this._sharedPreferences);

  static const _accountsKey = 'git_accounts';
  static const _folderMappingsKey = 'git_folder_mappings';
  static const _selectedAccountKey = 'git_selected_account_id';

  final SharedPreferences _sharedPreferences;

  List<GitAccount> loadAccounts() {
    final rawAccounts = _sharedPreferences.getStringList(_accountsKey) ?? [];
    return rawAccounts
        .map((rawAccount) => _gitAccountFromMap(jsonDecode(rawAccount)))
        .toList(growable: false);
  }

  Future<void> saveAccounts(List<GitAccount> accounts) {
    final rawAccounts = accounts
        .map((account) => jsonEncode(_gitAccountToMap(account)))
        .toList(growable: false);
    return _sharedPreferences.setStringList(_accountsKey, rawAccounts);
  }

  List<FolderMapping> loadFolderMappings() {
    final rawMappings =
        _sharedPreferences.getStringList(_folderMappingsKey) ?? [];
    return rawMappings
        .map((rawMapping) => _folderMappingFromMap(jsonDecode(rawMapping)))
        .toList(growable: false);
  }

  Future<void> saveFolderMappings(List<FolderMapping> mappings) {
    final rawMappings = mappings
        .map((mapping) => jsonEncode(_folderMappingToMap(mapping)))
        .toList(growable: false);
    return _sharedPreferences.setStringList(_folderMappingsKey, rawMappings);
  }

  String? loadSelectedAccountId() {
    return _sharedPreferences.getString(_selectedAccountKey);
  }

  Future<void> saveSelectedAccountId(String? accountId) async {
    if (accountId == null || accountId.isEmpty) {
      await _sharedPreferences.remove(_selectedAccountKey);
      return;
    }
    await _sharedPreferences.setString(_selectedAccountKey, accountId);
  }

  GitAccount _gitAccountFromMap(Map<String, dynamic> map) {
    return GitAccount(
      id: map['id'] as String,
      alias: map['alias'] as String,
      userName: map['userName'] as String,
      email: map['email'] as String,
      type: GitAccountType.values.byName(map['type'] as String),
    );
  }

  Map<String, dynamic> _gitAccountToMap(GitAccount account) {
    return {
      'id': account.id,
      'alias': account.alias,
      'userName': account.userName,
      'email': account.email,
      'type': account.type.name,
    };
  }

  FolderMapping _folderMappingFromMap(Map<String, dynamic> map) {
    return FolderMapping(
      id: map['id'] as String,
      label: map['label'] as String,
      parentPath: map['parentPath'] as String,
      accountId: map['accountId'] as String,
    );
  }

  Map<String, dynamic> _folderMappingToMap(FolderMapping mapping) {
    return {
      'id': mapping.id,
      'label': mapping.label,
      'parentPath': mapping.parentPath,
      'accountId': mapping.accountId,
    };
  }
}
