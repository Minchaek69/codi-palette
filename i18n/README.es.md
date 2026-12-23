<div align="center">

# Plantilla inicial de Flutter para el proyecto final de GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · **Español** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Cópiala con **Use this template** y ve sustituyendo la app de ejemplo "Gachigaja" (같이가자, que significa "Vamos juntos") por tu propia app mientras completas los elementos obligatorios del proyecto final de GAI3008. Las tres pantallas (lista · detalle · formulario) leen y escriben datos en json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Guía del proyecto final](https://hongsw.github.io/gai3008-final-starter/guide/) · [Inicio en 5 minutos](#inicio-en-5-minutos) · [Guía](../docs/guide/README.md) · [Prompts](../docs/prompts/README.md) · [Materiales de aprendizaje](../docs/learn/README.md) · [Diapositivas de clase](../docs/learn/lectures/README.md) (documentación en coreano)

<img src="../docs/screenshots/hero.png" alt="Las tres pantallas: lista · detalle · formulario de alta" width="860">

</div>

"Gachigaja" es una app de ejemplo para guardar los sitios que te gustaría visitar con alguien. En el repositorio que creas a partir de la plantilla, vas convirtiendo esta app en tu app del examen parcial y completas uno a uno los elementos obligatorios del proyecto final. Este README reúne la estructura del repositorio y dónde está cada documento; el paso a paso está en [docs/guide/](../docs/guide/README.md) (documentación en coreano).

Índice: [Funciones](#funciones) · [Galería de pantallas](#galería-de-pantallas) · [Inicio en 5 minutos](#inicio-en-5-minutos) · [Mapa de la documentación](#mapa-de-la-documentación) · [Stack técnico](#stack-técnico-y-fundamentos) · [Guía del proyecto final v2.3](#relación-con-la-guía-del-proyecto-final-v23) · [Privacidad](#aviso-de-privacidad)

---

## Funciones

| Pantalla | Fundamentos que muestra |
|---|---|
| Lista | `FutureBuilder` con cuatro estados (carga · error · vacío · datos), GET a json-server |
| Detalle | Favoritos compartidos con Provider, transición `Hero`, tarjeta de sugerencia de IA (respuesta preparada de antemano) |
| Formulario de alta · edición | Validación con `Form`, POST · PATCH, comparación entre un ejemplo de patrón oscuro y su versión honesta |
| Pantallas 4 · 5 | Huecos vacíos para sustituir por pantallas de tu app (`todo_screen.dart`) |

El [sitio de demostración](https://hongsw.github.io/gai3008-final-starter/) funciona sin servidor, con una lista guardada en memoria (`DEMO=true`), así que al recargar vuelve a los datos iniciales. Desde el menú ☰ puedes activar tú mismo los cuatro estados, el ejemplo de patrón oscuro y Reducir movimiento (Reduce Motion).

## Galería de pantallas

Estas son las pantallas de los cuatro estados de FutureBuilder. El usuario siempre sabe qué está haciendo la app en ese momento.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Cargando" width="180"><br><sub>Cargando</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Error" width="180"><br><sub>Error · Reintentar</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Lista vacía" width="180"><br><sub>Lista vacía</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Datos" width="180"><br><sub>Datos</sub></td>
  </tr>
</table>

<details>
<summary><b>Ver 6 pantallas más: escritura, estado compartido y patrón oscuro</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Validación del formulario" width="220"><br><sub>Validación: con un campo vacío no se guarda</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Lista tras el POST" width="220"><br><sub>Tras el POST, aparece en la lista</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Detalle tras el PATCH" width="220"><br><sub>Tras el PATCH, el detalle se actualiza</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Favoritos y tarjeta de IA en el detalle" width="220"><br><sub>Detalle: favoritos y tarjeta de ejemplo de IA</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Favoritos compartidos en la lista" width="220"><br><sub>Compartido con Provider: corazones y contador en la lista</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Comparación de patrón oscuro" width="220"><br><sub>Ejemplo de patrón oscuro y versión honesta</sub></td>
  </tr>
</table>

</details>

---

## Inicio en 5 minutos

Requisitos: Flutter 3.44 o superior, Node.js 18 o superior.

1. Cópiala a tu repositorio: en la parte superior de GitHub pulsa **Use this template** → Create a new repository y luego haz `git clone`.
2. Arranca el servidor (terminal A): ejecuta `cd server && npm i && npm run mock` y verás los datos en http://localhost:3000/places .
3. Ejecuta la app (terminal B): ejecuta `flutter pub get && flutter run -d chrome`. También funciona en macOS, en el emulador de Android y en un dispositivo físico.
4. Las tres comprobaciones: haz commit cuando `flutter analyze && flutter test && flutter build web` pase por completo.
5. Primer commit: rellena [docs/goal.md](../docs/goal.md) y escribe `AI: 도구 / 받아들임 / 고침 / 버림` (herramienta / aceptado / modificado / descartado) en la última línea del mensaje de commit.

| Destino | Dirección del servidor | Cómo cambiarla |
|---|---|---|
| Chrome · macOS · simulador de iOS | `http://localhost:3000` | Valor por defecto |
| Emulador de Android | `http://10.0.2.2:3000` | Valor por defecto (automático) |
| Dispositivo físico (misma Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Sin servidor (modo demo) | Ninguna | `--dart-define=DEMO=true` |

Si te atascas, empieza por [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Después sigue con el [paso 1 de la guía](../docs/guide/01-run-structure.md).

---

## Qué contiene

<details>
<summary><b>Desplegar la estructura de carpetas</b></summary>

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

(Los comentarios del árbol están en coreano.) `lib/` se divide en tres capas: pantalla → ViewModel → Repository. En `server/` está json-server, y en `docs/` están la guía, los prompts, los materiales de aprendizaje y las plantillas para rellenar.

---

## Mapa de la documentación

Todos los documentos enlazados a continuación están escritos en coreano; puedes leerlos con la traducción automática del navegador.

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

(Las etiquetas del diagrama están en coreano.)

| Documento | Qué contiene | Cuándo leerlo |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Calendario (10/12 → 23/12), tabla de los 12 elementos obligatorios, índice de los pasos 1–10 | Al empezar y al elegir el paso de hoy |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Para cada paso: objetivo · diagrama · código clave · qué cambiar · autocomprobación · errores frecuentes | Al hacer ese paso |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Tabla síntoma → causa → solución (dirección del emulador, puertos, CORS, etc.) | Cuando te atascas |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | Lista de comprobación para la entrega del 23/12 + plantilla de README para la entrega (los 7 apartados del capítulo 4 de la guía) | Al cerrar el proyecto |
| [docs/prompts/README.md](../docs/prompts/README.md) | Cómo escribir prompts para IA, ciclo planificación → implementación → verificación → revisión, tabla paso × 4 tipos | Antes de usar herramientas de IA |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | Prompts de un solo intento para copiar y pegar (4 por paso) | Al hacer ese paso con IA |
| [docs/learn/README.md](../docs/learn/README.md) | Mapa de autoestudio: 12 temas, lecturas por paso, colección de artículos | Cuando quieres entender mejor el porqué |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Diapositivas de clase semanales en PDF (tabla de semana · tema · páginas · paso relacionado) | Al repasar la clase, o desde el "repasar las diapositivas" de cada paso |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Plan del proyecto final · ampliaciones elegidas y descartadas · una línea por commit | Desde el primer commit, en cada commit |
| [AGENTS.md](../AGENTS.md) | Commit tras las tres comprobaciones, línea de registro de IA, prohibición de comandos que reescriben el historial, reglas de código | Al delegar trabajo en una herramienta de IA |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | Cómo cambió la plantilla de la 1.ª a la 4.ª revisión | Para seguir los cambios de la plantilla original |

Temas de aprendizaje: [Fundamentos de widgets de Flutter](../docs/learn/flutter-basics.md) · [Asincronía y red](../docs/learn/async-networking.md) · [Gestión de estado](../docs/learn/state-management.md) · [Formularios y validación](../docs/learn/forms-validation.md) · [Movimiento y accesibilidad](../docs/learn/motion-accessibility.md) · [Pruebas](../docs/learn/testing.md) · [REST y json-server](../docs/learn/rest-json-server.md) · [Git y versiones](../docs/learn/git-versioning.md) · [Programación en pareja con IA](../docs/learn/ai-pair-programming.md) · [Patrones oscuros y ética](../docs/learn/dark-patterns-ethics.md) · [Heurísticas de UX](../docs/learn/ux-heuristics.md) · [Publicación de apps](../docs/learn/app-release.md)

---

## Stack técnico y fundamentos

| Área | Qué se usa | Dónde |
|---|---|---|
| App | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Estado | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Red | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Servidor | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Pruebas | Pruebas de widgets con `flutter_test` + Repository falso | `test/` |
| Despliegue | GitHub Actions → GitHub Pages (build en modo demo) | `.github/workflows/pages.yml` |

El código solo usa los fundamentos vistos en clase. Las únicas dependencias externas son `provider` y `http`.

1. Estructura de tres capas: la pantalla no sabe nada del servidor; solo le hace peticiones al ViewModel. El único lugar que se comunica con el servidor es el Repository, así que en las pruebas y en el modo demo basta con cambiar el Repository.
2. El estado, en un solo sitio: la pantalla solo lee el estado y, para cambiarlo, llama a un método del ViewModel. Cuando el estado cambia, se llama a `notifyListeners()`.
3. No ocultar los cuatro estados: carga · error · vacío · datos aparecen todos en pantalla.
4. Movimiento solo cuando hay un motivo: hay una sola animación, la que enlaza el contexto entre pantallas, y si `MediaQuery.disableAnimations` (Reducir movimiento) está activado, se respeta tal cual.
5. Comprobar y luego hacer commit: solo se suben cambios que pasan `flutter analyze && flutter test && flutter build web`, en commits pequeños. No se usan comandos que reescriben el historial (`--force`, `rebase`, `reset --hard`, `--amend`).

---

## Relación con la guía del proyecto final v2.3

Esta plantilla ya incluye, como ejemplos que funcionan, los elementos obligatorios de la guía del proyecto final v2.3 (al menos 3 de las 5 pantallas funcionando, Future · async/await, distinción Stateless · Stateful, validación con Form, los cuatro estados de FutureBuilder, etc.). La lista completa de los 12 elementos y cómo comprobarlos está en la [tabla de elementos obligatorios del índice de la guía](../docs/guide/README.md). La guía v2.3 destaca cuatro énfasis del proyecto final como "lo que cambia respecto al parcial". A continuación verás dónde comprobar cada uno en la plantilla.

| Énfasis | En la plantilla | Guía · estudio |
|---|---|---|
| **① Una app que funciona de verdad** | Las tres páginas lista · detalle · formulario leen (GET) y escriben (POST · PATCH → cambia `server/db.json`) en json-server. Se muestran los cuatro estados carga · error · vacío · datos. Al marcar un favorito en el detalle, el corazón de la lista cambia también (compartido con Provider) | [Paso 2](../docs/guide/02-model-repository.md) · [Paso 3](../docs/guide/03-futurebuilder-states.md) · [Paso 4](../docs/guide/04-provider.md) · [Paso 5](../docs/guide/05-form-write.md) · [Gestión de estado](../docs/learn/state-management.md) |
| **② Animación** | Un único `Hero` de lista → detalle con un comentario "por qué se mueve"; al activar ☰ → Reducir movimiento (Reduce Motion), la transición es inmediata y sin animación | [Paso 6](../docs/guide/06-animation-motion.md) · [Movimiento y accesibilidad](../docs/learn/motion-accessibility.md) |
| **③ Colaboración con IA** | Reglas de `AGENTS.md`, `AI: 도구 / 받아들임 / 고침 / 버림` (herramienta / aceptado / modificado / descartado) en la última línea de cada commit, tarjeta de sugerencia de IA dentro de la app (respuesta preparada de antemano) | [Paso 7](../docs/guide/07-ai-collaboration.md) · [Prompts](../docs/prompts/README.md) · [Programación en pareja con IA](../docs/learn/ai-pair-programming.md) |
| **④ Un diseño que incluye un patrón oscuro** | Al activar ☰ → ejemplo de patrón oscuro, el formulario muestra lado a lado el "ejemplo de patrón oscuro" (opción premarcada) y su versión honesta | [Paso 8](../docs/guide/08-dark-pattern.md) · [Patrones oscuros y ética](../docs/learn/dark-patterns-ethics.md) |

En la entrega final (23/12, etiqueta `v2.0`), reescribe este README como informe de tu app siguiendo los 7 apartados de la [plantilla de README para la entrega](../docs/guide/submission-checklist.md).

---

## Aviso de privacidad

- No pongas tu nombre real · número de estudiante · datos de contacto en el README, los commits, `docs/`, `server/db.json` ni en las capturas. Las reseñas de usuarios se escriben como "Usuario A".
- No pongas claves de API · contraseñas en el código ni en los commits. Un secreto que ya hayas subido sigue en el historial aunque lo borres, así que cambia la clave.
- Lo mismo vale cuando envías prompts a herramientas de IA: borra los datos personales del texto original de las reseñas antes de pegarlo.

## Contribuciones · Licencia · Avisos

- Deja los errores y las sugerencias de mejora en los Issues de este repositorio. Los estudiantes inscritos trabajan en su propio repositorio (la copia de la plantilla) y no hacen push directamente a este repositorio original.
- No hay un archivo de licencia de código abierto aparte. Los estudiantes de GAI3008-01 pueden copiarlo y modificarlo libremente para el proyecto final; si quieres reutilizar los documentos con otros fines, pregunta en los Issues.
- Las diapositivas semanales en PDF son el material usado en la clase GAI3008-01, publicado aquí. Las imágenes y citas externas dentro de las diapositivas conservan la atribución a su fuente original.
- Los derechos de autor de los documentos, artículos y vídeos externos de los materiales de aprendizaje pertenecen a sus autores originales. Este repositorio solo presenta los enlaces y las fuentes.
- El "ejemplo generado por IA" de la app no llama a una IA en tiempo real; muestra un texto preparado de antemano.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Universidad Yonsei, material del curso GAI3008-01)
