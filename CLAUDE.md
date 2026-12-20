# Hinário IECA (mobile)

App Flutter do hinário da IECA: hinos, litanias, salmos e invocações.
Este ficheiro guarda as regras e decisões combinadas com o dono do projecto.
Segue-as em qualquer alteração. Responde e escreve sempre em português.

## Regras de design

- **Duas cores:** o branco é a cor principal (fundos e cartões) e o rosa é só a secundária, de realce.
  - Rosa de destaque `#CF3558` (`AppColors.primary`) só no que está activo ou é importante:
    - a acção principal
    - a aba activa
    - os favoritos
    - o refrão e a congregação
  - Rosa suave `#FDF0F3` (`AppColors.primarySoft`) para o fundo do refrão, dos ícones e da aba activa.
  - Os restantes tons são cinzentos neutros, definidos em `lib/ui/core/shared/app_colors.dart`.
- Todas as cores saem de `AppColors` e do `AppTheme`. Não escrevas cores soltas nos widgets.
- A fonte é a **Comfortaa** (`assets/fonts/Comfortaa`). Não a troques.
- Visual minimalista:
  - sem botões flutuantes coloridos
  - sem blocos de cor cheia
  - poucos ícones repetidos
- **Navegação:** uma barra inferior com 5 abas: Início, Hinos, Litanias, Salmos e Invocação. A aba activa tem uma pílula rosa suave.
- **Idioma:** um botão discreto "PT" no topo.
- **Leitor:** abre em painel.
  - O refrão e a congregação têm fundo rosa suave e texto escuro.
  - No rodapé há dois botões pequenos, "Anterior" à esquerda e "Próximo" à direita. O "Próximo" diz só "Próximo", sem o nome do item seguinte.
  - Há um botão de **ecrã inteiro**, ao lado de copiar e partilhar, em todos os leitores. Em ecrã inteiro só fica o conteúdo, sem cabeçalho, ferramentas, separadores nem botões Anterior e Próximo. Um botão pequeno no canto, ou o gesto de voltar, sai do ecrã inteiro.
- Litanias, salmos e invocações partilham um único ecrã genérico. Não voltes a criar ecrãs separados.
- Também partilham a camada de dados em `lib/feature/titled/`:
  - `TitledSqliteRepo` e `TitledSupabaseRepo` são as duas implementações. Cada tipo só define as suas `TitledTables`: as tabelas, a coluna de ligação e a ordem do conteúdo.
  - `TitledService` junta o conteúdo com os favoritos e o histórico.
  - `ServiceTitledAdapter` liga o serviço ao ecrã genérico.

  Não dupliques estes ficheiros por tipo.

## Início (dashboard)

- **Sem saudação.** Não voltes a pôr "Boa tarde" nem outras saudações.
- No topo fica um **cartão aleatório** (`home_random_card.dart`):
  - Mostra **só a primeira estrofe** ou o primeiro trecho de um hino, uma invocação, um salmo ou uma litania, escolhido ao acaso.
  - Tem a etiqueta do tipo: Hino N, Invocação, Salmo ou Litania.
  - Tem três botões:
    - **Ler completo**
    - **Outro**, que sorteia de novo e evita repetir o mesmo tipo duas vezes seguidas
    - Partilhar
  - As litanias **entram** no sorteio, por pedido do dono.
- Por baixo do cartão:
  - atalhos com as contagens numa grelha 2x2 (Hinos, Litanias, Salmos, Invocações): ícone, total e nome em cada cartão
  - a secção "Continuar a ler", com Recentes, Mais lidos e Favoritos

## Camada de dados

- Cada conteúdo (secção, hino, litania, salmo, invocação) tem:
  - uma interface de repositório (`*.repo.dart`)
  - duas implementações: `*.sqlite.repo.dart` e `*.supabase.repo.dart`
- A implementação é escolhida em `lib/config/repositories.dart`, conforme `DATA_SOURCE`.
- **O SQLite é o padrão** e funciona offline, com `assets/db/app.db`. O Supabase é opcional.
- A configuração vem do `.env`, por `--dart-define-from-file=.env` (ver `lib/config/env/app_env.dart`):

  ```
  DATA_SOURCE=sqlite        # ou supabase
  SUPABASE_URL=...
  SUPABASE_PUBLISHABLE_KEY=...
  ```

  Sem `.env`, a app usa o SQLite.
- **Favoritos, histórico e idioma ficam sempre no SQLite local** (`user.db`, em `lib/config/database/user_database.dart`), mesmo com `DATA_SOURCE=supabase`. Nunca os mandes para o Supabase.
- Os favoritos antigos são importados uma vez para o `user.db` (`legacy_user_data.dart`).

## Supabase

- `supabase/schema.sql` cria as 10 tabelas, com leitura pública.
- `supabase/seed/01_…sql` a `13_…sql` contêm os dados.
  - Correm por ordem, depois do schema.
  - Cada ficheiro tem menos de 200 KB, para o SQL Editor os aceitar.
  - Podem ser corridos outra vez sem duplicar dados.
- `supabase/verify.sql` compara o Supabase com o `app.db` e dá OK por tabela. Compara:
  - o número de registos
  - a soma dos ids
  - o total de caracteres do texto
- `tool/export_sqlite_to_supabase.py` gera o seed a partir do `app.db`.
- Os dados já foram carregados no Supabase pelo dono: 1091 hinos, 4592 estrofes, 41 litanias, 46 salmos e 27 invocações.
- A chave publicável só lê. Criar tabelas e inserir dados faz-se no SQL Editor ou com o conector Supabase.

## Partitura e áudio dos hinos

- A tabela `tb_hymns_number` tem três colunas para ficheiros, tanto no Supabase como no `app.db`:
  - `file_music_xml`: a partitura em MusicXML
  - `file_mdi`: o MIDI
  - `flie_mp3`: o MP3. O nome tem o erro "flie" porque é o que está no Supabase. A app aceita também `file_mp3`.
  - `file_music_image`: a imagem da partitura, usada só quando não há MusicXML.
- Cada coluna pode ter um URL completo ou um caminho `bucket/pasta/ficheiro` no Storage público do Supabase.
- A tabela `tb_hymns_number_sheet_music` (só no Supabase) guarda **outras versões da partitura** de um hino, com as mesmas colunas de ficheiros, ligadas por `hymns_number_id` e ordenadas por `order` e depois `id`.
  - A versão 1 é a de `tb_hymns_number`; as seguintes vêm desta tabela. Versões vazias ou repetidas ficam de fora (`HymnMediaService.findAllFor`).
  - Com mais de uma versão, o separador Partitura mostra em cima a secção "N versões da partitura", com pílulas "Versão 1", "Versão 2"… (`AppFilterChip`). Escolher outra carrega essa versão.
  - Se a tabela falhar, fica só a versão principal.
- O leitor do hino tem dois separadores, **Letra** e **Partitura** (`ReaderTabs`). A partitura só carrega quando o separador é aberto.
- Enquanto o texto carrega, a Letra e os leitores de litanias, salmos e invocações mostram o `ReaderTextSkeleton`: estrofes em cinzento e um bloco de refrão rosa suave, com brilho. Os esqueletos partilham `SkeletonShimmer` e `SkeletonBone`, de `lib/ui/core/widgets/skeleton.dart`, e as cores `AppColors.skeleton` e `AppColors.skeletonShine`.
- **Nunca uses um círculo de carregamento** (`CircularProgressIndicator`) para conteúdo: cada ecrã tem um esqueleto com a forma do que vai aparecer.
  - O cartão aleatório usa o `RandomCardSkeleton`.
  - As contagens do Início mostram um bloco no lugar do número.
  - "Continuar a ler" e as listas usam o `ListSkeleton`. É o padrão do `SectionFutureBuilder`.
  - Os hinos usam o `HymnGroupsSkeleton` e o `HymnGridSkeleton`.
  - A Letra e os outros leitores usam o `ReaderTextSkeleton`.
  - A Partitura usa o `HymnScoreSkeleton`.

  Só a pequena etiqueta da Partitura tem um círculo, ao lado do texto do passo.
- O separador Partitura (`hymn_score_view.dart`) faz isto:
  0. Enquanto carrega, mostra um esqueleto bem visível (`hymn_score_skeleton.dart`): pautas e leitor em cinzento, com um brilho animado e uma etiqueta do passo em curso. O esqueleto fica por cima da WebView até a página avisar pelo canal `AppReady` que a pauta, a imagem ou a capa já estão à vista. Se o aviso não chegar, sai ao fim de 25 s.
  1. Verifica se há internet. Se não houver, mostra "Sem internet" e o botão "Tentar de novo".
  2. Vai **sempre** buscar os ficheiros ao Supabase pelo id do hino, mesmo com `DATA_SOURCE=sqlite`. A linha local só serve de reserva se o Supabase falhar. Por isso a app tem de correr com `--dart-define-from-file=.env`; sem isso mostra "Supabase não configurado".
  3. Mostra a partitura com o aspeto de um leitor de música:
     - **Em cima**, a partitura, por esta ordem: o MusicXML desenhado com o OpenSheetMusicDisplay; se não houver MusicXML, a imagem (`file_music_image`); se não houver nenhum dos dois, uma capa rosa suave com o número do hino.
     - **Em baixo**, um leitor fixo, com a capa pequena, o título, fontes à escolha (Melodia MIDI, Gravação MP3 e a própria Partitura tocada a piano, com o cursor a seguir as notas; a **Melodia MIDI vem seleccionada primeiro** quando existe, por pedido do dono), a barra de progresso, recuar e avançar 10 s, e play.
- A página está em `hymn_score_html.dart` e corre numa WebView (`webview_flutter`). As bibliotecas vêm de CDN: o OpenSheetMusicDisplay, o Tone.js com o html-midi-player e as amostras de piano Salamander.
- Só toca um áudio de cada vez.

## Ícone e splash

- O ícone da app é gerado a partir de `assets/ic_launcher-playstore.png`, com as fontes em `assets/icon/` e a configuração em `flutter_launcher_icons.yaml`.
  - No Android há ícone adaptativo com fundo coral `#FC6665` e um ícone monocromático.
  - No iOS há todos os tamanhos, sem transparência.
- A splash nativa (`flutter_native_splash.yaml`) tem fundo branco e o escudo **sem** a pomba. O mesmo vale para o Android 12+.
- A splash animada está em `lib/ui/splash/animated_splash_screen.dart` (rota inicial `/splash`):
  - A pomba do logo, separada em corpo e duas asas (`assets/img/splash/`), entra a voar, bate as asas, plana e pousa no lugar certo do escudo.
  - A seguir aparece "Hinário IECA" a rosa e a app abre.
  - Com "remover animações" activo, a animação é saltada.
- **Não atrases o primeiro quadro** (nada de `FlutterNativeSplash.preserve`, `deferFirstFrame` nem `await` pesado antes do `runApp`): a Play Console conta isso como arranque a frio lento, sobretudo em aparelhos fracos (Cortex-A7, Mali T820). A splash desenha logo o fundo branco e o escudo aparece num fade curto quando as imagens estão prontas. O `flutter_native_splash` fica em `dev_dependencies`, só para gerar o splash nativo.
- Com `DATA_SOURCE=sqlite`, o Supabase inicia depois do primeiro quadro (`AppSupabase.init()`); quem o usa espera por `AppSupabase.ready`.
- O `app.db` só é lido e copiado quando muda a versão da app (`content_db_build`); nos outros arranques abre-se o ficheiro já copiado.

## Ponta a ponta (Android 15+)

- O `MainActivity` é um `FlutterFragmentActivity` e chama `enableEdgeToEdge()`. As barras do sistema são transparentes (`AppTheme.systemBars`).
- Cada ecrã trata os recuos: `AppBar` e `NavigationBar` já o fazem; listas sem barra em baixo levam `SafeArea(top: false)` ou somam `MediaQuery.viewPaddingOf(context).bottom`.

## Código

- Remove o código que não é usado. Não deixes viewmodels vazios nem widgets antigos.
- O `analysis_options.yaml` tem regras mais exigentes do que o `flutter_lints`: tipos estritos, aspas simples, `const`, futures sem `await` e ordem dos imports. Não as desligues para calar um aviso; corrige o código.
- Um future que não precisa de ser esperado leva `unawaited(...)`.
- Nos repositórios, usa `Result.guard(...)` em vez de `try/catch` à mão, porque regista o erro e a stack trace. Não engulas erros em silêncio: um `catch` leva um tipo (`on Exception`, `on DatabaseException`) e um `debugPrint`.
- Formata com `dart format -l 120`.
- Mantém a organização por feature: `lib/feature/<conteúdo>/{data,ui}`, com ficheiros barrel `_import.dart`.
- Antes de entregar, corre os comandos abaixo. Em Dezembro de 2026 estavam limpos: o analyze sem problemas e os 117 testes a passar.

  ```bash
  flutter analyze
  ```

  ```bash
  flutter test
  ```

- O Flutter local está em `/Users/sedrac/Tools/flutter/bin/flutter`.
- No simulador iOS, usa `flutter run` para testar. Uma build debug lançada sozinha fica em branco.

## Git e segredos

- **Nunca faças commit do `.env`**, que tem a URL e a chave do Supabase. Já está no `.gitignore`. Usa o `.env.example` como modelo.
- Commit e push só quando o dono pedir. Normalmente é ele quem faz o push.

## Reportes de erro

- O botão "Reportar erro" do leitor (`ReportErrorSheet`) envia o reporte para `tb_error_report` no Supabase, com o item (`ReportTarget`: tipo, id, título e língua), as opções marcadas, o texto de "Outro" e a versão da app. O SQL está em `supabase/error_reports.sql`.
- Não há contas: cada telemóvel tem um UUID aleatório em `tb_user_pref` (`report_device_id`).
- RLS: a app só insere. As respostas lêem-se pela função `my_error_reports(device_id)` e marcam-se como lidas com `mark_error_reports_read`.
- O painel do hinário web (`/admin/reclamacoes`) responde com mensagens predefinidas ou texto livre e muda o estado (Novo, Em análise, Resolvido, Sem alteração).
- Na app, as respostas aparecem em "Os meus reportes" (menu lateral e link no painel de reporte). Com respostas por ler, o botão do menu tem um ponto rosa.
- `ErrorReportService` (`lib/feature/report/`) faz o envio e a leitura; precisa de `--dart-define-from-file=.env`.
