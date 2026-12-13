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
  - Há um botão bem visível para o próximo item, por exemplo "Próximo: Hino 2".
- Litanias, salmos e invocações partilham um único ecrã genérico. Não voltes a criar ecrãs separados.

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
  - atalhos com as contagens (Hinos, Litanias, Salmos, Invocações)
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

## Ícone e splash

- O ícone da app é gerado a partir de `assets/ic_launcher-playstore.png`, com as fontes em `assets/icon/` e a configuração em `flutter_launcher_icons.yaml`.
  - No Android há ícone adaptativo com fundo coral `#FC6665` e um ícone monocromático.
  - No iOS há todos os tamanhos, sem transparência.
- A splash nativa (`flutter_native_splash.yaml`) tem fundo branco e o escudo **sem** a pomba. O mesmo vale para o Android 12+.
- A splash animada está em `lib/ui/splash/animated_splash_screen.dart` (rota inicial `/splash`):
  - A pomba do logo, separada em corpo e duas asas (`assets/img/splash/`), entra a voar, bate as asas, plana e pousa no lugar certo do escudo.
  - A seguir aparece "Hinário IECA" a rosa e a app abre.
  - Com "remover animações" activo, a animação é saltada.
- `FlutterNativeSplash.preserve` fica activo até as imagens da animação estarem carregadas. É por isso que `flutter_native_splash` está em `dependencies`.

## Código

- Remove o código que não é usado. Não deixes viewmodels vazios nem widgets antigos.
- Mantém a organização por feature: `lib/feature/<conteúdo>/{data,ui}`, com ficheiros barrel `_import.dart`.
- Antes de entregar, corre os comandos abaixo. Em Dezembro de 2026 estavam limpos: o analyze sem problemas e os 108 testes a passar.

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
