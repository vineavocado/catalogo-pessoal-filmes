# Catálogo de Filmes

Aplicativo desenvolvido em Flutter para a disciplina de Desenvolvimento Mobile I.

## Objetivo

O Catálogo de Filmes permite cadastrar filmes em uma coleção pessoal, visualizar
os detalhes de cada item e editar as informações cadastradas.

Os dados são mantidos apenas em memória durante a execução do aplicativo.

## Funcionalidades

- Estado vazio quando não existem filmes cadastrados
- Cadastro de novos filmes
- Validação dos campos do formulário
- Listagem dinâmica dos filmes
- Visualização dos detalhes
- Edição de filmes existentes
- Navegação entre telas
- Layout adaptativo para diferentes larguras de tela
- Recursos básicos de acessibilidade

## Estrutura do projeto

```text
lib/
├── main.dart
├── models/
│   └── filme.dart
├── screens/
│   ├── catalogo_screen.dart
│   ├── detalhe_filme_screen.dart
│   └── formulario_filme_screen.dart
├── theme/
│   └── app_theme.dart
└── widgets/
    ├── estado_vazio.dart
    └── filme_card.dart