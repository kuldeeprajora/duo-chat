# UsTalks (formerly Duo Chat): full context for the next agent

Read this file before you change anything. It covers what the owner wants, how the app is built and why, how it is deployed, what has been tested, and the traps already found. `README.md` is the user-facing guide. This file is for whoever maintains the app.

---

## 1. The owner and how to work with them

- The owner speaks **Hindi/Hinglish** and wants replies in simple Hinglish. They are not a developer: they want a working tool, not choices. Decide technical details yourself, then explain the result plainly.
- They are the **admin**. Their partner is the only other user.
- **Hard constraint:** the owner could send the partner a link **only once**. After that, the chat itself is their only channel. So never break the live URL, the room, or the rejoin path. A change that forces a new link, a new room, or a reinstall for the partner is not acceptable.
- The partner has **no phone**. They use the **website on a computer** only. For them it must be "as easy as WhatsApp": click the link, chat. No setup.
- The owner uses the **Android APK** and/or the website.

## 2. Requirements, in the order they were asked

1. A private real-time chat for 2 people, as one `index.html` hosted on GitHub Pages. Supabase Realtime **Broadcast + Presence** only, with **no database tables**. Nothing is stored on a server.
2. Dark, WhatsApp-like UI. Typing indicator, online/last-seen, ticks (🕓 → ✓ → ✓✓ → blue ✓✓ seen), Clear chat, Test notification, invite link, PWA.
3. **Admin-only settings.** A "Save chat history" toggle that only the admin can change; it applies to both devices.
4. Notifications even when the app or tab is not active. This uses ntfy.sh phone push plus browser notifications.
5. Hosted on GitHub, an **APK**, and cross-platform (website ⇄ phone).
6. **Rejoin without a new link.** The partner can come back by typing the same Room ID.
7. The Supabase URL and key are built in, so nobody has to set up Supabase.
8. **One-click invite.** The partner opens the link and lands straight in the chat.
9. **Notifications for the admin only.** The partner gets no alerts, sounds, prompts, test button, or ntfy settings. The partner's messages ping the admin's ntfy topic. The admin's messages never ping the partner.
10. **Edit sent messages** (✏️). The other side sees "edited". An edit made while the partner was offline reaches them when they return.
11. **Photo sharing.** Photos are compressed in the browser and sent in chunks over Realtime, never stored on a server. Captions, a preview, a full-size viewer, and paste-to-send all work.
12. **The message box must stay above the phone keyboard** (this was fixed for the APK).
13. The repo stays **public**. The owner chose this, because a private repo on a free plan turns off Pages, and the APK link would need a GitHub login.

14. **Swipe right on a message to reply** (WhatsApp-style quote). On a computer, a ↩ button appears on hover. Tapping the quote jumps to the original.
15. **Messages must reach an offline partner.** Before this, a message sent while the other person was offline was lost if the sender also went offline. Now an **encrypted mailbox** in Supabase holds it until the recipient opens the app (see §5).
16. **Rename the partner.** Tap the partner's name or avatar in the header. The nickname is local to that device.
17. **Message time must not depend on device clocks.** The partner's laptop clock can be minutes off. Times now come from the **server clock** (see §5).

18. **Rename the app to "UsTalks"** and refresh the UI (violet theme, new icon, composer pill, ⋮ menu). Internal names (`duochat.*` storage keys, channel `duochat:<room>`, mailbox salt, meta tag names, repo URL, APK `appId com.duochat.app`) were deliberately **kept**, so existing rooms, links and the installed APK keep working.
19. **Camera:** take a photo right now and send it (📷 in the composer). Works on the partner's laptop webcam too.
20. **Shared features go to both, admin-only stays admin-only.** Both: reply, edit own, **delete for me**, **delete for everyone (own messages only)**, emoji **reactions**, copy text, camera, gallery, rename partner, clear chat on own device. Admin only: chat wallpaper, phone alerts, invite link, save-chat toggle, clear chat for both, room changes.
21. **Chat wallpaper (admin):** presets or the admin's own photo. It shows on **both** screens (sent as a signed admin command). *Changed by 27.*

22. **Whole app in English.** The owner said Hinglish "looks cheap". Every visible string (menus, toasts, setup sheet, confirms, prompts) is English. Replies to the owner in chat stay Hinglish.
23. **Thinking of you:** a ❤️ in the header sends a heartbeat. The other screen shows a full-screen beating heart "<name> is thinking of you"; the chat gets a small centred card.
24. **Screen effects:** "i love you", "i too love you", "love you", "miss you", hearts and love emojis → floating hearts on both screens. "Happy birthday", 🎉, 🎂 → confetti. Plus a light vibration on the phone.
25. **Days together and countdown:** "Our space" (⋮ menu, or tap the strip under the header) holds *Together since*, *Next time we meet* and *Our song*. A thin strip under the header shows "N days together · N days to go · Our song". Shared, **either person can change it**.
26. **Voice notes:** when the message box is empty, the send button is a 🎤. Tap to record (max 2 min), then 🗑️ discard or ➤ send. Works on the partner's laptop mic too.
27. **Our song / song links:** a YouTube or Spotify link in a message shows a player card (tap to play inside the chat).
28. **Wallpaper from both sides** with a choice of **Both of us** or **Just me**, plus a **brightness slider** (this device only).
29. **Links play inside the app.** A song or video link must play right in UsTalks, without leaving the app or website.
30. **The admin reinstalled the APK** (the update didn't install) and rejoined with the same Room ID. That gives a new admin key and a new ntfy topic. The partner's app now **trusts the new admin key automatically** when it sees the admin in the room (old keys kept in `S.adminPubs`, max 3, still accepted). Same trust level as joining by Room ID. The partner's alert topic already switched automatically via presence. The admin must re-subscribe ntfy on the phone (⋮ → Phone alerts). Messages that were only on the uninstalled phone are gone.

> Vibration: Android APK (Haptics plugin) and Android Chrome. Laptops and iPhone Safari don't vibrate; that is a platform limit. The owner asked for vibration on *their* phone; the partner is on a laptop, so in practice only the owner feels it.

> Design change: the original spec said "no database tables". Requirement 15 can't be met without server storage, so one table was added. It holds only ciphertext, and each item is deleted once it's delivered.

## 3. Live resources

| What | Where |
|---|---|
| Repo (public) | https://github.com/kuldeeprajora/duo-chat, branch `main` |
| Website (GitHub Pages, legacy build from `main` root) | https://kuldeeprajora.github.io/duo-chat/ |
| APK (always the latest) | https://github.com/kuldeeprajora/duo-chat/releases/download/latest-apk/UsTalks.apk (the same file is also published as `DuoChat.apk`, so the old link keeps working) |
| Supabase project | `vppqikihovlznnktemcq` (Realtime on, public channel access on). Only the **publishable** key is used, and it sits in `index.html` meta tags. The secret key is never used. |
| Supabase DB objects | Created by `supabase-setup.sql` (run on 2026-12-21; safe to re-run): table `duochat_mailbox` (RLS on, no direct access for anon), RPCs `duochat_now`, `duochat_box_put`, `duochat_box_get`, `duochat_box_del`; plus extension `pg_net`, table `duochat_ping_log` and RPC `duochat_ping` (phone alerts, see §5). |
| ntfy | public https://ntfy.sh, no account. Topics are random `duochat-<hex>` names. |
| Repo secret | `ANDROID_DEBUG_KEYSTORE`: a base64 PKCS12 keystore (password `android`, alias `androiddebugkey`). It gives every APK the same signature, so new builds install as updates. **Do not regenerate it.** A different key forces an uninstall, and the app data (admin key, history) would be lost. |

## 4. Files

| File | Purpose |
|---|---|
| `index.html` | **The whole app**: HTML, CSS and JS (~1500 lines). It uses supabase-js@2 from the jsdelivr CDN. |
| `manifest.json`, `sw.js` | PWA. The service worker cache is `ustalks-v3`, network-first for its own files, and has a notificationclick handler. The SW is skipped inside the APK. |
| `icon.svg`, `icon-192.png`, `icon-512.png`, `assets/icon-only.png` | Icons. The 1024 px one is used by `@capacitor/assets` for the APK. |
| `.github/workflows/android-apk.yml` | Builds the APK on every push to `main` and replaces the `latest-apk` release. |
| `README.md` | User-facing setup and usage guide. |
| `supabase-setup.sql` | Creates the mailbox table and RPC functions. Run it in the Supabase SQL Editor for a new project. |
| `.claude/launch.json` | Local test server: `python3 -m http.server 8765 --bind 127.0.0.1`. |
| `UsTalks.apk`, `UsTalks.zip`, `screenshots/` | Local copies only (git-ignored). |

## 5. How `index.html` works

### Config via meta tags
- `duochat-public-url`: the public site URL. Used for invite and ntfy click links inside the APK, where `location` is not the site.
- `duochat-default-url` / `duochat-default-key`: the built-in Supabase URL and publishable key. When the defaults are in use, the server fields are hidden on the setup form.

### Identity and roles
- `myId` is random **per page load** and is the presence key.
- **Admin** = the creator of the room. On creation, an **ECDSA P-256** key pair is generated with WebCrypto and stored in `localStorage['duochat.adminkey.v1']`.
- The admin's public key `{x,y}` travels in the invite link (field `a`) and in presence meta (`apub`). A member who rejoins by typing the Room ID learns it TOFU from the admin's presence.
- **Admin commands are signed**: `t` = `config` | `clear` | `move` | `wall`, with `room` and an increasing `v`. They are replay-protected per type through `duochat.lastv.<room>.<type>`. The member rejects anything unsigned or forged. The admin's other devices verify with the admin's own key. A "📱 Use admin on my other device" link exists for that.

### localStorage / sessionStorage keys
- `duochat.settings.v1`: name, room, server, role, ntfy topics, smart-ping.
- `duochat.cfg.<room>`: `{saveChat, v}`, the room config set by the admin.
- `duochat.history.<room>`: messages. These go in **localStorage** when Save chat is ON, and in **sessionStorage** when it is OFF. `MAX_HISTORY` = 500.
- `duochat.wall.<room>`: `{v, id, img}` the **shared** wallpaper (`id` = preset key or `photo`; newest `v` wins).
- `duochat.wallme.<room>`: `{id, img}` this device's own wallpaper ("Just me"); overrides the shared one.
- `duochat.wallbright.<room>`: brightness 20–150 (%), this device only.
- `duochat.us.<room>`: `{v, since, meet, song}` Our space (dates `YYYY-MM-DD`; newest `v` wins).
- `duochat.adminkey.v1`, `duochat.lastv.*`, `duochat.admincmd.clear.*`, `duochat.admincmd.wall.*` (old, no longer written or re-sent), `duochat.peer.*` (last-seen), `duochat.dismiss.*` (helper bar).

### Realtime channel (one per room)
Broadcast uses `self:false, ack:true`. Events:

| event | payload / meaning |
|---|---|
| `msg` | `{id, from, name, text, ts, editedAt}`: a text message |
| `img` | a photo chunk: `{id, from, name, ts, text(caption), editedAt, n, i, d}`. Chunks are reassembled and then go through `onMessage` with `kind:'image', img:<dataURL>` |
| `ack` | `{ids, seen}`: delivered or seen |
| `typing` | `{name, typing}` |
| `edit` / `eack` | `{id, text, editedAt}` / ack of that edit |
| (msg/img fields) | optional `reply: {id, name, text≤150, img}`, the quoted message |
| `del` / `dack` | `{id}`: delete-for-everyone of the sender's own message / its ack |
| `react` | `{id, e, at}`: my reaction (one of `REACTS`, or `''` to remove) |
| `wall` | `{v, id, img}`: shared wallpaper, from either side (unsigned; re-sent on presence join; mailbox `w-latest`) |
| `us` | `{v, since, meet, song}`: Our space (re-sent on presence join; mailbox `u-latest`) |
| (msg) `kind:'nudge'` | a "thinking of you" (empty text) |
| (img) `kind:'audio', dur` | a voice note: same chunked path as photos, `img` = `data:audio/...;base64` (≤ 650k chars, checked by `AUD_RE`) |
| `admin` | a signed admin command |
| presence `sync` | meta `{name, visible, at, topic, role, apub}` |

- **Reliability:** messages stay `pending`/`sent` until acked, and are re-sent when the partner comes back online (`flushOutbox`). Duplicates are dropped by id but always re-acked. A late copy carrying a newer `editedAt` updates the text. Unacked edits are re-sent on presence join (`resendEdits`).
- **Reconnect:** a `connGen` generation counter, `removeAllChannels()` before re-creating, exponential retry, a 15 s watchdog, and a forced reconnect after more than 3 minutes hidden.
- **Room change guard:** the admin can't change room or server while the partner is offline without confirming. If the partner is online, a signed `move` is sent first.

### Server clock (message times)
- `syncClock()` calls RPC `duochat_now` (server ms) on every connect and every 10 min. `clockOffset` = server − local, stored in `duochat.clockoff`. `nowMs()` = `Date.now() + clockOffset`.
- Every new message `ts`, every `editedAt`, "last seen" and clear cut-offs use `nowMs()`. Ordering therefore follows real time, whatever the device clocks say. Admin command replay counters still use local `Date.now()`, to stay compatible with stored `lastv` values.

### Offline mailbox (Supabase table, ciphertext only)
- `boxInit()` derives the mailbox id = first 16 bytes (hex) of SHA-256(`'duochat-box|' + room`), and the AES-GCM-256 key = PBKDF2(room, salt `duochat-box-v1`, 150k iterations, SHA-256). The server never sees the room name or the key.
- **Sender:** after `deliver(m)`, `boxWatch(m)` stores a copy (`m-<id>`, to the partner's role) right away if the partner is offline, or after 6 s if no ack arrived. Unacked edits are stored the same way (`e-<id>`). When an ack arrives, the copy is deleted (`m.boxed` / `m.editBoxed` flags).
- **Receiver:** `boxFetch()` runs on connect, when the tab becomes visible, and every 45 s. It decrypts each item and feeds it to `onMessage` / `onEdit` / `onAck`, deletes the items, then stores a **receipt** (`a-<id>`, type `ack`) for the sender. The sender's ticks turn ✓✓ even if the two are never online at the same time.
- If the RPCs are missing (`boxOk=false`), the app silently falls back to Realtime-only behaviour.
- Mailbox items expire after 30 days (purged on each put).

### Message menu, delete, reactions (both roles)
- Long-press (touch, 480 ms), right-click, or the `⋯` hover button opens a bottom sheet (`#sheet`, built by `openSheet`): reaction row, Reply, Copy, Edit (own), Delete for me, Delete for everyone (own, not yet deleted). The ✏️ in the meta line was removed; Edit lives in this menu.
- **Delete for everyone:** `wipe(m)` turns the message into a tombstone (`deleted:true`, text/img/reply removed) on both sides ("🚫 This message was deleted"). Sent as `del`; retried on presence join until `dack`; stored in the mailbox as `d-<id>` if not acked in 6 s or partner offline. The receiver only wipes messages that are **not its own** (`!mine`), so nobody can delete the other person's message. `deadIds` covers a delete arriving before the message.
- **Delete for me:** removes the message locally only.
- **Reactions:** `m.rMe` / `m.rPeer` (+ `…At`). Sent as `react`; mailbox `r-<id>` if the partner is offline. Not retried otherwise.

### Wallpaper (both)
- ⋮ → Chat wallpaper: segmented **Both of us / Just me**, presets (`WALLS`) or "My photo" (≤ 60k chars data URL), and a **Brightness** slider.
- It is drawn on a separate `#wall` layer behind `#msgs` (so the brightness `filter` doesn't touch the messages).
- *Both:* `setWall(id,img,'both')` stores `duochat.wall.<room>` with `v = nowMs()`, clears the own override, broadcasts `wall`, and puts `w-latest` in the mailbox if the partner is offline. `onWall` accepts only a newer `v` and validates the id/photo.
- *Just me:* stored in `duochat.wallme.<room>`, never sent.
- Old admin-signed `wall` commands are still understood (`onAdmin` → `onWall`) so an older APK can still set it.

### Our space, Thinking of you, effects, voice, songs
- `openUs()` sheet, `renderUs()` strip `#us-strip` (refreshed every minute), `saveUs()` → `us` broadcast + `u-latest` mailbox. Day maths uses calendar days in local time from the server clock.
- `sendNudge()` → message `kind:'nudge'` (delivered and mailboxed like any message, 3 s cooldown). `celebrateIncoming()` → `showThinking()` full-screen heart + `buzz()`.
- `effectFor(text)` (`LOVE_RE`, `PARTY_RE`) → `playEffect('love'|'party')`, on send and on live receive (not for old/mailbox messages older than 10 min). `buzz()` uses Capacitor Haptics in the APK, else `navigator.vibrate`.
- Voice: `startRecording` / `stopRecording` / `finishRecording` with MediaRecorder (opus 24 kbps), `voicePlayer(m)` (one shared `Audio`). APK workflow adds RECORD_AUDIO, MODIFY_AUDIO_SETTINGS, VIBRATE and `@capacitor/haptics`.
- Media links: `parseMedia()` / `mediaFromUrl()` (= `parseSong`) recognise YouTube (watch, youtu.be, shorts, live, music.youtube, playlists, `t=` start time), Spotify (track/album/playlist/episode/show/artist), SoundCloud, Apple Music, Instagram reels/posts, Vimeo, and direct audio/video file links. `songCard()` in the bubble; tapping the card **or the link text** calls `openPlayer()` — an in-app overlay `#player` (iframe or `<audio>/<video>`). ⤡ shrinks it to a floating mini player (keeps playing while you chat), ⤢ enlarges, ✕ stops. Escape / Android Back shrinks it (a `history.pushState` entry). Other links still open outside.
- Spotify embeds play a 30-second **preview** unless the person is logged in to Spotify in that browser; inside the APK that means previews. YouTube plays in full.
- Emoji-only messages (1–3 emoji) are shown big (`isJumbo`).

### Camera
- `openCamera()` uses `getUserMedia` (rear camera on touch devices, webcam on computers) in the full-screen `#cam` overlay with shutter, flip (shown only if there are 2+ cameras) and close. The frame goes to the normal photo preview, whose Cancel becomes "↺ Retake". If `getUserMedia` is missing or fails (not a permission denial), it falls back to `<input capture="environment">`.
- APK: the workflow adds `android.permission.CAMERA`; Capacitor's WebChromeClient asks for it at runtime.

### Header
- Avatar, name/status, ❤️ (Thinking of you) and ⋮. The ⋮ sheet (`openMainMenu`): Our space, Chat wallpaper (both); Phone alerts, Copy invite link (admin); Rename partner, Settings, Clear chat (both; admin = for both).

### Phone alerts (admin)
- **App closed:** ntfy push. ⋮ → Phone alerts (and the helper bar until confirmed) opens the **setup sheet** `#nsetup`, with 3 steps: install the ntfy app (Play Store / App Store link) → `ntfy://ntfy.sh/<topic>` deep link to subscribe (with copy-topic fallback) → send a test → "Haan, aa gaya" sets `duochat.ntfyok=1`, which hides the prompt. "Nahi aaya" shows Android troubleshooting tips.
- **Inside the APK:** `notify()` uses `@capacitor/local-notifications` (asks permission on first chat open). Browser `Notification` doesn't exist in the Android WebView.
- **Tap a push → open the APK:** the build adds an intent-filter for scheme `duochat` to MainActivity. The admin's presence meta carries `app: true`. The member remembers it in `S.partnerApp` and sends ntfy `click: duochat://open`; otherwise the click goes to the website URL.
- The old `testNotifications()` still exists, but nothing calls it now.

### Reply and rename
- `startReply(id)` / `takeReply()`. Each `.row` holds a `.swipe-ico`, the bubble and a `.reply-btn`. Touch handlers on `#msgs` lock to horizontal movement after 8 px, and a swipe of 60 px or more triggers a reply. Rows have `touch-action: pan-y`.
- Partner nickname: `localStorage['duochat.alias.<room>']`. `peerLabel()` = nickname → the partner's presence name → "Partner". Used in the header, bubble names, quotes and notification titles.

### Photos
- `compressImage`: canvas → JPEG. Max side starts at 1280 and quality at 0.8, both shrinking until the result is ≤ `IMG_MAX` (450k chars of data URL, ~330 KB).
- Sent in chunks of `IMG_CHUNK` = 60k chars, 60 ms apart. The receiver checks `IMG_RE` (data:image base64 only) and allows at most 40 chunks. Partial transfers expire after 2 min.
- Storage: if localStorage is full, `saveHistory` drops the image data of the **oldest photos** from the saved copy and keeps captions. Such photos show "📷 Photo (not kept on this device)".

### Notifications (admin only)
- `notify()` (browser) and `chime()` return early for non-admins. `pingPartner()` returns early **for the admin**, so only the partner's app posts to ntfy, and only to the admin's topic.
- **ntfy.sh blocks browser publishes** (found 2026-12-21: any request with an `Origin` or `Sec-Fetch-*` header gets 403 `blocked`, origin `ntlb`; the same request from curl works). So `postNtfy()` calls the Supabase RPC `duochat_ping(topic,title,message,click)`, which posts to ntfy.sh from the database with `pg_net`. It only accepts `duochat-…` topics, throttles one ping per topic per 5 s (`duochat_ping_log`), and allows `click` only for `duochat://open` or https URLs (Postgres regex repetition max is 255). Custom/self-hosted ntfy URLs still use a direct browser `fetch`.
- ntfy payload: JSON to `https://ntfy.sh/`. Generic text only, `"New message arrived"`, **never the message text**. There is a 15 s throttle, and "smart ping" skips the ping when the admin is visibly online.
- Topics are exchanged automatically through presence. The partner's ntfy UI, test button and helper bar are hidden.

### Mobile keyboard
- `#app` is `position:fixed` with `height: var(--app-h)` and `top: var(--app-top)`, which `fitViewport()` sets from `visualViewport` (browsers). The viewport meta includes `interactive-widget=resizes-content`.
- **APK:** edge-to-edge Android does not shrink the WebView for the keyboard. `@capacitor/keyboard` events give the keyboard height. `kbExtra` = the height minus whatever the WebView already shrank, and it is subtracted from `--app-h`.

### One-click invite
- The link is `#invite=<base64url JSON>` with `u` (URL), `k` (key), `r` (room), `t` (admin ntfy topic), `a` (admin pubkey) and `pn` (partner name).
- A fresh browser auto-joins as a member, straight into the chat. The link **never converts an existing admin browser**. Opening your own link is detected. A `hashchange` listener handles a link pasted into an already-open tab.

## 6. APK build (GitHub Actions)

`.github/workflows/android-apk.yml`, triggered by each push to `main` and by manual dispatch:
1. Node 22, Temurin Java 21, the runner's preinstalled Android SDK (accept licenses with `sdkmanager --licenses`). **Don't use `android-actions/setup-android`**: it failed because the old `tools` package is gone.
2. `gradle/actions/setup-gradle@v4` for caching, and `assembleDebug` retries once after 60 s. Maven Central sometimes returns 429.
3. Builds a Capacitor 7 project in `build/`: copies the web files to `www`, installs `@capacitor/core|cli|android|keyboard@7`, writes `capacitor.config.json` (`adjustMarginsForEdgeToEdge: auto`, Keyboard `resize: native`, `resizeOnFullScreen: true`), `cap add android`, `capacitor-assets generate`, `cap sync`.
4. `versionCode` = run number, so each APK installs as an update. It is signed with the fixed keystore from the secret.
5. `gh release delete latest-apk` then `gh release create latest-apk DuoChat.apk UsTalks.apk` (same file twice). App name `UsTalks`, appId unchanged (`com.duochat.app`) so it installs over the old app. The manifest gets the `CAMERA` permission.

Inside the APK, `IN_APP = !!window.Capacitor`: no service worker, and links use `duochat-public-url`.

The website updates automatically through Pages about a minute after each push.

## 7. How to test (what was done each time)

- Serve locally with the `.claude/launch.json` config.
- Use **two origins**, `http://localhost:8765` (admin) and `http://127.0.0.1:8765` (member), so their localStorage stays separate. Both connect to the **real Supabase project**.
- Admin: fill name and room → Join → Invite button (stub `navigator.clipboard` and `prompt` to capture the link) → rewrite the link host to 127.0.0.1 → open it in the second tab.
- To test ntfy without sending anything, override `window.fetch` for URLs containing `ntfy` and record the bodies.
- To simulate offline, navigate the tab to `/manifest.json` and back.
- **Clean up afterwards:** Settings → Reset in both tabs, then `localStorage.clear()` and `sessionStorage.clear()`. Use throwaway room names such as `claude-test-…`.
- Syntax check: extract the inline `<script>` and run `node --check`.

## 8. Verified vs not verified

**Verified on real Supabase (2026-12-21):** swipe and ↩ reply with quote; partner rename; with the partner's clock set 2 minutes behind, the offset was detected (120 s) and message order stayed correct on both sides; partner sends text and a photo while the admin is offline, then goes offline, and the admin opens and receives both; the reverse direction; mailbox receipts turned the sender's ticks to Seen without overlap; mailbox empty afterwards; anon cannot read the table directly.

**Verified earlier:** messages both ways and ticks to Seen; typing; presence; signed config and clear; rejection of forged commands; room move; rejoin by Room ID with TOFU key; one-click invite; missed messages, edits and photos delivered after reconnect; admin-only notifications (partner → admin ntfy ping with generic text; admin → no ping); edit sync; photo send both ways (a 2400×1800 photo compressed to 195 KB in 5 chunks); keyboard fix with a mocked plugin in a phone-sized viewport.

**Verified 2026-12-21 (UsTalks update, real Supabase, two origins):** delete for everyone both live and with the partner offline (via mailbox `d-`); the partner's menu has no "Delete for everyone" on the admin's messages; reactions both ways; wallpaper preset and own-photo wallpaper reach the partner; header ⋮ menu differs for admin and member; camera flow (with a fake video stream): shutter → preview → Retake/Send → received; laptop view with hover ↩/⋯ buttons. Screenshots are in `screenshots/` (local, in the zip).

**Verified 2026-12-21 (alerts fix):** RPC `duochat_ping` → message appears on the ntfy topic (polled); the app's “Test alert bhejo” succeeds; a second ping within 5 s returns `throttled`; non-`duochat-` topics are refused; anon cannot read `duochat_ping_log`.

**Verified 2026-12-21 (fun update, real Supabase, two origins):** "i love you ❤️" plays hearts on both screens; ❤️ Thinking of you → full-screen heart on the other side + card in chat; partner sets Our space → strip shows on both ("1041 days together · 20 days to go · Our song"); partner sets a wallpaper for both → admin gets it; admin "Just me" wallpaper doesn't change the partner's; brightness slider; YouTube link → player card; voice note (fake mic stream) recorded, sent, received and played on the other side. Screenshots 9–12 in `screenshots/`.

**Verified 2026-12-21 (admin reinstall):** admin wiped and rejoined the same room as admin → partner moved the old key to `adminPubs`, trusted the new one, and obeyed "Clear chat for both"; partner's `partnerTopic` switched to the admin's new topic.

**Not verified:**
- Voice notes with a real microphone, and the microphone permission inside the APK. Safari/iPhone records `audio/mp4`; not tested.
- Vibration on a real phone.
- YouTube/Spotify players inside the APK WebView (fine in Chrome). If YouTube shows "Error 153" there, it's the WebView's referrer.
- The real camera on a phone or laptop (only a fake stream was used), and the camera permission inside the APK.
- Phone alert flow on a real phone: ntfy deep link subscribe, duochat:// opening the APK, native notifications in the APK.
- The APK on a real phone (install, keyboard fix, background behaviour).
- A real ntfy push arriving on the owner's phone.
- Real camera photos.
- The helper bar, because notification permission was denied in the test browser.

## 9. Ideas not built yet
Read receipts per photo, end-to-end encryption of payloads with a key derived from the Room ID (would also protect against anyone who learns the room name), and a desktop EXE (wrap the site with Tauri or Electron, or simply "Install app" from Chrome/Edge).

## 10. Rules to keep
- Never store plaintext in the mailbox. Always `seal()` first.
- Never put the Supabase **secret** key or any keystore or password in the repo. The publishable key is fine.
- Never send message text to ntfy.
- Keep it a single `index.html` with no build step for the website.
- Keep backward compatibility with existing rooms, invite links, saved settings and storage keys. The partner cannot get a new link.
- Bump the `sw.js` cache name if you change how cached files are served.
- Commit messages end with a `Co-Authored-By` line for the AI that wrote them.
