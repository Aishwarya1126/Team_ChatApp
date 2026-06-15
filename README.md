# TeamChat — Real-Time Team Chat Application

A production-quality Flutter chat app built for the **Real-Time Team Chat** assessment. Demonstrates **MVVM + Clean Architecture**, **Riverpod** state management, **WebSocket** real-time messaging, **REST API** history, dark mode, and local message caching.

---

## Screenshots

> Add screenshots to the `/screenshots` folder and reference them here.

| Login | Chat Rooms | Chat | Dark Mode |
|-------|-----------|------|-----------|
| ![Login](screenshots/login.png) | ![Rooms](screenshots/chat_rooms.png) | ![Chat](screenshots/chat.png) | ![Dark](screenshots/dark_mode.png) |

---

## Features

- **Dummy Authentication** — login with `alice`, `bob`, `carol`, `dave`, or `eve` (password: `password123`)
- **Chat Room List** — 6 pre-built channels with member count, online count, last message & unread badge
- **Real-Time Messaging** — WebSocket (`wss://echo.websocket.events`) with auto-reconnect
- **Message History** — fetched from REST API (JSONPlaceholder), falls back to local cache
- **Online/Offline Status** — per-room online user count in AppBar and room cards
- **Typing Indicator** — animated 3-dot indicator with 2s timeout
- **Message Delivery Status** — Sending → Sent ✓ → Delivered ✓✓ → Read ✓✓ (blue) → Failed
- **Dark Mode** — full dark theme with persistent preference via `SharedPreferences`
- **Local Message Caching** — last 100 messages per room stored with `SharedPreferences`

---

## Architecture

```
lib/
├── core/
│   ├── constants/        # AppConstants
│   ├── errors/           # Failures & Exceptions
│   ├── router/           # AppRouter (named routes)
│   └── theme/            # AppTheme (light/dark + ChatThemeExtension)
│
└── features/
    ├── auth/
    │   ├── domain/        # UserEntity, AuthRepository (abstract), UseCases
    │   ├── data/          # UserModel, AuthLocalDS, AuthRemoteDS, AuthRepositoryImpl
    │   └── presentation/  # AuthViewModel (StateNotifier), LoginPage
    │
    ├── chat_rooms/
    │   ├── domain/        # ChatRoomEntity, ChatRoomsRepository, GetChatRoomsUseCase
    │   ├── data/          # ChatRoomModel, ChatRoomsRemoteDS, ChatRoomsRepositoryImpl
    │   └── presentation/  # ChatRoomsViewModel, ChatRoomsPage
    │
    └── chat/
        ├── domain/        # MessageEntity (with status/type enums), ChatRepository, UseCases
        ├── data/          # MessageModel, ChatLocalDS, ChatRemoteDS, WebSocketService, ChatRepositoryImpl
        └── presentation/  # ChatViewModel, ChatPage, ThemeProvider
```

### Design Patterns
| Layer | Pattern |
|-------|---------|
| Presentation | **MVVM** — `StateNotifier` as ViewModel, `ConsumerWidget` as View |
| Domain | **Use Cases** — single-responsibility interactors |
| Data | **Repository Pattern** — abstractions in domain, implementations in data |
| DI | **Riverpod Providers** — `Provider`, `StateNotifierProvider`, `Provider.family` |

---

## Tech Stack

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management (MVVM ViewModels) |
| `dio` | REST API (message history) |
| `web_socket_channel` | Real-time WebSocket communication |
| `shared_preferences` | Dark mode preference + message cache |
| `equatable` | Value equality for entities/states |
| `uuid` | Unique message IDs |
| `intl` | Timestamp formatting |
| `timeago` | Human-readable relative times |
| `connectivity_plus` | Network connectivity detection |

---

## Getting Started

```bash
# Install dependencies
flutter pub get

# Run on device/emulator
flutter run

# Build APK
flutter build apk --release
```

### Demo Login Credentials
| Username | Password |
|----------|----------|
| alice | password123 |
| bob | password123 |
| carol | password123 |
| dave | password123 |
| eve | password123 |

---

## Evaluation Criteria Coverage

| Criterion | Implementation |
|-----------|----------------|
| Clean Architecture | 3-layer (domain/data/presentation) per feature |
| State Management | Riverpod `StateNotifier` ViewModels |
| Socket Handling | `WebSocketService` with auto-reconnect & event dispatch |
| Error Handling | `Failure`/`Exception` hierarchy, cache fallback, UI error banners |
| UI Responsiveness | `AnimatedContainer`, `ListView`, scroll-to-bottom, shimmer-free loading |
| Dark Mode ✨ | `ThemeExtension`, `ThemeModeNotifier`, persisted preference |
| Local Caching ✨ | `ChatLocalDataSource` — 100-message rolling cache per room |


For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
