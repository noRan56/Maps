## 🗺️ Maps App

A Flutter-based Google Maps & Places Search App with route drawing, search history, and location tracking.
This app integrates Google Maps API, Nominatim OpenStreetMap API, and OSRM Routing API to provide a simple navigation experience.

## ✨ Features

- 📍 Get Current Location using Geolocator.

- 🗺️ Interactive Google Map with custom markers and polylines.

- 🔎 Floating Search Bar to search places with autocomplete suggestions.

- 📝 Search History stored locally using Bloc + SharedPreferences.

- 🚗 Draw Routes between your current location and a selected destination (via OSRM API).

- ⏱️ Distance & Time Estimation shown in a bottom sheet.

- 📚 History Screen & Drawer for quick access to previous searches.

- 🎨 Clean UI with custom colors and icons.

## 📸 Screenshots

## 🛠️ Tech Stack

- Flutter (UI + State Management)

- Google Maps Flutter (google_maps_flutter)

- Geolocator (for GPS)

- Bloc / Cubit (state management)

- SharedPreferences (local persistence)

- Nominatim API (place search)

- OSRM Routing API (routes & polyline)

- Material Floating Search Bar 2 (UI search bar)

## 📂 Project Structure

```
 lib/
 │
 ├── business_logic/
 │ └── cubit/ # HistoryCubit for managing search history
 │
 ├── constants/
 │ └── colors.dart # Custom color constants
 │
 ├── helpers/
 │ ├── location_helpers.dart # GPS + location logic
 │ └── services.dart # API services (Nominatim, OSRM)
 │
 ├── presentation/
 │ ├── screens/
 | |  └── map_screen.dart # Main Map screen
 │ │  └── history_places.dart # History places list screen
 │ └── widgets/
 │ └── my_drawer.dart # Drawer with saved places
 │
 └── main.dart
```

## 🚀 Getting Started

1. Clone Repo

```

git clone https://github.com/moRan56/Maps.git
cd maps_app

```

2. Install Dependencies

```

flutter pub get

```

3. Add API Keys

For Google Maps Flutter, add your Google Maps API key in:
android/app/src/main/AndroidManifest.xml

```

<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY"/>

```

4. Run the App

```

flutter run

```

## 🔧 Configuration

Replace OSRM & Nominatim endpoints in services.dart if needed.

Ensure Location Permission is enabled for Android/iOS.

## 🧪 Example Usage

Open the app → Current location loads.

Use the floating search bar to find a place.

Select a place → Route drawn + distance & time shown.

Previous searches saved in History (accessible from Drawer or History screen).

## 🤝 Contributing

Feel free to fork this repo and submit pull requests. 🚀

## 📜 License

This project is licensed under the MIT License.

```

```
