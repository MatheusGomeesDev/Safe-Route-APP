<div align="center">

# SafeRoute

**Aplicativo de segurança para trilheiros e de coordenação de buscas e resgates em áreas remotas.**

[English](README.md) · [Português](README.pt-BR.md)

![Flutter](https://img.shields.io/badge/Flutter-3-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-fila%20offline-003B57?logo=sqlite&logoColor=white)
![OpenStreetMap](https://img.shields.io/badge/OpenStreetMap-mapas-7EBC6F?logo=openstreetmap&logoColor=white)
![i18n](https://img.shields.io/badge/i18n-PT%20%7C%20EN%20%7C%20ES-555555)

</div>

O SafeRoute (*Rota Segura*) permite ao trilheiro planejar a saída, gravar o percurso por GPS e enviar
um SOS mesmo sem sinal. As equipes de resgate veem as ocorrências ativas no mapa e dividem a área de
busca em setores. O backend está em [Safe-Route-API](https://github.com/MatheusGomeesDev/Safe-Route-API).

Protótipo funcional desenvolvido como Trabalho de Conclusão de Curso (Projeto Interdisciplinar V) do
curso de Tecnologia em Análise e Desenvolvimento de Sistemas da Universidade Tuiuti do Paraná
(Curitiba), em 2026.

<div align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Início com a trilha em andamento">
  <img src="docs/screenshots/plan-activity.png" width="200" alt="Preparando uma atividade">
  <img src="docs/screenshots/map-points.png" width="200" alt="Mapa com pontos colaborativos">
  <br>
  <img src="docs/screenshots/sos.png" width="200" alt="Confirmação de SOS">
  <img src="docs/screenshots/teams.png" width="200" alt="Ocorrências ativas e equipes de resgate">
  <img src="docs/screenshots/rescue-grid.png" width="200" alt="Grid de busca sobre a área da ocorrência">
</div>

## Funcionalidades

**Para o trilheiro**
- Preparar a atividade: trilha, previsão de retorno, presença de menores, previsão do tempo para o
  dia e tempo médio da trilha calculado pelo histórico.
- Gravar o percurso por GPS, com distância e tempo.
- Baixar o mapa da região antes de sair, para usar sem internet.
- Acionar o SOS. Sem sinal, o alerta fica numa fila no celular com o horário do acionamento e é
  enviado sozinho quando a conexão volta; os pontos de GPS funcionam do mesmo jeito.
- Cadastrar contatos de emergência.
- Ver e registrar pontos colaborativos no mapa (fonte de água, abrigo, perigo, passagem bloqueada e
  outros).

**Para as equipes de resgate**
- Ver as ocorrências ativas com a última posição, a rota e os contatos de emergência da vítima.
- Ativar o grid de busca sobre o mapa, assumir setores e marcá-los como verificados.
- Criar equipes e aprovar ou recusar pedidos de entrada (líder da equipe).

**Geral:** português, inglês e espanhol; tema claro e escuro.

## Destaques

- **Offline-first.** Quando o envio falha, o SOS e os pontos de GPS vão para uma fila local em
  SQLite. Um serviço de sincronização acompanha a conectividade, tenta de novo quando a rede volta e
  ao abrir o app, e envia os pontos de GPS em lote por atividade. O logout esvazia a fila antes de
  sair, para os dados de um usuário nunca irem com a sessão de outro.
- **Grid de busca no mapa.** As células de 100 m × 100 m são calculadas a partir das coordenadas da
  vítima (`lib/core/utils/grid_math.dart`) e desenhadas no mapa com o status de cada uma (não
  verificada, em busca, verificada).
- **Mapas offline.** Os tiles do mapa da região da trilha são baixados e guardados antes da saída.
- **Sem endereço fixo no código.** A URL da API entra no build com `--dart-define`.

## Tecnologias

| Área | Tecnologia |
|---|---|
| Framework | Flutter, Dart 3 |
| Estado | `provider` |
| Rede | `http` (REST + JWT) |
| Armazenamento local | `sqflite` (fila offline), `shared_preferences` (sessão) |
| Localização e conectividade | `geolocator`, `connectivity_plus` |
| Mapas | `flutter_map` com tiles do OpenStreetMap |
| Clima | [Open-Meteo](https://open-meteo.com/) (não precisa de chave) |

## Como rodar

**Pré-requisitos:** [Flutter](https://docs.flutter.dev/get-started/install) 3 e a
[SafeRoute API](https://github.com/MatheusGomeesDev/Safe-Route-API) rodando.

```bash
git clone https://github.com/MatheusGomeesDev/Safe-Route-APP.git
cd Safe-Route-APP
flutter pub get
```

O endereço da API é passado com `--dart-define=API_BASE_URL=...`. Sem ele, o app usa
`http://127.0.0.1:8080/api`.

| Onde o app roda | Comando |
|---|---|
| Navegador ou desktop, API na mesma máquina | `flutter run -d chrome` |
| Emulador Android, API na máquina | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api` |
| Celular na mesma rede Wi-Fi | `flutter run --dart-define=API_BASE_URL=http://<IP_DO_PC>:8080/api` |
| APK apontando para um servidor | `flutter build apk --release --dart-define=API_BASE_URL=http://<IP_DO_SERVIDOR>:8080/api` |

Para entrar, use uma das contas de demonstração da API, por exemplo `trilheiro@rotasegura.test`
(trilheiro) ou `admin@rotasegura.test` (administrador), com a senha `RotaSegura377`. A lista completa
está no [README do seed](https://github.com/MatheusGomeesDev/Safe-Route-API/blob/main/db_seed/README.pt-BR.md).

## Estrutura

```
lib/
├── core/        rede, banco local, GPS, sincronização offline, mapas offline, clima, tema
├── l10n/        traduções (pt, en, es)
├── models/      modelos de dados da API
├── providers/   estado de cada área do app
└── screens/     telas (auth, abas principais, trilheiro, resgate)
```

## Testes

```bash
flutter test
```

Um dos testes consulta a Open-Meteo de verdade e precisa de internet.

## Próximos passos

O SafeRoute reduz o risco dos dois cenários que motivaram o projeto (falta de sinal em campo e o
trilheiro que não volta no horário), mas não os elimina. Estes são os próximos passos que a equipe
mapeou durante o desenvolvimento.

**Funcionalidades de segurança**
- [ ] **Alerta de atraso** quando a atividade não for finalizada até a previsão de retorno mais uma
  margem de tolerância. A previsão já é gravada; é a prioridade número um.
- [ ] **Notificações automáticas** para os contatos de emergência quando um SOS for acionado, e push
  para as equipes de resgate quando uma ocorrência for criada.
- [ ] **Estado *Cancelada* para a ocorrência**, para encerrar um falso alarme como tal.
- [ ] **SOS sem atividade preparada**, e um jeito de um familiar comunicar um desaparecimento.
- [ ] **Guia de retorno** que sugira um caminho de volta com base no trajeto já gravado.
- [ ] **Tela de gestão de perfis**, para o administrador dar o perfil de Equipe de Resgate pelo app.
- [ ] **Moderação comunitária dos pontos colaborativos e das trilhas.** Hoje qualquer usuário pode
  marcar um ponto como inativo. A ideia é a própria comunidade de trilheiros manter pontos e trilhas
  atualizados, votando e avaliando cada um, com a confiabilidade subindo ou caindo conforme essas
  avaliações.
- [ ] **Integração com os canais oficiais de emergência** (193 / Corpo de Bombeiros).
- [ ] **A longo prazo:** comunicação por satélite e inteligência artificial para priorizar os setores
  de busca.

**App e publicação**
- [ ] **Publicação em loja.** Por ser protótipo, o app ainda usa o identificador padrão
  (`com.example.safe_route_app`), assina o build de release com a chave de debug e aceita HTTP sem
  TLS, porque a API do protótipo roda sem TLS.
- [ ] **Provedor de mapas.** O download prévio de tiles deve sair dos servidores públicos do
  OpenStreetMap para um provedor próprio ou pago, como exige a política de uso do OSM.
- [ ] Validações pendentes: execução no iOS e medição do consumo de bateria em campo.
