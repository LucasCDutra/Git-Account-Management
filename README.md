# Git Identity Manager (Flutter)

Aplicacao Flutter para gerenciar multiplas identidades (pessoal/profissional) e
aplicar a identidade correta por repositorio via Git (`user.name` e `user.email`).

## Por que existe

Quando voce usa duas contas (ex.: pessoal e trabalho) no mesmo computador, eh
comum acabar commitando com a identidade errada. Este app centraliza:

- cadastro de identidades (alias, user.name, user.email, tipo);
- selecao de conta ativa;
- aplicacao rapida da identidade em um repositorio especifico;
- verificacao do que esta configurado no Git do repositorio.

## Funcionalidades

- cadastro/remoção de contas Git;
- cadastro/remoção de vinculos por pasta (contextos);
- aplicacao de identidade no repositorio com `git config user.name` e `git config user.email`;
- verificacao da identidade configurada no repositorio (le `git config --get`);
- alternancia entre tema claro/escuro (dark/light) com persistencia local.

## Privacidade e dados

- nao salva tokens, chaves ou segredos;
- dados ficam apenas no armazenamento local da aplicacao (SharedPreferences);
- nenhuma configuracao eh escrita em arquivos versionados do repositorio.

## Requisitos

- Flutter instalado (SDK compativel com `sdk: ^3.10.7`);
- Git instalado e disponivel no PATH (o app executa o comando `git` via sistema);
- um repositorio valido (pasta contendo `.git`) para aplicar/verificar.

## Como rodar

```bash
flutter pub get
flutter run
```

## Como usar (fluxo rapido)

1. Clique em **Adicionar conta** e cadastre alias, `user.name` e `user.email`.
2. Em **Aplicacao rapida**, selecione a conta ativa.
3. Cole o caminho do repositorio (ex.: `C:\Projetos\meu_repo`).
4. Clique em **Aplicar** para setar a identidade local do repo.
5. Clique em **Verificar** para confirmar o que ficou configurado.

Validacao no terminal (opcional):

```powershell
git -C "C:\Projetos\meu_repo" config --get user.name
git -C "C:\Projetos\meu_repo" config --get user.email
```

## Estrutura (Clean-ish Architecture)

```text
lib/
  app/                 # tema, app root
  injection/           # DI (GetIt)
  features/
    git_management/
      domain/          # entidades, repositorio, usecases
      data/            # datasource local, execucao de comandos git
      presentation/    # cubit e paginas
```

## Dicas

- Se voce mudar DI, repositorios ou assinaturas de classes e der erro no Hot Reload,
  prefira **Hot Restart**.

## Plano de acao

O planejamento detalhado da implementacao esta em `docs/plano_de_acao.md`.
