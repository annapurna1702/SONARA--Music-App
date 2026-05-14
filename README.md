# 🎵 Echo Music Player

A sleek, dark-themed Flutter music player for your downloaded music — with smooth animations, album art, and full playback controls.

---

## ✨ Features

| Feature | Description |
|---|---|
| 🎨 Gorgeous UI | Deep dark theme with dynamic color-shifting backgrounds per song |
| 🔀 Shuffle | Randomize your queue with one tap |
| 🔁 Repeat | Loop all, loop one, or no repeat |
| ⏮ ⏭ Skip | Jump to previous / next track |
| ⏪ ⏩ Seek ±10s | Jump backward or forward 10 seconds |
| ⏯ Play/Pause | Animated play/pause button |
| 🎚 Progress bar | Draggable seek bar with timestamps |
| 💿 Album art | Displays embedded album art with animated vinyl rotation |
| 🔍 Search | Filter songs by title, artist, or album |
| 📻 Mini player | Persistent mini-player on the song list screen |
| 🎞 Animated list | Wave bars for currently playing track |

---

## 🚀 Setup

### Prerequisites

- Flutter SDK `>=3.0.0`
- Android device/emulator (API 21+)
- Music files on device storage

### 1. Clone / Copy Project

```bash
cd music_player
flutter pub get
```

### 2. Run on Android

```bash
flutter run
```

### 3. Grant Permissions

On first launch, grant **storage/audio** permissions when prompted. This is required to read music from your device.

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── song.dart                # Song data model
├── providers/
│   └── music_provider.dart      # State management & audio playback
└── screens/
    ├── song_list_screen.dart    # Library / song list view
    └── player_screen.dart       # Full-screen player view
```

---

## 🎨 Design

The app uses a deep space aesthetic:
- **Background**: `#0A0A0F` — near-black base
- **Accent**: Purple `#9B5DE5` + Pink `#FF6B9D` gradient
- **Per-song color**: Dynamic background hue generated from song ID
- **Album art disc**: Rotates while playing, pulses gently
- **Transitions**: Smooth slide-up animation between list and player

---

## 🛠 Dependencies

| Package | Purpose |
|---|---|
| `just_audio` | Audio playback engine |
| `on_audio_query` | Query device music library |
| `permission_handler` | Request storage/audio permissions |
| `provider` | State management |
| `audio_session` | Audio focus & session handling |

---

## 📱 Android Permissions

The app requests:
- `READ_MEDIA_AUDIO` (Android 13+)
- `READ_EXTERNAL_STORAGE` (Android ≤12)
- `FOREGROUND_SERVICE` (background playback)

---

## 🐛 Troubleshooting

**No songs found?**
- Make sure you have `.mp3`, `.flac`, `.wav`, or `.aac` files in your Downloads or Music folder
- Grant storage permissions if denied
- Some devices require restarting the app after granting permissions

**App crashes on launch?**
```bash
flutter clean
flutter pub get
flutter run
```

**Playback stutters?**
- Try a physical device instead of emulator
- Emulators have limited audio support
