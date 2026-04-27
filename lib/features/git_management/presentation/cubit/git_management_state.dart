import 'package:equatable/equatable.dart';

import '../../domain/entities/git_management_entities.dart';

enum GitManagementStatus { initial, loading, ready, saving, applying, failure }

class GitManagementState extends Equatable {
  const GitManagementState({
    this.status = GitManagementStatus.initial,
    this.accounts = const [],
    this.folderMappings = const [],
    this.selectedAccountId,
    this.feedbackMessage,
    this.errorMessage,
  });

  final GitManagementStatus status;
  final List<GitAccount> accounts;
  final List<FolderMapping> folderMappings;
  final String? selectedAccountId;
  final String? feedbackMessage;
  final String? errorMessage;

  GitAccount? get selectedAccount {
    for (final account in accounts) {
      if (account.id == selectedAccountId) {
        return account;
      }
    }
    return null;
  }

  GitManagementState copyWith({
    GitManagementStatus? status,
    List<GitAccount>? accounts,
    List<FolderMapping>? folderMappings,
    String? selectedAccountId,
    bool clearSelectedAccountId = false,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return GitManagementState(
      status: status ?? this.status,
      accounts: accounts ?? this.accounts,
      folderMappings: folderMappings ?? this.folderMappings,
      selectedAccountId: clearSelectedAccountId
          ? null
          : (selectedAccountId ?? this.selectedAccountId),
      feedbackMessage: clearFeedbackMessage
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    accounts,
    folderMappings,
    selectedAccountId,
    feedbackMessage,
    errorMessage,
  ];
}
