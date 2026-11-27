# Catálogo Pessoal de Filmes

Aplicativo desenvolvido em Flutter para a disciplina de Desenvolvimento Mobile II. Permite pesquisar filmes, organizar uma coleção pessoal e manter os dados associados à conta autenticada do usuário.

## Objetivo

O projeto evolui o catálogo desenvolvido anteriormente, incorporando autenticação, persistência em nuvem, funcionamento offline, integração com serviço externo e organização arquitetural baseada em MVVM.

## Funcionalidades

- Cadastro e autenticação de usuários com Firebase Authentication.
- Manutenção da sessão e opção de logout.
- Cadastro, consulta, edição e exclusão de filmes pessoais.
- Armazenamento dos filmes no Cloud Firestore, separados por usuário.
- Pesquisa de filmes utilizando a iTunes Search API.
- Conversão dos resultados da API para modelos próprios da aplicação.
- Estados de carregamento, sucesso, lista vazia e erro.
- Cache local com SharedPreferences, separado por usuário.
- Consulta dos últimos dados disponíveis quando não há conexão.
- Seleção opcional de imagem pela galeria do dispositivo.
- Armazenamento local da imagem no diretório privado da aplicação.
- Interface adaptável a diferentes tamanhos de tela.
- Validação de formulários e recursos de acessibilidade.

## Tecnologias utilizadas

- Flutter e Dart
- Firebase Core
- Firebase Authentication
- Cloud Firestore
- SharedPreferences
- HTTP
- iTunes Search API
- image_picker
- path_provider
- Provider
- Firebase Local Emulator Suite

## Arquitetura

A aplicação utiliza o padrão MVVM (Model-View-ViewModel), com separação das responsabilidades:

- **Models:** representam os dados dos filmes e os resultados da API.
- **Views:** apresentam as telas e recebem as interações do usuário.
- **ViewModels:** controlam os estados da interface e as operações.
- **Repositories:** centralizam o acesso aos dados locais e ao Firestore.
- **Services:** executam operações específicas, como autenticação, pesquisa externa e seleção de imagens.

### Estrutura principal

```text
lib/
├── main.dart
├── models/
│   ├── filme.dart
│   └── filme_api.dart
├── repositories/
│   ├── filme_repository.dart
│   └── filme_repository_firestore.dart
├── screens/
│   ├── autenticacao_gate.dart
│   ├── autenticacao_screen.dart
│   ├── catalogo_screen.dart
│   ├── detalhe_filme_api_screen.dart
│   ├── detalhe_filme_screen.dart
│   ├── formulario_filme_screen.dart
│   └── pesquisa_filmes_screen.dart
├── services/
│   ├── auth_service.dart
│   ├── filme_service.dart
│   └── imagem_filme_service.dart
├── viewmodels/
│   ├── catalogo_ui_state.dart
│   ├── catalogo_view_model.dart
│   ├── pesquisa_filmes_ui_state.dart
│   └── pesquisa_filmes_view_model.dart
├── theme/
└── widgets/