import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/theme_cubit.dart';
import '../../../../injection/injection_container.dart';
import '../../domain/entities/git_management_entities.dart';
import '../cubit/git_management_cubit.dart';
import '../cubit/git_management_state.dart';

class GitManagementPage extends StatelessWidget {
  const GitManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GitManagementCubit>()..load(),
      child: const _GitManagementView(),
    );
  }
}

class _GitManagementView extends StatefulWidget {
  const _GitManagementView();

  @override
  State<_GitManagementView> createState() => _GitManagementViewState();
}

class _GitManagementViewState extends State<_GitManagementView> {
  late final TextEditingController _repositoryPathController;

  @override
  void initState() {
    super.initState();
    _repositoryPathController = TextEditingController();
  }

  @override
  void dispose() {
    _repositoryPathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocConsumer<GitManagementCubit, GitManagementState>(
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);

        if (state.feedbackMessage != null) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.feedbackMessage!)));
          context.read<GitManagementCubit>().clearMessages();
        }

        if (state.errorMessage != null) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                backgroundColor: colorScheme.error,
                content: Text(state.errorMessage!),
              ),
            );
          context.read<GitManagementCubit>().clearMessages();
        }
      },
      builder: (context, state) {
        final cubit = context.read<GitManagementCubit>();
        final isBusy =
            state.status == GitManagementStatus.loading ||
            state.status == GitManagementStatus.saving ||
            state.status == GitManagementStatus.applying;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: const _BrandTitle(),
            actions: [
              BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, themeMode) {
                  final width = MediaQuery.sizeOf(context).width;
                  final isDarkMode = themeMode == ThemeMode.dark;

                  if (width < 760) {
                    return IconButton(
                      tooltip: 'Alternar tema',
                      onPressed: () => context.read<ThemeCubit>().toggle(),
                      icon: Icon(
                        isDarkMode
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.only(
                      right: 12,
                      top: 8,
                      bottom: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isDarkMode
                              ? Icons.dark_mode_outlined
                              : Icons.light_mode_outlined,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Switch.adaptive(
                          value: isDarkMode,
                          onChanged: (value) =>
                              context.read<ThemeCubit>().setDarkMode(value),
                        ),
                      ],
                    ),
                  );
                },
              ),
              if (MediaQuery.sizeOf(context).width >= 760)
                Padding(
                  padding: const EdgeInsets.only(right: 24, top: 8, bottom: 8),
                  child: FilledButton.icon(
                    onPressed: () => _handleAddAccount(context, cubit),
                    icon: const Icon(Icons.add),
                    label: const Text('Nova conta'),
                  ),
                ),
            ],
          ),
          body: Stack(
            children: [
              const _AmbientBackground(),
              SafeArea(
                child: Column(
                  children: [
                    if (isBusy)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: LinearProgressIndicator(minHeight: 3),
                      ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1280),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final stacked = constraints.maxWidth < 1000;

                                    if (stacked) {
                                      return Column(
                                        children: [
                                          _HeroSection(
                                            state: state,
                                            onAddAccount: () =>
                                                _handleAddAccount(
                                                  context,
                                                  cubit,
                                                ),
                                            onAddMapping: state.accounts.isEmpty
                                                ? null
                                                : () => _handleAddMapping(
                                                    context,
                                                    cubit,
                                                    state,
                                                  ),
                                          ),
                                          const SizedBox(height: 18),
                                          _QuickApplyPanel(
                                            repositoryPathController:
                                                _repositoryPathController,
                                            selectedAccount:
                                                state.selectedAccount,
                                            accounts: state.accounts,
                                            selectedAccountId:
                                                state.selectedAccountId,
                                            isBusy: isBusy,
                                            onSelectAccount:
                                                cubit.selectAccount,
                                            onApply: () =>
                                                cubit.applyGitIdentity(
                                                  _repositoryPathController
                                                      .text,
                                                ),
                                            onVerify: () =>
                                                cubit.verifyGitIdentity(
                                                  _repositoryPathController
                                                      .text,
                                                ),
                                            onClearPath: () =>
                                                _repositoryPathController
                                                    .clear(),
                                          ),
                                        ],
                                      );
                                    }

                                    return Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          flex: 7,
                                          child: _HeroSection(
                                            state: state,
                                            onAddAccount: () =>
                                                _handleAddAccount(
                                                  context,
                                                  cubit,
                                                ),
                                            onAddMapping: state.accounts.isEmpty
                                                ? null
                                                : () => _handleAddMapping(
                                                    context,
                                                    cubit,
                                                    state,
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(width: 18),
                                        Expanded(
                                          flex: 5,
                                          child: _QuickApplyPanel(
                                            repositoryPathController:
                                                _repositoryPathController,
                                            selectedAccount:
                                                state.selectedAccount,
                                            accounts: state.accounts,
                                            selectedAccountId:
                                                state.selectedAccountId,
                                            isBusy: isBusy,
                                            onSelectAccount:
                                                cubit.selectAccount,
                                            onApply: () =>
                                                cubit.applyGitIdentity(
                                                  _repositoryPathController
                                                      .text,
                                                ),
                                            onVerify: () =>
                                                cubit.verifyGitIdentity(
                                                  _repositoryPathController
                                                      .text,
                                                ),
                                            onClearPath: () =>
                                                _repositoryPathController
                                                    .clear(),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 18),
                                _SummarySection(state: state),
                                const SizedBox(height: 18),
                                const _PrivacyCard(),
                                const SizedBox(height: 18),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final stacked = constraints.maxWidth < 1000;

                                    if (stacked) {
                                      return Column(
                                        children: [
                                          _AccountsSection(
                                            state: state,
                                            onAdd: () => _handleAddAccount(
                                              context,
                                              cubit,
                                            ),
                                            onRemove: cubit.removeAccount,
                                          ),
                                          const SizedBox(height: 18),
                                          _MappingsSection(
                                            state: state,
                                            onAdd: state.accounts.isEmpty
                                                ? null
                                                : () => _handleAddMapping(
                                                    context,
                                                    cubit,
                                                    state,
                                                  ),
                                            onRemove: cubit.removeFolderMapping,
                                          ),
                                        ],
                                      );
                                    }

                                    return Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _AccountsSection(
                                            state: state,
                                            onAdd: () => _handleAddAccount(
                                              context,
                                              cubit,
                                            ),
                                            onRemove: cubit.removeAccount,
                                          ),
                                        ),
                                        const SizedBox(width: 18),
                                        Expanded(
                                          child: _MappingsSection(
                                            state: state,
                                            onAdd: state.accounts.isEmpty
                                                ? null
                                                : () => _handleAddMapping(
                                                    context,
                                                    cubit,
                                                    state,
                                                  ),
                                            onRemove: cubit.removeFolderMapping,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: MediaQuery.sizeOf(context).width < 760
              ? FloatingActionButton.extended(
                  onPressed: () => _handleAddAccount(context, cubit),
                  icon: const Icon(Icons.add),
                  label: const Text('Nova conta'),
                )
              : null,
        );
      },
    );
  }

  Future<void> _handleAddAccount(
    BuildContext context,
    GitManagementCubit cubit,
  ) async {
    final formData = await _showAccountDialog(context);
    if (formData == null) {
      return;
    }

    await cubit.saveAccount(
      GitAccount(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        alias: formData.alias,
        userName: formData.userName,
        email: formData.email,
        type: formData.type,
      ),
    );
  }

  Future<void> _handleAddMapping(
    BuildContext context,
    GitManagementCubit cubit,
    GitManagementState state,
  ) async {
    final formData = await _showFolderMappingDialog(
      context,
      state.accounts,
      state.selectedAccountId,
    );
    if (formData == null) {
      return;
    }

    await cubit.saveFolderMapping(
      FolderMapping(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        label: formData.label,
        parentPath: formData.parentPath,
        accountId: formData.accountId,
      ),
    );
  }

  Future<_AccountFormData?> _showAccountDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final aliasController = TextEditingController();
    final userNameController = TextEditingController();
    final emailController = TextEditingController();
    var accountType = GitAccountType.personal;

    return showDialog<_AccountFormData>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: const Text('Nova conta Git'),
          content: SizedBox(
            width: 430,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: aliasController,
                    decoration: const InputDecoration(labelText: 'Apelido'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe um apelido.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: userNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nome exibido no Git',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o user.name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'E-mail do commit',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o user.email.';
                      }
                      if (!value.contains('@')) {
                        return 'Informe um e-mail valido.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<GitAccountType>(
                    initialValue: accountType,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de conta',
                    ),
                    items: GitAccountType.values
                        .map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(_accountTypeLabel(type)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      accountType = value;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }
                Navigator.of(dialogContext).pop(
                  _AccountFormData(
                    alias: aliasController.text.trim(),
                    userName: userNameController.text.trim(),
                    email: emailController.text.trim(),
                    type: accountType,
                  ),
                );
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  Future<_FolderMappingFormData?> _showFolderMappingDialog(
    BuildContext context,
    List<GitAccount> accounts,
    String? selectedAccountId,
  ) {
    final formKey = GlobalKey<FormState>();
    final labelController = TextEditingController();
    final parentPathController = TextEditingController();
    var accountId = selectedAccountId ?? accounts.first.id;

    return showDialog<_FolderMappingFormData>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: const Text('Novo vinculo'),
          content: SizedBox(
            width: 430,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: labelController,
                    decoration: const InputDecoration(
                      labelText: 'Nome do contexto',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe uma descricao.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: parentPathController,
                    decoration: const InputDecoration(
                      labelText: 'Pasta pai',
                      hintText: r'C:\Projetos\Trabalho',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe a pasta pai.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: accountId,
                    decoration: const InputDecoration(
                      labelText: 'Conta padrao',
                    ),
                    items: accounts
                        .map(
                          (account) => DropdownMenuItem(
                            value: account.id,
                            child: Text('${account.alias} - ${account.email}'),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      accountId = value;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }
                Navigator.of(dialogContext).pop(
                  _FolderMappingFormData(
                    label: labelController.text.trim(),
                    parentPath: parentPathController.text.trim(),
                    accountId: accountId,
                  ),
                );
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  static String _accountTypeLabel(GitAccountType type) {
    switch (type) {
      case GitAccountType.personal:
        return 'Pessoal';
      case GitAccountType.professional:
        return 'Profissional';
    }
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.66)
        : const Color(0xFF667085);
    final colorScheme = Theme.of(context).colorScheme;
    final brandGradient = LinearGradient(
      colors: isDarkMode
          ? <Color>[colorScheme.primary, const Color(0xFF14B8A6)]
          : <Color>[const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: brandGradient,
            boxShadow: const [
              BoxShadow(
                color: Color(0x334F46E5),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.alternate_email, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Git Management',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Identidades organizadas',
              style: textTheme.bodySmall?.copyWith(color: subtitleColor),
            ),
          ],
        ),
      ],
    );
  }
}

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final gridColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.04);

    return Stack(
      children: [
        Container(color: Theme.of(context).scaffoldBackgroundColor),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _TechGridPainter(color: gridColor)),
          ),
        ),
        Positioned(
          top: -140,
          right: -80,
          child: _GlowOrb(
            size: 320,
            colors: isDarkMode
                ? const [Color(0x664F46E5), Color(0x1114B8A6)]
                : const [Color(0x554F46E5), Color(0x117C3AED)],
          ),
        ),
        Positioned(
          top: 220,
          left: -120,
          child: _GlowOrb(
            size: 260,
            colors: isDarkMode
                ? const [Color(0x4414B8A6), Color(0x1114B8A6)]
                : const [Color(0x4438BDF8), Color(0x1138BDF8)],
          ),
        ),
        Positioned(
          bottom: -120,
          right: 80,
          child: _GlowOrb(
            size: 240,
            colors: isDarkMode
                ? const [Color(0x3322C55E), Color(0x110EA5E9)]
                : const [Color(0x33A855F7), Color(0x11A855F7)],
          ),
        ),
      ],
    );
  }
}

class _TechGridPainter extends CustomPainter {
  const _TechGridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 34.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final dotPaint = Paint()..color = color.withValues(alpha: 0.9);
    for (double x = 0; x <= size.width; x += step * 4) {
      for (double y = 0; y <= size.height; y += step * 4) {
        canvas.drawCircle(Offset(x, y), 1.6, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TechGridPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.colors});

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.state,
    required this.onAddAccount,
    required this.onAddMapping,
  });

  final GitManagementState state;
  final VoidCallback onAddAccount;
  final VoidCallback? onAddMapping;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final selectedAccount = state.selectedAccount;
    final toneColor = Theme.of(context).colorScheme.primary;
    final titleColor = isDarkMode ? Colors.white : const Color(0xFF0F172A);
    final bodyColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.74)
        : const Color(0xFF475467);

    return _GlassCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: toneColor.withValues(alpha: isDarkMode ? 0.18 : 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Workspace clean para multiplas contas',
              style: TextStyle(
                color: isDarkMode ? Colors.white : const Color(0xFF4338CA),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Controle a identidade certa para cada commit sem perder velocidade.',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.08,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Cadastre contas pessoais e profissionais, vincule contextos de pastas e aplique a configuracao Git com um fluxo mais claro, moderno e seguro.',
            style: textTheme.bodyLarge?.copyWith(
              height: 1.55,
              color: bodyColor,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: onAddAccount,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Adicionar conta'),
              ),
              OutlinedButton.icon(
                onPressed: onAddMapping,
                icon: const Icon(Icons.drive_folder_upload_outlined),
                label: const Text('Criar vinculo'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              _AccentBadge(
                icon: Icons.verified_user_outlined,
                label: selectedAccount == null
                    ? 'Nenhuma conta ativa'
                    : 'Conta ativa: ${selectedAccount.alias}',
                toneColor: const Color(0xFF4F46E5),
              ),
              _AccentBadge(
                icon: Icons.folder_copy_outlined,
                label: '${state.folderMappings.length} pastas vinculadas',
                toneColor: const Color(0xFF0EA5E9),
              ),
              _AccentBadge(
                icon: Icons.shield_outlined,
                label: 'Dados mantidos localmente',
                toneColor: const Color(0xFF16A34A),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickApplyPanel extends StatelessWidget {
  const _QuickApplyPanel({
    required this.repositoryPathController,
    required this.selectedAccount,
    required this.accounts,
    required this.selectedAccountId,
    required this.isBusy,
    required this.onSelectAccount,
    required this.onApply,
    required this.onVerify,
    required this.onClearPath,
  });

  final TextEditingController repositoryPathController;
  final GitAccount? selectedAccount;
  final List<GitAccount> accounts;
  final String? selectedAccountId;
  final bool isBusy;
  final ValueChanged<String?> onSelectAccount;
  final VoidCallback onApply;
  final VoidCallback onVerify;
  final VoidCallback onClearPath;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.66)
        : const Color(0xFF667085);

    return _GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0x144F46E5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.bolt_rounded, color: Color(0xFF4F46E5)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aplicacao rapida',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Escolha uma conta e aplique a identidade no repositorio.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (accounts.isEmpty)
            const _EmptyInlineState(
              icon: Icons.person_outline_rounded,
              title: 'Cadastre uma conta primeiro',
              description:
                  'A aplicacao precisa de pelo menos uma identidade para aplicar o user.name e o user.email.',
            )
          else ...[
            DropdownButtonFormField<String>(
              key: ValueKey(selectedAccountId),
              initialValue: selectedAccountId,
              items: accounts
                  .map(
                    (account) => DropdownMenuItem(
                      value: account.id,
                      child: Text('${account.alias} - ${account.email}'),
                    ),
                  )
                  .toList(growable: false),
              onChanged: onSelectAccount,
              decoration: const InputDecoration(
                labelText: 'Conta ativa',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 14),
            _SelectedAccountDetails(account: selectedAccount),
            const SizedBox(height: 14),
            TextField(
              controller: repositoryPathController,
              decoration: const InputDecoration(
                labelText: 'Caminho do repositorio',
                hintText: r'C:\Projetos\meu_repositorio',
                prefixIcon: Icon(Icons.folder_open_outlined),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isBusy ? null : onApply,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Aplicar'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: isBusy ? null : onVerify,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Verificar'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: isBusy ? null : onClearPath,
                  child: const Text('Limpar'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.state});

  final GitManagementState state;

  @override
  Widget build(BuildContext context) {
    final selectedAccount = state.selectedAccount;

    return Wrap(
      spacing: 18,
      runSpacing: 18,
      children: [
        _MetricCard(
          title: 'Contas',
          value: state.accounts.length.toString().padLeft(2, '0'),
          helperText: 'Identidades cadastradas',
          icon: Icons.alternate_email_rounded,
          tone: const Color(0xFF4F46E5),
        ),
        _MetricCard(
          title: 'Pastas',
          value: state.folderMappings.length.toString().padLeft(2, '0'),
          helperText: 'Contextos vinculados',
          icon: Icons.folder_copy_outlined,
          tone: const Color(0xFF0EA5E9),
        ),
        _MetricCard(
          title: 'Ativa',
          value: selectedAccount?.alias ?? '--',
          helperText: selectedAccount?.email ?? 'Selecione uma conta',
          icon: Icons.verified_user_outlined,
          tone: const Color(0xFF16A34A),
        ),
      ],
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.92)
        : const Color(0xFF101828);
    final bodyColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.70)
        : const Color(0xFF667085);

    return _GlassCard(
      padding: const EdgeInsets.all(22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0x1416A34A),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: Color(0xFF16A34A),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacidade por padrao',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Esta base inicial nao persiste tokens, chaves ou segredos em arquivos versionados. Apenas nome, e-mail e mapeamentos locais sao usados para aplicar user.name e user.email no Git.',
                  style: TextStyle(height: 1.55, color: bodyColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedAccountDetails extends StatelessWidget {
  const _SelectedAccountDetails({required this.account});

  final GitAccount? account;

  @override
  Widget build(BuildContext context) {
    if (account == null) {
      return const _EmptyInlineState(
        icon: Icons.person_search_outlined,
        title: 'Nenhuma conta selecionada',
        description: 'Escolha uma identidade para seguir com a aplicacao.',
      );
    }

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final containerColor = isDarkMode
        ? const Color(0xFF0F172A).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.72);
    final borderColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.82);
    final secondaryTextColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.74)
        : const Color(0xFF344054);
    final tertiaryTextColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.64)
        : const Color(0xFF667085);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          _GradientAvatar(
            label: _firstLetter(account!.alias),
            type: account!.type,
            size: 56,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account!.alias,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  account!.userName,
                  style: TextStyle(color: secondaryTextColor),
                ),
                Text(
                  account!.email,
                  style: TextStyle(color: tertiaryTextColor),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _TypeChip(type: account!.type),
        ],
      ),
    );
  }
}

class _AccountsSection extends StatelessWidget {
  const _AccountsSection({
    required this.state,
    required this.onAdd,
    required this.onRemove,
  });

  final GitManagementState state;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return _SectionShell(
      eyebrow: 'Contas',
      title: 'Suas identidades GitHub',
      subtitle:
          'Gerencie perfis pessoais e profissionais em um visual mais organizado.',
      action: FilledButton.icon(
        onPressed: onAdd,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Adicionar'),
      ),
      child: state.accounts.isEmpty
          ? const _EmptyBlockState(
              icon: Icons.account_circle_outlined,
              title: 'Nenhuma conta cadastrada',
              description:
                  'Adicione sua primeira identidade para começar a alternar contextos.',
            )
          : Column(
              children: state.accounts
                  .map(
                    (account) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _AccountTile(
                        account: account,
                        isSelected: account.id == state.selectedAccountId,
                        onRemove: () => onRemove(account.id),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
    );
  }
}

class _MappingsSection extends StatelessWidget {
  const _MappingsSection({
    required this.state,
    required this.onAdd,
    required this.onRemove,
  });

  final GitManagementState state;
  final VoidCallback? onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return _SectionShell(
      eyebrow: 'Pastas',
      title: 'Vinculos por contexto',
      subtitle:
          'Associe uma pasta pai a uma conta padrao para reduzir erro humano.',
      action: FilledButton.icon(
        onPressed: onAdd,
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text('Adicionar'),
      ),
      child: state.folderMappings.isEmpty
          ? const _EmptyBlockState(
              icon: Icons.folder_off_outlined,
              title: 'Nenhum vinculo criado',
              description:
                  'Crie regras por pasta para agilizar a escolha da conta correta.',
            )
          : Column(
              children: state.folderMappings
                  .map(
                    (mapping) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _MappingTile(
                        mapping: mapping,
                        account: _findAccount(
                          state.accounts,
                          mapping.accountId,
                        ),
                        onRemove: () => onRemove(mapping.id),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
    );
  }

  static GitAccount? _findAccount(List<GitAccount> accounts, String accountId) {
    for (final account in accounts) {
      if (account.id == accountId) {
        return account;
      }
    }
    return null;
  }
}

class _SectionShell extends StatelessWidget {
  const _SectionShell({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.child,
    this.action,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.92)
        : const Color(0xFF101828);
    final subtitleColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.68)
        : const Color(0xFF667085);
    final eyebrowColor = Theme.of(context).colorScheme.primary;

    return _GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow.toUpperCase(),
                      style: TextStyle(
                        letterSpacing: 1.4,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: eyebrowColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(height: 1.55, color: subtitleColor),
                    ),
                  ],
                ),
              ),
              if (action != null) ...[const SizedBox(width: 12), action!],
            ],
          ),
          const SizedBox(height: 22),
          child,
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.helperText,
    required this.icon,
    required this.tone,
  });

  final String title;
  final String value;
  final String helperText;
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.66)
        : const Color(0xFF667085);
    final valueColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.92)
        : const Color(0xFF101828);
    final helperColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.62)
        : const Color(0xFF667085);

    return SizedBox(
      width: 300,
      child: _GlassCard(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: tone),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: TextStyle(color: labelColor, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              helperText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: helperColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.account,
    required this.isSelected,
    required this.onRemove,
  });

  final GitAccount account;
  final bool isSelected;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final tileBackground = isDarkMode
        ? const Color(0xFF0F172A).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.72);
    final defaultBorderColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.04);
    final selectedBorderColor = isDarkMode
        ? const Color(0x664F46E5)
        : const Color(0x334F46E5);
    final userNameColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.78)
        : const Color(0xFF344054);
    final emailColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.66)
        : const Color(0xFF667085);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tileBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSelected ? selectedBorderColor : defaultBorderColor,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GradientAvatar(
            label: _firstLetter(account.alias),
            type: account.type,
            size: 54,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      account.alias,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (isSelected)
                      Chip(
                        label: const Text('Ativa'),
                        backgroundColor: const Color(
                          0x144F46E5,
                        ).withValues(alpha: isDarkMode ? 0.22 : 0.08),
                        labelStyle: TextStyle(
                          color: isDarkMode
                              ? Colors.white.withValues(alpha: 0.92)
                              : const Color(0xFF4338CA),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    _TypeChip(type: account.type),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  account.userName,
                  style: TextStyle(
                    color: userNameColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(account.email, style: TextStyle(color: emailColor)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            tooltip: 'Remover conta',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}

class _MappingTile extends StatelessWidget {
  const _MappingTile({
    required this.mapping,
    required this.account,
    required this.onRemove,
  });

  final FolderMapping mapping;
  final GitAccount? account;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final accountLabel = account?.alias ?? 'Conta removida';
    final tileBackground = isDarkMode
        ? const Color(0xFF0F172A).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.72);
    final tileBorderColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.04);
    final pathColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.76)
        : const Color(0xFF475467);
    final chipMutedBackground = isDarkMode
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFFF2F4F7);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tileBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tileBorderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0x140EA5E9),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.folder_open_rounded,
              color: Color(0xFF0284C7),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mapping.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  mapping.parentPath,
                  style: TextStyle(height: 1.45, color: pathColor),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text(accountLabel),
                      backgroundColor: const Color(
                        0x140EA5E9,
                      ).withValues(alpha: isDarkMode ? 0.22 : 0.08),
                      labelStyle: TextStyle(
                        color: isDarkMode
                            ? Colors.white.withValues(alpha: 0.92)
                            : const Color(0xFF0369A1),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Chip(
                      label: const Text('Pasta pai'),
                      backgroundColor: chipMutedBackground,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            tooltip: 'Remover vinculo',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final top = isDarkMode
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.92);
    final bottom = isDarkMode
        ? Colors.white.withValues(alpha: 0.03)
        : Colors.white.withValues(alpha: 0.68);
    final borderColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.84);
    final shadowColor = isDarkMode
        ? Colors.black.withValues(alpha: 0.45)
        : const Color(0x120F172A);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [top, bottom],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(color: shadowColor, blurRadius: 40, offset: Offset(0, 20)),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _AccentBadge extends StatelessWidget {
  const _AccentBadge({
    required this.icon,
    required this.label,
    required this.toneColor,
  });

  final IconData icon;
  final String label;
  final Color toneColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: toneColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: toneColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(color: toneColor, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type});

  final GitAccountType type;

  @override
  Widget build(BuildContext context) {
    final isProfessional = type == GitAccountType.professional;
    final backgroundColor = isProfessional
        ? const Color(0x1416A34A)
        : const Color(0x144F46E5);
    final labelColor = isProfessional
        ? const Color(0xFF15803D)
        : const Color(0xFF4338CA);

    return Chip(
      label: Text(_GitManagementViewState._accountTypeLabel(type)),
      backgroundColor: backgroundColor,
      labelStyle: TextStyle(color: labelColor, fontWeight: FontWeight.w700),
    );
  }
}

class _GradientAvatar extends StatelessWidget {
  const _GradientAvatar({
    required this.label,
    required this.type,
    required this.size,
  });

  final String label;
  final GitAccountType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = type == GitAccountType.professional
        ? const [Color(0xFF059669), Color(0xFF10B981)]
        : const [Color(0xFF4F46E5), Color(0xFF8B5CF6)];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size / 2.6),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.34,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _EmptyBlockState extends StatelessWidget {
  const _EmptyBlockState({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final containerColor = isDarkMode
        ? const Color(0xFF0F172A).withValues(alpha: 0.55)
        : Colors.white.withValues(alpha: 0.54);
    final borderColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.84);
    final iconBackground = isDarkMode
        ? Colors.white.withValues(alpha: 0.07)
        : const Color(0xFFF2F4F7);
    final iconColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.70)
        : const Color(0xFF667085);
    final descriptionColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.70)
        : const Color(0xFF667085);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(height: 1.55, color: descriptionColor),
          ),
        ],
      ),
    );
  }
}

class _EmptyInlineState extends StatelessWidget {
  const _EmptyInlineState({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final containerColor = isDarkMode
        ? const Color(0xFF0F172A).withValues(alpha: 0.62)
        : Colors.white.withValues(alpha: 0.64);
    final iconBackground = isDarkMode
        ? Colors.white.withValues(alpha: 0.07)
        : const Color(0xFFF2F4F7);
    final iconColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.70)
        : const Color(0xFF667085);
    final titleColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.92)
        : const Color(0xFF101828);
    final descriptionColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.72)
        : const Color(0xFF667085);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(height: 1.45, color: descriptionColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _firstLetter(String value) {
  if (value.isEmpty) {
    return '?';
  }
  return value.substring(0, 1).toUpperCase();
}

class _AccountFormData {
  const _AccountFormData({
    required this.alias,
    required this.userName,
    required this.email,
    required this.type,
  });

  final String alias;
  final String userName;
  final String email;
  final GitAccountType type;
}

class _FolderMappingFormData {
  const _FolderMappingFormData({
    required this.label,
    required this.parentPath,
    required this.accountId,
  });

  final String label;
  final String parentPath;
  final String accountId;
}
