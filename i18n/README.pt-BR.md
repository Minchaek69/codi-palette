<div align="center">

# Template inicial em Flutter para o projeto final de GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · **Português (BR)** · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Copie com **Use this template** e vá trocando o app de exemplo "Gachigaja" (같이가자, que significa "Vamos juntos") pelo seu próprio app enquanto cumpre os elementos obrigatórios do projeto final de GAI3008. As três telas (lista · detalhe · formulário) leem e gravam dados no json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Guia do projeto final](https://hongsw.github.io/gai3008-final-starter/guide/) · [Comece em 5 minutos](#comece-em-5-minutos) · [Guia](../docs/guide/README.md) · [Prompts](../docs/prompts/README.md) · [Materiais de estudo](../docs/learn/README.md) · [Slides das aulas](../docs/learn/lectures/README.md) (documentação em coreano)

<img src="../docs/screenshots/hero.png" alt="As três telas: lista · detalhe · formulário de cadastro" width="860">

</div>

"Gachigaja" é um app de exemplo para guardar os lugares que você gostaria de conhecer com alguém. No seu repositório criado a partir do template, você vai transformando este app no seu app da prova intermediária e cumprindo, um por um, os elementos obrigatórios do projeto final. Este README reúne a organização do repositório e onde fica cada documento; o passo a passo está em [docs/guide/](../docs/guide/README.md) (documentação em coreano).

Sumário: [Funcionalidades](#funcionalidades) · [Galeria de telas](#galeria-de-telas) · [Comece em 5 minutos](#comece-em-5-minutos) · [Mapa da documentação](#mapa-da-documentação) · [Stack técnica](#stack-técnica-e-fundamentos) · [Guia do projeto final v2.3](#relação-com-o-guia-do-projeto-final-v23) · [Privacidade](#aviso-de-privacidade)

---

## Funcionalidades

| Tela | Fundamentos demonstrados |
|---|---|
| Lista | `FutureBuilder` com quatro estados (carregando · erro · vazio · dados), GET no json-server |
| Detalhe | Favoritos compartilhados com Provider, transição `Hero`, card de sugestão de IA (resposta preparada com antecedência) |
| Formulário de cadastro · edição | Validação com `Form`, POST · PATCH, comparação entre um exemplo de dark pattern e a versão honesta |
| Telas 4 · 5 | Espaços vazios para trocar pelas telas do seu app (`todo_screen.dart`) |

O [site de demonstração](https://hongsw.github.io/gai3008-final-starter/) funciona sem servidor, com uma lista em memória (`DEMO=true`), então, ao recarregar a página, os dados voltam ao estado inicial. No menu ☰ você mesmo pode ativar os quatro estados, o exemplo de dark pattern e Reduzir movimento (Reduce Motion).

## Galeria de telas

Estas são as telas dos quatro estados do FutureBuilder. O usuário sempre sabe o que o app está fazendo no momento.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Carregando" width="180"><br><sub>Carregando</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Erro" width="180"><br><sub>Erro · Tentar novamente</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Lista vazia" width="180"><br><sub>Lista vazia</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Dados" width="180"><br><sub>Dados</sub></td>
  </tr>
</table>

<details>
<summary><b>Ver mais 6 telas: gravação, estado compartilhado e dark pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Validação do formulário" width="220"><br><sub>Validação: com campo vazio, não salva</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Lista após POST" width="220"><br><sub>Após o POST, aparece na lista</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Detalhe após PATCH" width="220"><br><sub>Após o PATCH, o detalhe é atualizado</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Favorito e card de IA no detalhe" width="220"><br><sub>Detalhe: favorito e card de exemplo de IA</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Favoritos compartilhados na lista" width="220"><br><sub>Compartilhado via Provider: corações e contagem na lista</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Comparação de dark pattern" width="220"><br><sub>Exemplo de dark pattern e versão honesta</sub></td>
  </tr>
</table>

</details>

---

## Comece em 5 minutos

Pré-requisitos: Flutter 3.44 ou superior, Node.js 18 ou superior.

1. Copie para o seu repositório: no topo da página do GitHub, clique em **Use this template** → Create a new repository e depois faça `git clone`.
2. Suba o servidor (terminal A): rode `cd server && npm i && npm run mock` e os dados aparecem em http://localhost:3000/places .
3. Rode o app (terminal B): rode `flutter pub get && flutter run -d chrome`. Também funciona no macOS, no emulador Android e em um dispositivo físico.
4. As três verificações: faça o commit quando `flutter analyze && flutter test && flutter build web` passar por completo.
5. Primeiro commit: preencha [docs/goal.md](../docs/goal.md) e escreva `AI: 도구 / 받아들임 / 고침 / 버림` (ferramenta / aceito / alterado / descartado) na última linha da mensagem de commit.

| Onde rodar | Endereço do servidor | Como mudar |
|---|---|---|
| Chrome · macOS · simulador iOS | `http://localhost:3000` | Padrão |
| Emulador Android | `http://10.0.2.2:3000` | Padrão (automático) |
| Dispositivo físico (mesmo Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Sem servidor (modo demo) | Nenhum | `--dart-define=DEMO=true` |

Se travar, comece por [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Depois, siga para o [passo 1 do guia](../docs/guide/01-run-structure.md).

---

## O que está incluído

<details>
<summary><b>Expandir a estrutura de pastas</b></summary>

```text
gai3008-final-starter/
├── README.md                 ← 지금 이 문서 (저장소 소개 · 문서 지도)
├── AGENTS.md                 ← AI 코딩 도구에게 주는 작업 규칙
├── lib/
│   ├── main.dart             ← 앱 시작, Repository 고르기(json-server / 데모)
│   ├── config.dart           ← 서버 주소는 여기 한 곳에서만
│   ├── models/               ← Place (fromJson · toJson)
│   ├── data/                 ← Repository: 서버와 이야기하는 유일한 층
│   ├── viewmodels/           ← ChangeNotifier: 화면들이 공유하는 상태
│   ├── screens/              ← 목록 · 상세 · 폼 · 화면 4·5 자리
│   └── widgets/              ← 4상태 화면, 움직임, 다크패턴 비교, AI 제안 카드, 메뉴
├── test/                     ← 위젯 테스트 + 가짜 Repository(fakes.dart)
├── server/                   ← json-server 0.17.4 (db.json, db.seed.json, npm run mock)
├── docs/
│   ├── guide/                ← 단계 1~10 진행 가이드, 막힐 때, 제출 체크리스트
│   ├── prompts/              ← 단계별 기획 · 구현 · 검증 · 리뷰 프롬프트 40개
│   ├── learn/                ← 주제별 학습 자료 (공식 문서 · 논문 · 영상)
│   │   └── lectures/         ← 주차별 강의자료 PDF (1~7주 · 11~14주 + 기말 가이드 v2.3)
│   ├── goal.md · menu.md · progress.md   ← 내가 채우는 양식 3종
│   ├── CHANGELOG.md          ← 템플릿이 바뀐 기록
│   └── screenshots/          ← 템플릿 실행 화면 11장 + hero.png
└── .github/workflows/pages.yml  ← 데모 사이트 배포 (원본 저장소에서만 동작)
```

</details>

(Os comentários da árvore estão em coreano.) `lib/` é dividido em três camadas: tela → ViewModel → Repository. Em `server/` fica o json-server, e em `docs/` ficam o guia, os prompts, os materiais de estudo e os modelos para preencher.

---

## Mapa da documentação

Todos os documentos abaixo estão escritos em coreano; a tradução automática do navegador ajuda na leitura.

```mermaid
flowchart LR
    R["README.md<br/>저장소 소개"] --> G["docs/guide<br/>단계 1~10 진행"]
    R --> P["docs/prompts<br/>프롬프트 40개"]
    R --> L["docs/learn<br/>학습 자료"]
    R --> F["docs 양식<br/>goal · menu · progress"]
    L --> K["docs/learn/lectures<br/>주차별 강의자료 PDF"]
    G -->|"강의자료 다시 보기"| K
    G <-->|"단계마다 링크"| P
    G -->|"더 공부하기"| L
    G -->|"채워서 커밋"| F
    P -->|"AI 기록 커밋 줄"| A["AGENTS.md<br/>AI 작업 규칙"]
    G --> C["제출 체크리스트<br/>12/23 v2.0"]
```

(Os rótulos do diagrama estão em coreano.)

| Documento | O que tem | Quando ler |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Cronograma (10/12 → 23/12), tabela dos 12 elementos obrigatórios, sumário dos passos 1–10 | No começo e ao escolher o passo do dia |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Para cada passo: objetivo · diagrama · código principal · o que mudar · autoverificação · erros comuns | Durante o passo correspondente |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Tabela sintoma → causa → solução (endereço do emulador, porta, CORS etc.) | Quando travar |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | Checklist de entrega de 23/12 + modelo de README para a entrega (os 7 itens do capítulo 4 do guia) | Na reta final |
| [docs/prompts/README.md](../docs/prompts/README.md) | Como escrever prompts para IA, ciclo planejamento → implementação → verificação → revisão, tabela passo × 4 tipos | Antes de usar ferramentas de IA |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | Prompts one-shot para copiar e colar (4 por passo) | Ao fazer o passo com IA |
| [docs/learn/README.md](../docs/learn/README.md) | Mapa de estudo autônomo: 12 temas, leituras por passo, coletânea de artigos científicos | Quando quiser entender melhor o porquê |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Slides semanais das aulas em PDF (tabela de semana · tema · páginas · passo relacionado) | Para revisar a aula, ou a partir do "rever os slides" de cada passo |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Plano do projeto final · extensões escolhidas e deixadas de fora · uma linha por commit | Do primeiro commit em diante, a cada commit |
| [AGENTS.md](../AGENTS.md) | Commit depois das três verificações, linha de registro de IA, proibição de comandos que reescrevem o histórico, regras de código | Ao delegar tarefas a uma ferramenta de IA |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | Como o template mudou da 1ª à 4ª revisão | Para acompanhar as mudanças do template original |

Temas de estudo: [Fundamentos de widgets em Flutter](../docs/learn/flutter-basics.md) · [Assincronia e rede](../docs/learn/async-networking.md) · [Gerenciamento de estado](../docs/learn/state-management.md) · [Formulários e validação](../docs/learn/forms-validation.md) · [Movimento e acessibilidade](../docs/learn/motion-accessibility.md) · [Testes](../docs/learn/testing.md) · [REST e json-server](../docs/learn/rest-json-server.md) · [Git e versionamento](../docs/learn/git-versioning.md) · [Programação em par com IA](../docs/learn/ai-pair-programming.md) · [Dark patterns e ética](../docs/learn/dark-patterns-ethics.md) · [Heurísticas de UX](../docs/learn/ux-heuristics.md) · [Publicação de apps](../docs/learn/app-release.md)

---

## Stack técnica e fundamentos

| Área | O que é usado | Onde |
|---|---|---|
| App | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Estado | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Rede | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Servidor | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Testes | Testes de widget com `flutter_test` + Repository falso | `test/` |
| Deploy | GitHub Actions → GitHub Pages (build em modo demo) | `.github/workflows/pages.yml` |

O código usa só os fundamentos vistos em aula. Os únicos pacotes externos são `provider` e `http`.

1. Estrutura em três camadas: a tela não conhece o servidor e só faz pedidos ao ViewModel. O único lugar que se comunica com o servidor é o Repository, então nos testes e no modo demo basta trocar o Repository.
2. Estado em um só lugar: a tela apenas lê o estado e, para mudá-lo, chama um método do ViewModel. Quando o estado muda, chama-se `notifyListeners()`.
3. Não esconder os quatro estados: carregando · erro · vazio · dados aparecem todos na tela.
4. Movimento só quando há motivo: há uma única animação, a que liga o contexto entre as telas, e se `MediaQuery.disableAnimations` (Reduzir movimento) estiver ativado, ela é respeitada.
5. Verificar e depois fazer commit: só entram mudanças que passam em `flutter analyze && flutter test && flutter build web`, em commits pequenos. Comandos que reescrevem o histórico (`--force`, `rebase`, `reset --hard`, `--amend`) não são usados.

---

## Relação com o guia do projeto final v2.3

Este template já traz, como exemplos funcionando, os elementos obrigatórios do guia do projeto final v2.3 (pelo menos 3 de 5 telas funcionando, Future · async/await, distinção entre Stateless · Stateful, validação com Form, quatro estados do FutureBuilder etc.). A lista completa dos 12 elementos e como verificá-los está na [tabela de elementos obrigatórios no sumário do guia](../docs/guide/README.md). O guia v2.3 aponta quatro ênfases do projeto final como "o que muda em relação à prova intermediária". Veja onde conferir cada uma no template:

| Ênfase | No template | Guia · estudo |
|---|---|---|
| **① Um app que funciona de verdade** | As três páginas lista · detalhe · formulário leem (GET) e gravam (POST · PATCH → altera `server/db.json`) no json-server. Mostra os quatro estados carregando · erro · vazio · dados. Ao favoritar no detalhe, o coração na lista também muda (compartilhado via Provider) | [Passo 2](../docs/guide/02-model-repository.md) · [Passo 3](../docs/guide/03-futurebuilder-states.md) · [Passo 4](../docs/guide/04-provider.md) · [Passo 5](../docs/guide/05-form-write.md) · [Gerenciamento de estado](../docs/learn/state-management.md) |
| **② Animação** | Um único `Hero` de lista → detalhe com um comentário "por que isso se move"; com ☰ → Reduzir movimento (Reduce Motion) ativado, a transição é imediata, sem animação | [Passo 6](../docs/guide/06-animation-motion.md) · [Movimento e acessibilidade](../docs/learn/motion-accessibility.md) |
| **③ Colaboração com IA** | Regras do `AGENTS.md`, `AI: 도구 / 받아들임 / 고침 / 버림` (ferramenta / aceito / alterado / descartado) na última linha de cada commit, card de sugestão de IA dentro do app (resposta preparada com antecedência) | [Passo 7](../docs/guide/07-ai-collaboration.md) · [Prompts](../docs/prompts/README.md) · [Programação em par com IA](../docs/learn/ai-pair-programming.md) |
| **④ Um design que inclui um dark pattern** | Com ☰ → exemplo de dark pattern ativado, o formulário mostra lado a lado o "exemplo de dark pattern" (opção pré-marcada) e a versão honesta | [Passo 8](../docs/guide/08-dark-pattern.md) · [Dark patterns e ética](../docs/learn/dark-patterns-ethics.md) |

Na entrega final (23/12, tag `v2.0`), reescreva este README como um relatório do seu app, seguindo os 7 itens do [modelo de README para a entrega](../docs/guide/submission-checklist.md).

---

## Aviso de privacidade

- Não coloque nome real · número de matrícula · contato no README, nos commits, em `docs/`, em `server/db.json` nem em capturas de tela. Escreva avaliações de usuários como "Usuário A".
- Não coloque chaves de API · senhas no código nem nos commits. Um segredo que já foi enviado com push continua no histórico mesmo depois de apagado, então troque a chave.
- O mesmo vale ao enviar prompts para ferramentas de IA: apague os dados pessoais do texto original das avaliações antes de colar.

## Contribuição · Licença · Avisos

- Registre erros e sugestões de melhoria nas Issues deste repositório. Os alunos matriculados trabalham no próprio repositório (a cópia do template) e não fazem push diretamente neste repositório original.
- Não há um arquivo de licença open source separado. Os alunos de GAI3008-01 podem copiar e modificar livremente para o trabalho final; para reutilizar os documentos com outros fins, pergunte pelas Issues.
- Os slides semanais em PDF são o material usado na disciplina GAI3008-01, aqui publicado. Imagens e citações externas nos slides mantêm a indicação da fonte original.
- Os direitos autorais dos documentos, artigos e vídeos externos dos materiais de estudo pertencem aos respectivos autores. Este repositório apenas indica os links e as fontes.
- O "exemplo gerado por IA" dentro do app não chama uma IA em tempo real; ele mostra um texto preparado com antecedência.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Universidade Yonsei, material didático de GAI3008-01)
