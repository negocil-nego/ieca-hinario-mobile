# Deploy com Codemagic

O `codemagic.yaml` na raiz do projeto tem dois workflows:

| Branch             | Workflow    | Resultado                                         |
|--------------------|-------------|---------------------------------------------------|
| `deploy/playstore` | `playstore` | `.aab` assinado e enviado para o Google Play (faixa `internal`) |
| `deploy/appstore`  | `appstore`  | `.ipa` assinado e enviado para o TestFlight       |

Para publicar: `git push origin main:deploy/playstore` (ou `deploy/appstore`).

O número de build é automático (o último na loja + 1). O nome da versão (ex.: `1.0.1`) continua a vir do `version:` do `pubspec.yaml`: suba-o à mão quando quiser uma versão nova.

## 1. Ligar o repositório

1. Em codemagic.io, **Add application** e escolha o repositório Git.
2. Tipo de projeto: **Flutter App**, e escolha a configuração por **codemagic.yaml**.
3. Faça commit e push do `codemagic.yaml` (o Codemagic lê-o da branch que vai construir).

## 2. Segredos (Team settings ou App settings > Environment variables)

Crie os grupos com estes nomes exatos. Marque cada variável como **Secure**.

**Grupo `app_env`** (substitui o `.env`, que não vai para o git):
- `DATA_SOURCE` = `sqlite` ou `supabase`
- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

**Grupo `google_play`:**
- `GCLOUD_SERVICE_ACCOUNT_CREDENTIALS` = o conteúdo inteiro do ficheiro JSON da conta de serviço (passo 4).

## 3. Assinatura Android

1. **Team settings > Code signing identities > Android keystores > Add keystore**.
2. Envie `android/app/upload-keystore.jks` com a palavra-passe, o alias e a palavra-passe da chave (os mesmos do seu `android/key.properties`).
3. **Reference name:** `ieca_upload_keystore`.

O `build.gradle.kts` usa o `key.properties` quando existe (na sua máquina) e, no Codemagic, as variáveis `CM_KEYSTORE_*` que este passo cria.

## 4. Google Play

1. A app tem de existir no Play Console e o **primeiro `.aab` tem de ser enviado à mão** (a API do Google não cria apps).
2. Google Cloud Console: crie uma **conta de serviço**, gere uma chave **JSON** e ative a **Google Play Android Developer API**.
3. Play Console > **Utilizadores e permissões > Convidar utilizador**: use o email da conta de serviço e dê permissão para gerir lançamentos da app.
4. Cole o JSON na variável do passo 2.

Enquanto a app nunca tiver sido publicada (ainda está em rascunho no Play), mude `submit_as_draft` para `true` no `codemagic.yaml`. Para outra faixa, mude `GOOGLE_PLAY_TRACK`.

## 5. App Store

1. Apple Developer: registe o Bundle ID **`com.negocil.iecahinario.mobile`** (é o que está no Xcode; é diferente do Android).
2. App Store Connect: crie a app com esse Bundle ID e copie o **Apple ID** (App Information). Ponha-o em `APP_STORE_APPLE_ID` no `codemagic.yaml`.
3. App Store Connect > **Users and Access > Integrations > App Store Connect API**: crie uma chave com acesso **App Manager** e descarregue o `.p8` (só dá uma vez). Anote o Issuer ID e o Key ID.
4. Codemagic > **Team settings > Team integrations > Developer Portal > Connect**: nome **`ieca_asc`**, Issuer ID, Key ID e o `.p8`.
5. **Team settings > Code signing identities > iOS certificates**: gere um certificado **Apple Distribution** pelo Codemagic. Depois em **iOS provisioning profiles > Fetch profiles**, traga (ou crie) um perfil **App Store** para o Bundle ID.

O `Info.plist` já declara `ITSAppUsesNonExemptEncryption = false` (a app só usa HTTPS), para o TestFlight não pedir a declaração de exportação em cada build.

Para enviar logo para revisão, mude `submit_to_app_store` para `true`.
