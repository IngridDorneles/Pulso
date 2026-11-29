# Em(Pulso) no seu dia e no ritmo certo

Pulso, o aplicativo mobile criado para dar um em(pulso) no seu dia-a-dia! 


<img width="1536" height="1024" alt="Logo Pulso com Energia Neon" src="https://github.com/user-attachments/assets/ef55b252-8843-4b96-911e-e5a7a81d9de8" />



_________

Aplicativo Flutter de tarefas diárias com login/cadastro, calendário e lista de tarefas por dia.

- Toda tarefa nova começa como pendente (não concluída).
- A lista mostra primeiro as pendentes e depois as concluídas, cada grupo em ordem alfabética (sem diferenciar maiúsculas/minúsculas nem acentos).
- Tarefas podem ser adicionadas, removidas (arrastando para a esquerda ou no ✕, com opção de desfazer) e marcadas/desmarcadas como concluídas (tocando no cartão).
- Os dados ficam salvos no aparelho (`shared_preferences`), separados por usuário. O login é mantido entre aberturas do app.

## Identidade visual

Estilo neo-brutalista com paleta vibrante, criado do zero para este projeto:

| Cor | Hex | Uso |
|---|---|---|
| Creme | `#FFF4E6` | fundo |
| Noite violeta (Roxo) | `#1C0B40` | cabeçalhos |
| Magenta (Rosa) | `#FF2E93` | dia selecionado, pendentes |
| Lima (Verde) | `#C6FF3D` | botões principais, hoje |
| Ciano (azul) | `#2EE6FF` | concluídas |
| Tangerina | `#FF8A00` | remoção |

Elementos de assinatura: contornos grossos, sombras duras deslocadas (sem desfoque), cabeçalho com borda em "dente de serra", botões que afundam na própria sombra ao toque, fundo animado com formas geométricas na tela de login e calendário desenhado à mão (sem pacotes).

## Arquitetura (MVC + Services)

```
View (telas/widgets)  →  Controller (ChangeNotifier)  →  Service  →  LocalStorage
        ↑______________________ notifyListeners ______________|
```

- **Models**: dados puros (`UserModel`, `TaskModel`) com `toMap/fromMap`.
- **Services**: acesso aos dados (`AuthService`, `TaskService`, `LocalStorageService`). Para trocar por Firebase, basta reimplementar os services — as telas não mudam.
- **Controllers**: regras e estado (`AuthController`, `TaskController`).
- **Views**: telas que apenas exibem o estado e chamam os controllers.
- **AppScope**: `InheritedWidget` que injeta os controllers na árvore.

## Estrutura de pastas

```
pulso/
├── pubspec.yaml                      # dependências do projeto
├── analysis_options.yaml             # regras de lint
├── README.md
├── .gitignore
├── lib/
│   ├── main.dart                     # ponto de entrada: cria services e controllers
│   ├── app.dart                      # MaterialApp + AuthGate (login x calendário)
│   ├── core/
│   │   ├── app_scope.dart            # injeção dos controllers
│   │   ├── theme/
│   │   │   ├── app_colors.dart       # paleta
│   │   │   └── app_theme.dart        # ThemeData
│   │   └── utils/
│   │       ├── date_helper.dart      # datas em português
│   │       ├── task_sorter.dart      # REGRA: pendentes → concluídas, A–Z
│   │       ├── text_utils.dart       # normalização (acentos/maiúsculas)
│   │       └── validators.dart       # validação dos formulários
│   ├── models/
│   │   ├── task_model.dart
│   │   └── user_model.dart
│   ├── services/
│   │   ├── local_storage_service.dart
│   │   ├── auth_service.dart
│   │   └── task_service.dart
│   ├── controllers/
│   │   ├── auth_controller.dart
│   │   └── task_controller.dart
│   ├── views/
│   │   ├── auth/auth_page.dart       # Login + Cadastro
│   │   ├── home/home_page.dart       # Boas-vindas + calendário
│   │   └── tasks/tasks_page.dart     # Lista de tarefas do dia
│   └── widgets/
│       ├── add_task_sheet.dart       # folha "Nova tarefa"
│       ├── blob_background.dart      # fundo animado do login
│       ├── brutal_box.dart           # caixa com contorno + sombra dura
│       ├── ink_field.dart            # campo de texto estilizado
│       ├── pulse_calendar.dart       # calendário feito do zero
│       ├── punch_button.dart         # botão que afunda ao toque
│       ├── task_tile.dart            # cartão de tarefa
│       └── zigzag_clipper.dart       # borda dente de serra
└── test/
    ├── auth_service_test.dart
    ├── task_controller_test.dart
    ├── task_sorter_test.dart
    ├── validators_test.dart
    └── widget_test.dart
```

As pastas `android/`, `ios/`, `web/`, `windows/`, `linux/` e `macos/` são geradas pelo `flutter create` (passo 1 abaixo).

## Como executar

Requisitos: Flutter 3.22 ou superior.

```bash
# 1. Gere as pastas de plataforma (o nome precisa ser "pulso")
flutter create pulso
cd pulso

# 2. Copie por cima os arquivos deste repositório (lib/, test/, pubspec.yaml,
#    analysis_options.yaml, README.md, .gitignore), substituindo os existentes.

# 3. Instale as dependências e rode
flutter pub get
flutter test        # roda os testes
flutter run
```

## Fluxo do app

1. **Cadastro**: nome, e-mail, senha e confirmação. E ai volta para o login com o e-mail preenchido.
<img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/5f591a0d-82c9-4e62-bb29-474bddc8ab22" />

[print realizado via Android Studio]

2. **Login**: e-mail e senha → tela inicial.
<img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/134e7def-bd0f-4c07-8517-62c190b32792" />
[print realizado via Android Studio]

3. **Calendário**: mostra "Bem-vindo(a), Nome!" e o total de tarefas. Bolinhas: Magenta (Rosa) = dia com pendentes; Ciano (azul) = dia com concluídas. Troque o mês pelas setas ou arrastando para os lados.
<img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/6a137393-0b78-4d28-a28c-3f5e643d7895" />
[print realizado via Android Studio]

5. Toque em um dia para selecionar (toque de novo, ou em **ABRIR**, para ver a lista).
<img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/cd580df8-d178-495a-ae42-518a3a12b425" />
[print realizado via Android Studio]

6. **Lista do dia**: botão NOVA TAREFA, toque no cartão para concluir, arraste para a esquerda ou toque no ✕ para remover. As setas no topo navegam entre os dias.
<img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/0d0350c0-03f1-4c01-b409-6d94896229a5" />
<img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/91471c18-6ed7-4cdf-9b10-273b2360e03f" />
<img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/ca1f0d8a-f609-4f26-88fd-96c773682291" />
[print realizado via Android Studio]


## Sobre o Firebase

O enunciado não exige Firebase funcionando. Por isso a persistência é local, mas isolada na camada `services/`: para migrar, basta criar versões de `AuthService` e `TaskService` usando `firebase_auth` e `cloud_firestore` com os mesmos métodos.

## Testes realizados via Android Studio
<img width="953" height="1028" alt="image" src="https://github.com/user-attachments/assets/cec14aab-8c9d-4612-a9e5-1fe73c68e399" />

