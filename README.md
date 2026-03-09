# Kigali City Services & Places Directory

A Flutter mobile application that helps Kigali residents discover and navigate public services and leisure locations across the city.

## Features

- Authentication: Email/password signup, email verification, and secure login via Firebase Auth
- Directory Listing: Browse all city services with search and category filtering
- CRUD Operations: Authenticated users can create, edit, and delete their own listings
- Interactive Maps: View all listings on an OpenStreetMap-powered map with location pins
- Get Directions: One-tap navigation to any listing via Google Maps
- Category Filters: Filter by Hospital, Police Station, Library, Restaurant, Supermarket, and more
- Real-time Updates: Listings sync in real-time via Firestore streams

## Tech Stack

- Framework: Flutter 3.x (Dart)
- Backend: Firebase (Auth + Firestore)
- State Management: Provider + ChangeNotifier
- Maps: flutter_map (OpenStreetMap)
- Navigation: url_launcher to Google Maps

## Architecture

lib/
├── models/          # Data classes (UserModel, ListingModel)
├── services/        # Firebase logic (AuthService, ListingService)
├── providers/       # State management (AuthProvider, ListingProvider)
├── screens/         # UI screens
│   ├── auth/        # Login, Signup, VerifyEmail
│   ├── directory/   # Main listing browse screen
│   ├── listings/    # Detail, Form, My Listings
│   ├── map/         # Full map view
│   └── settings/    # User profile and settings
├── widgets/         # Reusable UI components
└── utils/           # Theme and constants

## Firestore Database Structure

users/{uid}: uid, email, displayName, createdAt
listings/{id}: name, category, address, contact, description, latitude, longitude, createdBy, timestamp, rating, reviewCount

## Firestore Security Rules

- Users can only read and write their own profile document
- All authenticated users can read listings
- Users can only update or delete listings they created

## Setup Instructions

git clone https://github.com/hasby-umutoniwabo/Kigali_city_services-Place-directory.git
cd Kigali_city_services-Place-directory
flutter pub get
flutterfire configure
flutter run

## Demo Video

https://vimeo.com/1171869709/57fc3d9fe9