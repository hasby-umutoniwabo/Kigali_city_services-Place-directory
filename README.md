# Kigali City Services & Places Directory

A Flutter mobile application that helps Kigali residents discover and navigate public services and leisure locations across the city.

## Features

- **Authentication** — Email/password signup, email verification, and secure login via Firebase Auth
- **Directory Listing** — Browse all city services with search and category filtering
- **CRUD Operations** — Authenticated users can create, edit, and delete their own listings
- **Interactive Maps** — View all listings on an OpenStreetMap-powered map with location pins
- **Get Directions** — One-tap navigation to any listing via Google Maps
- **Category Filters** — Filter by Hospital, Police Station, Library, Restaurant, Supermarket, and more
- **Real-time Updates** — Listings sync in real-time via Firestore streams

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x (Dart) |
| Backend | Firebase (Auth + Firestore) |
| State Management | Provider + ChangeNotifier |
| Maps | flutter_map (OpenStreetMap) |
| Navigation | url_launcher → Google Maps |

## Architecture

```
lib/
├── models/          # Data classes (UserModel, ListingModel)
├── services/        # Firebase logic (AuthService, ListingService)
├── providers/       # State management (AuthProvider, ListingProvider)
├── screens/         # UI screens
│   ├── auth/        # Login, Signup, VerifyEmail
│   ├── directory/   # Main listing browse screen
│   ├── listings/    # Detail, Form, My Listings
│   ├── map/         # Full map view
│   └── settings/    # User profile & settings
├── widgets/         # Reusable UI components
└── utils/           # Theme and constants
```

## State Management

Provider pattern with ChangeNotifier:

```
Firebase Auth Stream
        │
        ▼
  AuthProvider ──── notifyListeners() ──── AuthGate (UI)
        │
        ▼
  AuthStatus: unknown / authenticated / emailUnverified / unauthenticated

Firestore Stream
        │
        ▼
  ListingProvider ── filteredListings ──── DirectoryScreen / MapView
```

- `AuthProvider` listens to `FirebaseAuth.authStateChanges()` and manages navigation state
- `ListingProvider` subscribes to Firestore real-time streams and handles search/filter logic
- No direct Firebase calls from UI — all operations go through services → providers

## Firestore Database Structure

```
Firestore
├── users/
│   └── {uid}/
│       ├── uid: string
│       ├── email: string
│       ├── displayName: string
│       └── createdAt: timestamp
│
└── listings/
    └── {listingId}/
        ├── name: string
        ├── category: string
        ├── address: string
        ├── contact: string
        ├── description: string
        ├── latitude: number
        ├── longitude: number
        ├── createdBy: string (uid)
        ├── timestamp: timestamp
        ├── rating: number
        └── reviewCount: number
```

### Firestore Security Rules

- Users can only read/write their own profile document
- All authenticated users can read listings
- Users can only update/delete listings they created (`createdBy == request.auth.uid`)

## Setup Instructions

### Prerequisites
- Flutter SDK 3.x
- Firebase CLI
- Android Studio or Xcode

### Steps

```bash
# Clone the repo
git clone https://github.com/hasby-umutoniwabo/Kigali_city_services-Place-directory.git
cd Kigali_city_services-Place-directory

# Install dependencies
flutter pub get

# Configure Firebase (requires your own Firebase project)
flutterfire configure

# Run the app
flutter run
```

> Note: You need to create your own Firebase project and run `flutterfire configure` to generate `firebase_options.dart`. The `google-services.json` and `GoogleService-Info.plist` files are excluded from this repo for security.

## Screenshots

| Directory | Map View | Listing Detail |
|---|---|---|
| Search & filter listings | All pins on OpenStreetMap | Map + directions |

## License

MIT
