import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/git_management_entities.dart';
import '../../domain/usecases/git_management_usecases.dart';
import 'git_management_state.dart';

class GitManagementCubit extends Cubit<GitManagementState> {
  GitManagementCubit({
    required LoadGitManagementDataUseCase loadGitManagementData,
    required SaveGitAccountUseCase saveGitAccount,
    required RemoveGitAccountUseCase removeGitAccount,
    required SaveFolderMappingUseCase saveFolderMapping,
    required RemoveFolderMappingUseCase removeFolderMapping,
    required SelectActiveAccountUseCase selectActiveAccount,
    required ApplyGitIdentityUseCase applyGitIdentity,
    required ReadGitIdentityUseCase readGitIdentity,
  }) : _loadGitManagementData = loadGitManagementData,
       _saveGitAccount = saveGitAccount,
       _removeGitAccount = removeGitAccount,
       _saveFolderMapping = saveFolderMapping,
       _removeFolderMapping = removeFolderMapping,
       _selectActiveAccount = selectActiveAccount,
       _applyGitIdentity = applyGitIdentity,
       _readGitIdentity = readGitIdentity,
       super(const GitManagementState());

  final LoadGitManagementDataUseCase _loadGitManagementData;
  final SaveGitAccountUseCase _saveGitAccount;
  final RemoveGitAccountUseCase _removeGitAccount;
  final SaveFolderMappingUseCase _saveFolderMapping;
  final RemoveFolderMappingUseCase _removeFolderMapping;
  final SelectActiveAccountUseCase _selectActiveAccount;
  final ApplyGitIdentityUseCase _applyGitIdentity;
  final ReadGitIdentityUseCase _readGitIdentity;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: GitManagementStatus.loading,
        clearErrorMessage: true,
        clearFeedbackMessage: true,
      ),
    );

    try {
      final snapshot = await _loadGitManagementData();
      emit(_stateFromSnapshot(snapshot, status: GitManagementStatus.ready));
    } catch (error) {
      emit(
        state.copyWith(
          status: GitManagementStatus.failure,
          errorMessage: 'Falha ao carregar os dados: $error',
        ),
      );
    }
  }

  Future<void> saveAccount(GitAccount account) async {
    emit(
      state.copyWith(
        status: GitManagementStatus.saving,
        clearErrorMessage: true,
        clearFeedbackMessage: true,
      ),
    );

    try {
      final snapshot = await _saveGitAccount(account);
      emit(
        _stateFromSnapshot(
          snapshot,
          status: GitManagementStatus.ready,
          feedbackMessage: 'Conta salva com sucesso.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GitManagementStatus.failure,
          errorMessage: 'Falha ao salvar a conta: $error',
        ),
      );
    }
  }

  Future<void> removeAccount(String accountId) async {
    emit(
      state.copyWith(
        status: GitManagementStatus.saving,
        clearErrorMessage: true,
        clearFeedbackMessage: true,
      ),
    );

    try {
      final snapshot = await _removeGitAccount(accountId);
      emit(
        _stateFromSnapshot(
          snapshot,
          status: GitManagementStatus.ready,
          feedbackMessage: 'Conta removida com sucesso.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GitManagementStatus.failure,
          errorMessage: 'Falha ao remover a conta: $error',
        ),
      );
    }
  }

  Future<void> saveFolderMapping(FolderMapping mapping) async {
    emit(
      state.copyWith(
        status: GitManagementStatus.saving,
        clearErrorMessage: true,
        clearFeedbackMessage: true,
      ),
    );

    try {
      final snapshot = await _saveFolderMapping(mapping);
      emit(
        _stateFromSnapshot(
          snapshot,
          status: GitManagementStatus.ready,
          feedbackMessage: 'Vinculo salvo com sucesso.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GitManagementStatus.failure,
          errorMessage: 'Falha ao salvar o vinculo: $error',
        ),
      );
    }
  }

  Future<void> removeFolderMapping(String mappingId) async {
    emit(
      state.copyWith(
        status: GitManagementStatus.saving,
        clearErrorMessage: true,
        clearFeedbackMessage: true,
      ),
    );

    try {
      final snapshot = await _removeFolderMapping(mappingId);
      emit(
        _stateFromSnapshot(
          snapshot,
          status: GitManagementStatus.ready,
          feedbackMessage: 'Vinculo removido com sucesso.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GitManagementStatus.failure,
          errorMessage: 'Falha ao remover o vinculo: $error',
        ),
      );
    }
  }

  Future<void> selectAccount(String? accountId) async {
    try {
      final snapshot = await _selectActiveAccount(accountId);
      emit(
        _stateFromSnapshot(
          snapshot,
          status: GitManagementStatus.ready,
          feedbackMessage: 'Conta ativa atualizada.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GitManagementStatus.failure,
          errorMessage: 'Falha ao selecionar a conta: $error',
        ),
      );
    }
  }

  Future<void> applyGitIdentity(String repositoryPath) async {
    final selectedAccount = state.selectedAccount;

    if (selectedAccount == null) {
      emit(
        state.copyWith(
          status: GitManagementStatus.failure,
          errorMessage: 'Cadastre e selecione uma conta antes de aplicar.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: GitManagementStatus.applying,
        clearErrorMessage: true,
        clearFeedbackMessage: true,
      ),
    );

    try {
      await _applyGitIdentity(
        repositoryPath: repositoryPath,
        account: selectedAccount,
      );

      final appliedIdentity = await _readGitIdentity(
        repositoryPath: repositoryPath,
      );
      final summary = _formatIdentitySummary(appliedIdentity);

      emit(
        state.copyWith(
          status: GitManagementStatus.ready,
          feedbackMessage: 'Configuracao aplicada. Agora: $summary',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GitManagementStatus.failure,
          errorMessage: 'Falha ao aplicar a configuracao Git: $error',
        ),
      );
    }
  }

  Future<void> verifyGitIdentity(String repositoryPath) async {
    emit(
      state.copyWith(
        status: GitManagementStatus.applying,
        clearErrorMessage: true,
        clearFeedbackMessage: true,
      ),
    );

    try {
      final identity = await _readGitIdentity(repositoryPath: repositoryPath);
      emit(
        state.copyWith(
          status: GitManagementStatus.ready,
          feedbackMessage:
              'Identidade atual: ${_formatIdentitySummary(identity)}',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GitManagementStatus.failure,
          errorMessage: 'Falha ao verificar a identidade do Git: $error',
        ),
      );
    }
  }

  static String _formatIdentitySummary(GitIdentity identity) {
    final userName = identity.userName.trim();
    final email = identity.email.trim();

    if (userName.isEmpty && email.isEmpty) {
      return 'nenhuma configuracao local (user.name/user.email) encontrada';
    }

    if (userName.isEmpty) {
      return '<sem user.name> <$email>';
    }

    if (email.isEmpty) {
      return '$userName <sem user.email>';
    }

    return '$userName <$email>';
  }

  void clearMessages() {
    emit(state.copyWith(clearFeedbackMessage: true, clearErrorMessage: true));
  }

  GitManagementState _stateFromSnapshot(
    GitManagementSnapshot snapshot, {
    required GitManagementStatus status,
    String? feedbackMessage,
  }) {
    return state.copyWith(
      status: status,
      accounts: snapshot.accounts,
      folderMappings: snapshot.folderMappings,
      selectedAccountId: snapshot.selectedAccountId,
      feedbackMessage: feedbackMessage,
      clearErrorMessage: true,
    );
  }
}
