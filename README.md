# Em(Pulso) no seu dia e no ritmo certo

Pulso, o aplicativo mobile criado para dar um em(pulso) no seu dia-a-dia! 


<img width="1536" height="1024" alt="Logo Pulso com Energia Neon" src="https://github.com/user-attachments/assets/ef55b252-8843-4b96-911e-e5a7a81d9de8" />

<div style="display: flex; align-items: center; gap: 24px; padding: 28px 32px; background: #1C0B40; border: 3px solid #0E0620; border-radius: 24px; box-shadow: 8px 8px 0 #C6FF3D">
        <div style="width: 104px; height: 104px; box-sizing: border-box; background: #FF2E93; border: 4px solid #0E0620; border-radius: 28px; box-shadow: 5px 5px 0 #C6FF3D; display: flex; align-items: center; justify-content: center">
          <svg aria-hidden="true" width="76" height="76" viewBox="0 0 100 100" fill="none">
            <path d="M8 54 H28 L36 36 L46 72 L54 48 H62 L71 60 L90 32" stroke="#FFF4E6" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"></path>
            <circle cx="90" cy="32" r="7" fill="#C6FF3D" stroke="#0E0620" stroke-width="3"></circle>
          </svg>
        </div>
        <p style="margin: 0; font-size: 92px; line-height: 0.9; font-weight: 700; letter-spacing: -5px; color: #FFF4E6">pulso<span style="color: #C6FF3D">.</span></p>
      </div>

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
<img width="923" height="913" alt="image" src="https://github.com/user-attachments/assets/6c743331-3ec7-43b4-8862-b40e09be17d4" />

2. **Login**: e-mail e senha → tela inicial.
<img width="926" height="915" alt="image" src="https://github.com/user-attachments/assets/03c675ed-a56d-4bcf-bc88-62c6e1b329b5" />

3. **Calendário**: mostra "Bem-vindo(a), Nome!" e o total de tarefas. Bolinhas: Rosa = dia com pendentes; Azul = dia com concluídas. Troque o mês pelas setas ou arrastando para os lados.
<img width="923" height="911" alt="image" src="https://github.com/user-attachments/assets/ef67aa40-7fdd-4d52-8008-1a0c5dc23948" />
<img width="927" height="911" alt="image" src="https://github.com/user-attachments/assets/81bbcd0e-d76b-434c-a764-aa7ddc1f7884" />

4. Toque em um dia para selecionar (toque de novo, ou em **ABRIR**, para ver a lista).
<img width="919" height="911" alt="image" src="https://github.com/user-attachments/assets/ad7ac772-a0a0-4dc3-8da3-c6ed4a90870c" />

5. **Lista do dia**: botão NOVA TAREFA, toque no cartão para concluir, arraste para a esquerda ou toque no ✕ para remover. As setas no topo navegam entre os dias.
<img width="919" height="916" alt="image" src="https://github.com/user-attachments/assets/55e3b9a9-a652-46d5-9743-a9c64e066d55" />
<img width="918" height="904" alt="image" src="https://github.com/user-attachments/assets/4d931875-7c55-48f7-b162-c88116044dd5" />


## Sobre o Firebase

O enunciado não exige Firebase funcionando. Por isso a persistência é local, mas isolada na camada `services/`: para migrar, basta criar versões de `AuthService` e `TaskService` usando `firebase_auth` e `cloud_firestore` com os mesmos métodos.
