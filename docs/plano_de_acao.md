# Plano de Acao

## Objetivo

Construir uma aplicacao Flutter para gerenciar multiplas contas do GitHub e
garantir que cada projeto use a identidade correta nos commits, com foco em:

- cadastro de contas pessoais e profissionais;
- associacao de contas a pastas pai de projetos;
- troca rapida da conta ativa;
- protecao de dados sensiveis para nao expor credenciais no repositorio;
- arquitetura limpa com inversao de dependencias e uso de `bloc`/`cubit`.

## Premissas

- A aplicacao sera usada inicialmente em ambiente Windows.
- O app nao armazenara tokens em arquivos versionados.
- A identidade do commit sera aplicada via configuracao Git por repositorio ou
  por diretorio mapeado, respeitando `user.name` e `user.email`.
- Segredos e dados locais ficarao fora do controle de versao.

## Estrategia Tecnica

### 1. Fundacao da Arquitetura

- Organizar `lib/` em `core`, `features`, `app` e `injection`.
- Separar `domain`, `data` e `presentation` por responsabilidade.
- Configurar gerenciamento de estado com `flutter_bloc`.
- Criar servicos de persistencia local e execucao de comandos Git.

### 2. Dominio do Problema

- Modelar conta Git (`nome`, `email`, `apelido`, `tipo`).
- Modelar vinculo de pasta pai com conta padrao.
- Modelar estado da conta ativa e historico de ultima selecao.
- Criar casos de uso para salvar, listar, remover e selecionar contas.

### 3. Integracao com Git

- Identificar a melhor estrategia para aplicar identidade:
  - gravar `git config user.name` e `git config user.email` no repositorio;
  - opcionalmente preparar suporte futuro a regras por pasta pai.
- Isolar comandos Git atras de uma abstracao para testes e manutencao.
- Exibir feedback claro em caso de pasta sem repositorio Git.

### 4. Seguranca e Privacidade

- Nao persistir tokens nem chaves em arquivos versionados.
- Preparar armazenamento local para dados da aplicacao.
- Atualizar `.gitignore` se surgir qualquer arquivo sensivel local.

### 5. Interface Inicial

- Dashboard com conta ativa e resumo das pastas vinculadas.
- Lista de contas cadastradas.
- Formulario para adicionar/editar contas.
- Lista de mapeamentos entre pasta pai e conta.
- Acao para aplicar configuracao Git rapidamente.

## Fases de Execucao

### Fase 1 - Em execucao

- Criar plano de trabalho versionado.
- Configurar dependencias base.
- Montar esqueleto da arquitetura.
- Substituir a tela padrao por uma primeira interface funcional.

### Fase 2

- Implementar persistencia local.
- Implementar CRUD de contas.
- Implementar CRUD de mapeamentos por pasta.

### Fase 3

- Integrar comandos Git.
- Aplicar identidade no repositorio selecionado.
- Tratar erros e estados de carregamento.

### Fase 4

- Refinar UX, validacoes e testes.
- Documentar uso e cuidados com privacidade.

## Critrios de Aceite Iniciais

- O projeto deixa de usar a tela demo do Flutter.
- Existe estrutura de camadas coerente com clean architecture.
- E possivel cadastrar contas localmente.
- E possivel associar uma conta a uma pasta pai.
- A interface mostra estados com `Cubit`/`Bloc`.

## Execucao Iniciada

Passos iniciados neste momento:

1. criar este plano em Markdown;
2. configurar dependencias da base arquitetural;
3. implementar os modelos e casos de uso iniciais;
4. construir a primeira tela funcional de gerenciamento.
