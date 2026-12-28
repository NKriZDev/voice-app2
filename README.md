<div align="center">

![Green Chat — A place for your conversations.](docs/banner.svg)

**A Persian, right-to-left chat and voice prototype for desktop and Android.**

[![Desktop](https://img.shields.io/badge/Desktop-Electron-34d399?style=flat-square)](#windows-download)
[![Android](https://img.shields.io/badge/Android-Flutter-38bdf8?style=flat-square)](#android-client)
[![Stack](https://img.shields.io/badge/Voice-Mediasoup-94a3b8?style=flat-square)](#how-it-fits-together)
[![Release](https://img.shields.io/github/v/release/NKriZDev/voice-app2?label=download&color=10b981&style=flat-square)](https://github.com/NKriZDev/voice-app2/releases/latest)

[**Download for Windows**](https://github.com/NKriZDev/voice-app2/releases/latest) · [Screenshots](#screenshots) · [Desktop setup](#desktop-development) · [Backend setup](#backend-setup) · [Android](#android-client)

</div>

---

## Conversations, with an emerald accent

Green Chat brings an email-code sign-in flow, a channel sidebar, message bubbles, and a floating voice panel into a dark/light interface. This repository preserves the **React + Electron desktop app**, its **Node backend**, and a **Flutter Android client**.

| | Inside the app |
| :---: | --- |
| ✉ | **Email-code sign-in** — request and verify a six-digit code through the configured backend. The current login flow accepts Gmail addresses. |
| # | **Text-channel interface** — choose a channel, compose messages, and receive live Socket.IO events. |
| ◉ | **Voice lobby** — Mediasoup send/receive transports, microphone capture, and remote audio playback. |
| ≋ | **Voice controls** — mute, deafen, input-device selection, and a local level visualizer. |
| ◐ | **Dark and light themes** — emerald accents, rounded panels, and Persian RTL layouts. |
| ↔ | **Two clients** — a Windows desktop build and a separate Flutter Android implementation. |

## Screenshots

Captured from the actual desktop renderer. The chat previews use sample accounts and messages supplied by a local demo backend, with system-font fallbacks. They do not show live conversations or an active voice call.

| Sign-in · dark | Sign-in · light |
| :---: | :---: |
| ![Dark sign-in screen](docs/desktop-login.png) | ![Light sign-in screen](docs/desktop-login-light.png) |
| **Chat and channels · dark** | **Chat and channels · light** |
| ![Dark chat dashboard with sample messages](docs/desktop-dashboard-dark.png) | ![Light chat dashboard with sample messages](docs/desktop-dashboard-light.png) |

## Windows download

Download **Green-Chat-1.0.0-Windows.exe** from [Releases](https://github.com/NKriZDev/voice-app2/releases/latest). It is a **portable Windows x64 desktop client**: run the EXE without a separate Node.js installation.

**The EXE contains the client.** Email delivery, sign-in verification, messages, and voice connectivity require the backend described below. The published client defaults to **http://127.0.0.1:8080**. To use a remote backend, set `VITE_SERVER_URL` and rebuild the client.

The login interface and its styling are bundled. Optional web fonts still load from external font services; the app falls back to system fonts if those are unavailable.

## How it fits together

```mermaid
flowchart LR
    Desktop["Windows / React + Electron"] -->|"HTTP + Socket.IO"| Backend["Node backend"]
    Android["Android / Flutter"] -->|"HTTP + Socket.IO"| Backend
    Backend --> PostgreSQL[("PostgreSQL")]
    Backend --> SMTP["SMTP mail delivery"]
    Desktop <-->|"WebRTC audio"| Media["Mediasoup worker"]
    Android <-->|"WebRTC audio"| Media
    Backend --- Media
```

The server stores email/OTP records in PostgreSQL, sends login codes over SMTP, and coordinates Mediasoup transports. Its media codec is **Opus**, with a configured worker port range of **2000–2100**.

## Desktop development

Use Node.js and npm; the build was prepared with **Node.js 24**.

```powershell
git clone https://github.com/NKriZDev/voice-app2.git
cd voice-app2\voice-app
npm ci
Copy-Item .env.example .env
```

Edit `.env` to select the backend:

```dotenv
VITE_SERVER_URL=http://127.0.0.1:8080
```

Run the browser client:

```powershell
npm run dev
```

Or run it inside Electron:

```powershell
npm run electron:dev
```

### Build a portable Windows EXE

From `voice-app/`, on Windows:

```powershell
npm run electron:build
```

Vite builds the React renderer and local Tailwind CSS, then Electron Builder creates:

```text
dist-electron/Green-Chat-1.0.0-Windows.exe
```

`VITE_SERVER_URL` is a **build-time** setting. Changing a `.env` file beside an already-built EXE does not change that EXE's backend URL.

## Backend setup

Use a Node.js 24 environment supported by Mediasoup, PostgreSQL, and an SMTP account. The backend runs separately from the desktop EXE. A Linux host is the usual deployment target for the media service.

From `voice-app/server/`:

```sh
npm ci
cp .env.example .env
# Edit .env with your database, SMTP, and public media address settings.
npm start
```

On PowerShell, use `Copy-Item .env.example .env` instead of `cp` if preferred.

| Variables | Purpose |
| --- | --- |
| `PORT` | HTTP and Socket.IO listener; defaults to `8080`. |
| `PUBLIC_IP` | Address advertised to WebRTC clients; defaults to loopback for local setup. Set it to the server's reachable address for remote clients. |
| `PGHOST`, `PGPORT`, `PGUSER`, `PGDATABASE`, `PGPASSWORD` | PostgreSQL connection settings. |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_SECURE` | SMTP connection settings. |
| `SMTP_USER`, `SMTP_PASSWORD`, `SMTP_FROM` | Mail authentication and sender. |
| `SMTP_REJECT_UNAUTHORIZED` | SMTP certificate validation; enabled by default. |

The startup code attempts to create the configured database and `users` table. Give the configured database role the required permissions, or provision the database beforehand. Login codes expire after **two minutes**.

For remote voice calls, configure the advertised media address and allow the server's media ports through its network/firewall configuration.

## Android client

The Flutter app lives in **gc/** and uses Riverpod, Flutter WebRTC, Socket.IO, and a vendored `mediasoup_client_flutter` dependency.

```sh
cd gc
flutter pub get
flutter run --dart-define=SERVER_URL=http://YOUR_SERVER:8080
```

For the Android emulator talking to a backend on your development PC, use **http://10.0.2.2:8080**. On a physical phone, use an address reachable from the phone; `127.0.0.1` refers to the phone itself.

Other Flutter build options:

| Option | Effect |
| --- | --- |
| `ENABLE_REALTIME=false` | Disable realtime connectivity. |
| `ENABLE_SPEAKERPHONE=false` | Disable the default speakerphone setting. |
| `VOICE_CHANNEL=Lobby` | Set the default voice channel name. |

The Android project currently specifies NDK **29.0.14206865** and Java **17** compatibility. Release signing still uses the project's debug signing configuration; configure your own signing before distributing an Android release. This GitHub release provides the Windows client only.

## Current behavior and scope

- The backend currently broadcasts text messages globally. The channel selector does not provide isolated server-side text rooms yet.
- Voice is coordinated through one shared producer/consumer collection on the server.
- The Windows release can display its login interface without a backend, but sign-in and calls need PostgreSQL, SMTP, and the media service.
- Live email delivery and multi-user calls require your own configured service and accounts.
- `APP.md` is a historical UI specification referencing an earlier React Native layout. The clients present here are Electron/React and Flutter.

## Repository map

```text
voice-app2/
├── voice-app/
│   ├── src/                React login, channels, chat, and voice UI
│   ├── main.js             Electron main process
│   ├── server/             Node authentication, database, SMTP, signaling
│   └── package.json        Vite and portable Windows packaging
├── gc/
│   ├── lib/                Flutter application
│   ├── android/            Android host project
│   └── third_party/        Vendored Mediasoup Flutter client + license
├── docs/                   README artwork
└── APP.md                  Historical UI specification
```

Credentials, development logs, local SDK paths, dependencies, and build outputs are excluded from Git. Example environment files contain placeholders. The vendored Flutter dependency retains its upstream license.

---

<div align="center">
<sub>Green Chat · React + Electron · Flutter · Socket.IO + Mediasoup</sub>
</div>
