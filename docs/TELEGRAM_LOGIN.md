# Telegram login

Learners sign in with **"Log In With Telegram"**, Telegram's official, free
OpenID Connect login (https://core.telegram.org/bots/telegram-login). The PO
decided on 2026-12-17 that there is no SMS provider: Telegram confirms the
user and shares their verified phone number. Without an account only
3 topics and 3 tickets are open (`PRD.md` D-13, FR-OFF-2).

## 1. Flow

```mermaid
sequenceDiagram
  participant App
  participant API as PravaGO API
  participant TG as oauth.telegram.org / Telegram app
  App->>App: binding_verifier = 32 random bytes
  App->>API: POST /auth/telegram/start {binding_challenge = S256(binding_verifier)}
  API->>API: store state, PKCE code_verifier, nonce, binding_challenge (10 min)
  API-->>App: {state, authorization_url}
  App->>TG: open authorization_url (Custom Tabs)
  TG-->>App: redirect <applicationId>://telegram-login?code&state
  App->>API: POST /auth/telegram/complete {state, code, binding_verifier, device}
  API->>API: check binding, consume state (single use)
  API->>TG: POST /token (Basic client_id:client_secret, code_verifier)
  TG-->>API: id_token (RS256/ES256)
  API->>API: verify signature (JWKS), iss, aud, exp, nonce
  API-->>App: access + refresh tokens, phone
```

- The **client secret** and the **PKCE verifier** never leave the server.
- The **binding verifier** never leaves the app until `complete`. Another
  app that registers the same custom scheme and catches the redirect gets
  `code` and `state`, but cannot finish the login without it.
- Accounts are keyed by Telegram's stable `sub`. The phone number is stored
  only when Telegram marks it verified, and is refreshed on each login.
- Deleting an account needs a Telegram re-authentication of the same
  Telegram account, at most 10 minutes old (`POST /me/deletion/telegram`,
  then `POST /me/deletion`).

## 2. Providers (`TELEGRAM_LOGIN_PROVIDER`)

| Value | Where | Behaviour |
|---|---|---|
| `telegram` | staging, production | Real Telegram endpoints. Needs `TELEGRAM_CLIENT_ID`, `TELEGRAM_CLIENT_SECRET`, `TELEGRAM_REDIRECT_URI`. |
| `disabled` | default | Logins answer `503 telegram_unavailable`. |
| `fake` | dev, tests | No Telegram: the "authorization URL" is the app's redirect, and the dev server signs in one fixed development learner. **Production refuses it at start-up.** |

## 3. One-time setup by the PO (free)

1. In Telegram, open **@BotFather** and create a bot (for example
   `PravaGO`, username such as `PravaGOBot`). Give it the PravaGO logo, so
   users recognise the confirmation screen.
2. In the @BotFather mini app, select the bot → **Bot Settings → Login
   Widget**. Add these **Allowed URLs** (redirect URIs):
   - `uz.pravago.app://telegram-login` (production build)
   - `uz.pravago.app.staging://telegram-login` (staging build)
   - `uz.pravago.app.dev://telegram-login` (development build, optional)
3. @BotFather shows the **Client ID** and **Client Secret**.
   - The Client ID is not secret: it can be shared with the developer.
   - The **Client Secret must not be sent in chat** or committed. Put it
     only in the server's secret manager (or GitHub Environment secrets for
     the staging deploy) as `TELEGRAM_CLIENT_SECRET`.
4. Leave the signing algorithm at the default **RS256** (Login Widget →
   Advanced). EdDSA/ES256K cannot carry the phone number.

## 4. Local development

`backend/.env`: `TELEGRAM_LOGIN_PROVIDER=fake` (default in dev settings).
The dev build opens no browser: the server answers with the redirect, and
the app signs in as the development learner (`+998 90 000 00 01`). To try
the real bot locally, set `TELEGRAM_LOGIN_PROVIDER=telegram` and the three
`TELEGRAM_*` values in the git-ignored `.env`.

To test on a phone against a PC on the same Wi-Fi: run the dev server with
`runserver 0.0.0.0:8000` (LAN IP in `DJANGO_ALLOWED_HOSTS`), then run the
**Mobile** workflow manually (Actions → Mobile → Run workflow) on the branch
with `api_base_url = http://<PC-LAN-IP>:8000/api/v1/`. Only that dev APK
gets the URL and plain-HTTP access to that one host.

Test APKs are signed with a shared debug keystore from the repository secret
`ANDROID_DEBUG_KEYSTORE_B64` (standard debug alias/password, test builds
only), so a new APK updates the installed one (`adb install -r`) instead of
failing with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`. The keystore was created on
the PO's PC and never committed. Without the secret each CI run uses a new
throw-away key and the old app must be uninstalled first (its data is lost).

## 5. Limits and known gaps

- Custom-scheme redirects are used now. Android App Links
  (`https://app<id>-login.tg.dev/tglogin`, verified by the app's signing
  certificate) can replace them once the release keystore exists; the
  binding verifier already covers the interception risk.
- A real-device login with the real bot has not been run yet: it needs the
  bot from §3 and a server reachable from the phone (staging).
- If the user declines to share the phone number, the account still works;
  the Profil screen shows "Telegram hisobi" instead of the number.
