import 'dart:io';

import '../../domain/entities/git_management_entities.dart';

class GitCommandService {
  Future<void> _validateRepository(String trimmedPath) async {
    if (trimmedPath.isEmpty) {
      throw Exception('Informe o caminho de um repositorio Git.');
    }

    final repositoryDirectory = Directory(trimmedPath);
    if (!repositoryDirectory.existsSync()) {
      throw Exception('O caminho informado nao existe.');
    }

    final validationResult = await Process.run('git', [
      '-C',
      trimmedPath,
      'rev-parse',
      '--is-inside-work-tree',
    ]);

    if (validationResult.exitCode != 0) {
      throw Exception('A pasta informada nao eh um repositorio Git valido.');
    }
  }

  Future<void> applyIdentity({
    required String repositoryPath,
    required GitAccount account,
  }) async {
    final trimmedPath = repositoryPath.trim();

    await _validateRepository(trimmedPath);

    final userNameResult = await Process.run('git', [
      '-C',
      trimmedPath,
      'config',
      'user.name',
      account.userName,
    ]);

    if (userNameResult.exitCode != 0) {
      throw Exception(
        'Nao foi possivel aplicar o user.name: ${userNameResult.stderr}',
      );
    }

    final userEmailResult = await Process.run('git', [
      '-C',
      trimmedPath,
      'config',
      'user.email',
      account.email,
    ]);

    if (userEmailResult.exitCode != 0) {
      throw Exception(
        'Nao foi possivel aplicar o user.email: ${userEmailResult.stderr}',
      );
    }
  }

  Future<GitIdentity> readIdentity({required String repositoryPath}) async {
    final trimmedPath = repositoryPath.trim();
    await _validateRepository(trimmedPath);

    final userNameResult = await Process.run('git', [
      '-C',
      trimmedPath,
      'config',
      '--get',
      'user.name',
    ]);

    final emailResult = await Process.run('git', [
      '-C',
      trimmedPath,
      'config',
      '--get',
      'user.email',
    ]);

    final userName = userNameResult.exitCode == 0
        ? (userNameResult.stdout as String).trim()
        : '';
    final email = emailResult.exitCode == 0
        ? (emailResult.stdout as String).trim()
        : '';

    return GitIdentity(userName: userName, email: email);
  }
}
