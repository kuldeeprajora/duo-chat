# UsTalks — private 2-person real-time chat

(Formerly “Duo Chat”. Same rooms, same links, same app — only the name and look changed.)

Static web app for GitHub Pages. Messages go through **Supabase Realtime Broadcast** (no database, nothing stored), chat history lives only in the browser (tab-only by default, or saved on each device if the admin turns it on), phone alerts via **ntfy.sh** (generic text only, never your message).

## Files (upload all of them to the repo root)

| File | Purpose |
|---|---|
| `index.html` | The whole app (HTML + CSS + JS) |
| `manifest.json` | Makes it installable (PWA) |
| `sw.js` | Service worker: offline shell, Android notifications |
| `icon.svg`, `icon-192.png`, `icon-512.png` | App icons |

The app works with `index.html` alone. The other files add install + Android notification support.

---

## 1. Supabase (free, ~3 minutes, no SQL)

1. Go to <https://supabase.com> → **Start your project** → sign in with GitHub.
2. **New project** → any name, set a database password (you won't need it), pick the region nearest to you → **Create**. Wait ~1 minute.
3. Open **Project Settings → API** (or the **Connect** button at the top).
   - Copy the **Project URL** → `https://xxxx.supabase.co`
   - Copy the **anon public** key (or the newer **publishable** key `sb_publishable_…`).
4. Check **Realtime → Settings**: **"Allow public access"** must be **ON** (it is by default). If it's off, the app shows "Can't connect".

You don't need tables, SQL or RLS. The app uses only Broadcast + Presence.

> Note: free Supabase projects pause after about 7 days with no activity. If the chat stops connecting, open the Supabase dashboard and click **Restore project**.

## 2. Phone alerts when the app/site is closed (ntfy, free)

Supabase only delivers messages while the page is open. To get alerts when the app is closed, the app sends a push to **ntfy**. The push says only "New message arrived" and links to the chat. It never contains your message text.

1. Install **ntfy** from the Play Store / F-Droid / App Store.
2. In the chat setup screen, **My ntfy topic** is generated for you if you leave it empty. Under the field there are two links:
   - **Open in ntfy app (Android)** subscribes in one tap.
   - **ntfy web**: open it on desktop/iPhone and tap *Subscribe*. On desktop, allow notifications and turn on background notifications in ntfy web, so alerts arrive even when the chat tab is closed (the browser must be running).
3. You **don't** need to exchange topics by hand. The first time both of you are online, the app swaps topics automatically.
4. Tap 🔔 **Test notification** in the chat header. Your phone should get "ntfy is working ✅".

Android tip: in the ntfy app, turn on **Settings → "Instant delivery"** and let it ignore battery optimisation, so alerts show up right away.

Keep topic names long and random: anyone who knows a topic name can subscribe to it.

## 3. Put it on GitHub Pages

1. <https://github.com/new> → repo name e.g. `duo-chat` → **Public** (free Pages needs public for free accounts) → **Create**.
2. **Add file → Upload files** → drag in all 6 files → **Commit changes**.
3. **Settings → Pages** → *Source*: **Deploy from a branch** → Branch **main** / **(root)** → **Save**.
4. After about 1 minute your app is live at `https://<your-username>.github.io/duo-chat/`.

The repo has **no secrets**. URL, key, room and topics are typed into the app and saved only in your browser.

## 4. Pair with your partner (you = 👑 admin)

1. Open the site, fill in the setup screen (tap **Generate** for the Room ID), choose **Save chat history** ON or OFF, and tap **Save & Join**. The person who creates the room is the **admin**.
2. Tap the 👤+ **invite** icon. This copies a private link with URL + key + room + your ntfy topic + your admin public key, all in the `#` part, which is never sent to any server.
3. Send it **privately** to your partner. They open it, type a name, and tap **Save & Join**. They join as a **member**. That's it.

### Partner on a computer (no phone needed)
1. You tap 👤+ in the chat, type your partner's name, and the link is copied.
2. Send that one link. They **just click it** and land straight in the chat. No form, no setup.
3. Next time they simply open https://kuldeeprajora.github.io/duo-chat/ (bookmark it) and the chat opens directly.
4. Notifications are **admin-only**: the partner never sees alert prompts, never gets browser notifications, and is never pinged on ntfy. When the partner sends a message, **you** (admin) get the browser notification + ntfy push.

### Only one link? No problem: rejoin by Room ID
Choose a **Room ID your partner can remember** (a secret phrase of 4+ words, e.g. `chai-at-marine-drive-2019`) and tell it to them once, together with the invite link.
If their app data is ever lost (new phone, reinstall, cleared browser), they **don't need a new link**:
open the website/app → **👤 Join my partner's room** → name + the same Room ID → **Save & Join**.
They automatically pick up your admin key and settings from the room.

The Supabase URL and publishable key are already built into `index.html` (`duochat-default-url` / `duochat-default-key` meta tags), so joining needs only a **name + Room ID**.

Other safety rules:
- The admin can't change the room/server while the partner is offline (they'd be cut off). The app warns and stops you.
- Your partner should save the invite link somewhere private (notes, saved messages) as a backup.

### Admin vs member
| | Admin (you) | Member (partner) |
|---|---|---|
| Send / receive messages | ✅ | ✅ |
| Change name, own ntfy topic, smart ping | ✅ | ✅ |
| Change Supabase URL / key / Room ID | ✅ (partner is moved automatically if online) | 🔒 locked |
| **Save chat history** ON/OFF (applies to both) | ✅ | 🔒 follows admin |
| 🗑️ Clear chat | clears **both** devices | clears only their own device |
| Invite link | ✅ | hidden |

Admin commands are **digitally signed** (ECDSA) with a key that exists only in the admin's browser. The partner's app ignores anything without a valid signature, so a partner can't fake admin commands. Note: this is a 2-person app with no server. A partner who is technically skilled can always do whatever they want *inside their own browser* (for example, take screenshots or keep copies). They just can't change anything on your side.

If you reset settings or change browser/phone, you get a new admin key. Then create the room again and send a fresh invite.

### Save chat history
- **OFF (default):** chat lives only in the open tab (`sessionStorage`). Close it and it's gone.
- **ON:** chat is kept on **each device in the browser** (`localStorage`), and survives closing the app. Still nothing is stored on any server.
- Turning it OFF deletes the saved copies on both devices. The current open chat stays until it's closed.

### Using it
- **Enter** sends, **Shift+Enter** adds a new line.
- Ticks: 🕓 sending → ✓ sent → ✓✓ delivered → blue ✓✓ seen.
- **Phone alerts (admin):** tap ⋮ at the top → **Phone alerts** and follow the 3 steps: install the free ntfy app, tap *Subscribe*, send a test. After that, every message from your partner pings your phone even when UsTalks is closed. Tapping the alert opens the app. The push only says “New message arrived”; message text never leaves the chat.
- **Reply:** swipe a message to the right (phone), or click ↩ next to it (computer). Your message shows the quoted one; tap the quote to jump to the original.
- **Partner offline?** Messages, photos and edits wait in an encrypted mailbox (only scrambled data, the key is your Room ID) and arrive the next time they open the app. Once delivered, they're deleted from the server. Ticks update to ✓✓ even if you're never online at the same time.
- **Rename your partner:** tap their name at the top. The nickname only shows on your device.
- **Correct times:** message times use the server clock, so a laptop whose clock is a few minutes off can't mix up the order.
- **Camera:** tap 📷 in the message box to take a photo right now (phone camera or laptop webcam). Check it, add a caption, and send — or tap *Retake*.
- **Message menu:** long-press a message (phone), or right-click / hover → ⋯ (computer): react with an emoji, reply, copy, edit, **delete for me**, or **delete for everyone** (your own messages only). A deleted message shows “🚫 This message was deleted” on both sides, even if the other person was offline at that moment.
- **Wallpaper:** ⋮ → **Chat wallpaper** → choose **Both of us** or **Just me**, pick a design or your own photo, and drag **Brightness** if it's too dark or too bright. Either of you can change it.
- **Thinking of you:** tap the ❤️ at the top. Your partner's screen shows a beating heart.
- **Screen effects:** send "i love you", "miss you" or a heart emoji and hearts float up on both screens (with a small vibration on a phone). "Happy birthday" or 🎉 → confetti.
- **Our space:** ⋮ → **Our space** (or tap the strip under the name): the day you got together, the next time you meet, and your song. The strip shows "N days together" and "N days to go".
- **Voice notes:** with the message box empty, tap 🎤, speak, then tap ➤ to send (🗑️ to discard). Up to 2 minutes.
- **Songs and videos:** send a YouTube, Spotify, SoundCloud, Apple Music, Instagram reel or Vimeo link. Tap it and it plays **inside UsTalks**. Tap ⤡ to shrink it into a small player and keep chatting while it plays; ✕ stops it. (Spotify plays a 30-second preview unless you're logged in to Spotify in that browser.)
- **Photos:** tap the 🖼️ button (or paste a screenshot into the message box), add an optional caption, and tap *Send photo*. The photo is compressed in the browser (about 100–330 KB) and sent straight to the other side in small pieces over Supabase Realtime. It is **never stored on any server**. With *Save chat history* ON, browser storage (~5 MB) holds only a limited number of photos; when it's full, the oldest photos are dropped from the saved copy, but their captions stay.
- **Edit:** long-press (or ⋯) your own message → **Edit**, change the text, and press Enter (Esc or ✕ cancels). The other side sees the new text marked *edited*. If they were offline, the edit reaches them when they come back.
- **Offline delivery:** if your partner is offline when you send, the message waits on your device and is delivered automatically the next time you're both online. Meanwhile they get the ntfy ping. This works as long as your copy still exists: keep the app open, or turn **Save chat history** ON.
- **iPhone:** browser notifications only work after **Share → Add to Home Screen** and opening the app from that icon. ntfy works regardless.

---

## 5. Live links

- **Website:** https://kuldeeprajora.github.io/duo-chat/
- **Android APK:** https://github.com/kuldeeprajora/duo-chat/releases/tag/latest-apk → download `UsTalks.apk` on the phone → open it → allow *Install unknown apps*.
  A new APK is built automatically (GitHub Actions) every time you push to `main`.

### Cross-platform: website ⇄ app
The website and the APK use the **same Supabase room**, so a message sent from the website shows up in the app and vice versa (PC browser, Android app, iPhone browser: any mix).

- **Partner on the app:** inside the APK, tapping a link opens the browser instead of the app. So copy the invite link, and in the app paste it into **“Got an invite link? Paste it here” → Use**.
- **You (admin) on both PC and phone:** in ⚙️ settings tap **📱 Use admin on my other device**. This copies a private link; paste it in the app on your phone (or open it in another browser). Both of your devices become admin, share your ntfy topic, and stay in sync. Never share this link: it gives full admin control.
- Each device keeps its own copy of the chat (nothing is on a server). With **Save chat history** ON, messages you missed on one device are delivered when you're both online. Messages sent from your *other* device appear on this device as coming from your name.
- Inside the APK, Android's in-app notifications don't work (WebView limitation). Use **ntfy** for phone alerts; it works whether the app is open or closed.

## 6. Other packaging options (optional)

Do this only once the web version works. Both options just wrap your GitHub Pages URL, so updating the site updates the apps.

### Android `.apk`: PWABuilder (easiest, no coding)
1. Open <https://www.pwabuilder.com>, paste `https://<you>.github.io/duo-chat/`, and click **Start**.
2. **Package for stores → Android → Generate package**. Download the zip. It contains a signed `.apk` (install it directly; allow "install unknown apps") and an `.aab` for the Play Store.
3. Keep the `signing.keystore` + passwords from the zip safe; you need them for updates.

Alternative: **Capacitor** (`npx cap add android`, then build in Android Studio). This gives more control but takes more setup.

### Windows `.exe`
- **Easiest:** open the site in **Edge or Chrome** → ⋯ menu → **Apps → Install this site as an app**. You get a Start-menu/taskbar app with its own window and notifications. No exe build needed.
- **PWABuilder → Windows** creates an MSIX installer (Store-ready, or sideload it).
- **Real `.exe`:** Pake (built on Tauri, about 5 MB):
  ```bash
  npm i -g pake-cli
  pake https://<you>.github.io/duo-chat/ --name DuoChat
  ```
  Or with Electron, use `npx electron-forge init duo-chat` and point `mainWindow.loadURL()` at your Pages URL, then run `npm run make`. (Nativefier is discontinued; use Pake instead.)
