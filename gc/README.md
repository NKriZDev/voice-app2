# Green Chat (Flutter / Android)

Flutter rewrite of the **Green Chat** UI in `APP.md` (drawer + chat screen + voice overlay), with Mediasoup voice using the Socket.IO signaling in `voice-app/server/server.js`.

## Run
From `gc/`:
- `flutter pub get`
- `flutter run`

## Realtime (Socket.IO)
- Default server: `http://127.0.0.1:8080`
- Override server: `flutter run --dart-define=SERVER_URL=http://<ip>:8080`
- Disable realtime (UI-only): `flutter run --dart-define=ENABLE_REALTIME=false`

Voice uses Mediasoup (send/recv transports + produce/consume audio). Chat UI is still present but the current Node server code may not broadcast chat events.

Speakerphone is enabled by default. If the other person hears an echo (they hear themselves), turn it off or use headphones:
- `flutter run --dart-define=ENABLE_SPEAKERPHONE=false`

If it crashes with `android.permission.ACCESS_NETWORK_STATE`, add it to the app manifest (already included in this repo): `gc/android/app/src/main/AndroidManifest.xml`.

If you don't have platform folders yet:
- `flutter create . --platforms android`

## What’s Implemented
- Drawer (304px), channels, voice row + animated bars, footer user card actions (theme/mute/deafen)
- Chat screen (header, empty state, message bubbles, composer)
- Voice panel modal overlay (join/leave, remote audio consume, mute/deafen)
