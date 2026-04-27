import 'package:equatable/equatable.dart';

enum GitAccountType { personal, professional }

class GitIdentity extends Equatable {
  const GitIdentity({required this.userName, required this.email});

  final String userName;
  final String email;

  @override
  List<Object?> get props => [userName, email];
}

class GitAccount extends Equatable {
  const GitAccount({
    required this.id,
    required this.alias,
    required this.userName,
    required this.email,
    required this.type,
  });

  final String id;
  final String alias;
  final String userName;
  final String email;
  final GitAccountType type;

  @override
  List<Object?> get props => [id, alias, userName, email, type];
}

class FolderMapping extends Equatable {
  const FolderMapping({
    required this.id,
    required this.label,
    required this.parentPath,
    required this.accountId,
  });

  final String id;
  final String label;
  final String parentPath;
  final String accountId;

  @override
  List<Object?> get props => [id, label, parentPath, accountId];
}

class GitManagementSnapshot extends Equatable {
  const GitManagementSnapshot({
    required this.accounts,
    required this.folderMappings,
    required this.selectedAccountId,
  });

  final List<GitAccount> accounts;
  final List<FolderMapping> folderMappings;
  final String? selectedAccountId;

  @override
  List<Object?> get props => [accounts, folderMappings, selectedAccountId];
}
