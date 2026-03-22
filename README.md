# ⚽ Tactix — Professional Football Tactical Manager

A production-grade Flutter mobile application for managing football training sessions with real-time tactical boards, role-based access control, and Firebase backend.

---

## 📱 Screenshots Overview

```
Login → Role Dashboard → Session List → Tactical Board
         (Admin/Coach/Assistant)           (Drag & Drop)
```

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── constants/       # AppConstants (formations, positions, etc.)
│   └── theme/           # AppTheme (Material 3, dark mode)
├── data/
│   ├── models/          # UserModel, PlayerModel, TeamModel, SessionModel
│   └── services/        # AuthService, FirestoreService
└── presentation/
    ├── providers/        # Riverpod providers + GoRouter
    ├── screens/
    │   ├── auth/         # LoginScreen
    │   ├── admin/        # Dashboard, Players, Teams, CreateSession
    │   ├── coach/        # CoachDashboard
    │   ├── assistant/    # AssistantDashboard
    │   └── shared/       # SessionsList, SessionDetail (TacticalBoard)
    └── widgets/
        ├── common/       # AppButton, AppTextField, RoleBadge, etc.
        └── tactical_board/ # TacticalBoard, PitchPainter, PlayerToken
```

**Pattern**: MVVM with Riverpod  
**State**: flutter_riverpod + StreamProvider (real-time Firestore)  
**Navigation**: go_router with role-based redirect guards

---

## 🚀 Setup Instructions

### 1. Prerequisites

```bash
flutter --version   # ≥ 3.0.0
dart --version      # ≥ 3.0.0
```

### 2. Clone & Install

```bash
git clone <your-repo>
cd football_tactics_app
flutter pub get
```

### 3. Firebase Setup

#### a. Create Firebase Project
1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Create a new project (e.g. `tactix-football`)
3. Enable **Authentication → Email/Password**
4. Create **Firestore Database** (start in production mode)

#### b. Configure Flutter
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure (auto-generates firebase_options.dart)
flutterfire configure
```

#### c. Deploy Firestore Rules
```bash
# Install Firebase CLI
npm install -g firebase-tools
firebase login
firebase init firestore
firebase deploy --only firestore:rules
```

### 4. Create Initial Admin User

Since the app uses role-based auth, create the first admin via Firebase Console or a seed script:

```javascript
// Firebase Console → Firestore → users collection
// Document ID = Firebase Auth UID
{
  "name": "Admin User",
  "email": "admin@yourclub.com",
  "role": "admin"
}
```

Then create the Firebase Auth user with the same email via the Firebase Console → Authentication → Add User.

### 5. Run

```bash
flutter run
```

---

## 🔐 User Roles

| Feature | Admin | Coach | Assistant |
|---------|-------|-------|-----------|
| Create teams | ✅ | ❌ | ❌ |
| Create players | ✅ | ❌ | ❌ |
| Create sessions | ✅ | ❌ | ❌ |
| Assign coaches | ✅ | ❌ | ❌ |
| Add/remove session players | ✅ | ✅ | ❌ |
| Change formation | ✅ | ✅ | ❌ |
| Move players on board | ✅ | ✅ | ✅ |
| View sessions | ✅ | ✅ (own) | ✅ (all) |

---

## ⚽ Formations Supported

- 4-3-3
- 4-4-2
- 4-2-3-1
- 3-5-2
- 5-3-2
- 4-1-4-1
- 3-4-3
- 4-3-2-1

---

## 🗄️ Firestore Collections

### `users`
```json
{
  "name": "John Smith",
  "email": "coach@club.com",
  "role": "coach"
}
```

### `teams`
```json
{
  "name": "FC Barcelona",
  "createdAt": "timestamp"
}
```

### `players`
```json
{
  "name": "Lamine Yamal",
  "position": "RW",
  "teamId": "team-id",
  "jerseyNumber": 19
}
```

### `sessions`
```json
{
  "title": "Pre-Match Briefing",
  "coachId": "user-id",
  "teamId": "team-id",
  "formation": "4-3-3",
  "status": "upcoming",
  "playerIds": ["player-id-1", "..."],
  "positions": [
    { "playerId": "p1", "x": 0.5, "y": 0.92, "position": "GK" }
  ],
  "scheduledAt": "timestamp",
  "updatedAt": "timestamp"
}
```

---

## 🎨 Design System

- **Theme**: Material 3, forced dark mode
- **Colors**: Pitch green, Gold accent, Dark backgrounds
- **Typography**: Rajdhani (headings) + Inter (body) via Google Fonts
- **Animations**: flutter_animate for entrances, shimmer for live sessions
- **Pitch**: Custom `CustomPainter` with alternating grass stripes, all standard lines

---

## 📦 Key Dependencies

| Package | Purpose |
|---------|---------|
| `firebase_core` + `firebase_auth` + `cloud_firestore` | Backend |
| `flutter_riverpod` | State management |
| `go_router` | Navigation + guards |
| `google_fonts` | Rajdhani + Inter typography |
| `flutter_animate` | Smooth animations |
| `intl` | Date formatting |

---

## 🔧 Performance Notes

- **Drag & drop**: Uses `AnimatedPositioned` with `Duration.zero` during drag and 300ms ease-out on snap — prevents jank
- **Firestore writes**: Position updates debounced on drag end only (not during drag)
- **Streams**: Riverpod `StreamProvider` ensures single subscription per collection
- **Offline**: Firestore SDK automatically caches data; offline reads work; writes queue

---

## 🧪 Testing the App

1. Create admin user (Firebase Console)
2. Login as admin → Create a team → Add players → Create a session → Assign coach
3. Create coach user → Login → Open session → Drag players on board
4. Create assistant user → Login → Open same session → See real-time position sync

---

## 📄 License

MIT — Built for professional football clubs and tactical analysts.
