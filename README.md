<div align="center">

# SafeRoute

**Mobile app for hiker safety and search-and-rescue coordination in remote areas.**

[English](README.md) · [Português](README.pt-BR.md)

![Flutter](https://img.shields.io/badge/Flutter-3-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-offline%20queue-003B57?logo=sqlite&logoColor=white)
![OpenStreetMap](https://img.shields.io/badge/OpenStreetMap-maps-7EBC6F?logo=openstreetmap&logoColor=white)
![i18n](https://img.shields.io/badge/i18n-PT%20%7C%20EN%20%7C%20ES-555555)

</div>

SafeRoute (*Rota Segura*) lets hikers plan a trip, record their route by GPS and send an SOS even
without signal. Rescue teams see active incidents on a map and split the search area into sectors.
The backend lives in [Safe-Route-API](https://github.com/MatheusGomeesDev/Safe-Route-API).

It was built as the capstone project (TCC) of the Systems Analysis and Development program at
Universidade Tuiuti do Paraná (Curitiba, Brazil) in 2026, and is a working prototype.

<div align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Home with the ongoing trip">
  <img src="docs/screenshots/plan-activity.png" width="200" alt="Planning a trip">
  <img src="docs/screenshots/map-points.png" width="200" alt="Map with collaborative points">
  <br>
  <img src="docs/screenshots/sos.png" width="200" alt="SOS confirmation">
  <img src="docs/screenshots/teams.png" width="200" alt="Active incidents and rescue teams">
  <img src="docs/screenshots/rescue-grid.png" width="200" alt="Search grid over the incident area">
</div>

## Features

**For hikers**
- Plan a trip: trail, expected return time, minors in the group, weather forecast for the day and the
  trail's average duration based on past trips.
- Record the route by GPS, with distance and elapsed time.
- Download the map of the area before leaving, to use it offline.
- Trigger an SOS. Without signal, the alert is queued on the phone with the time it was triggered
  and sent automatically when the connection comes back; GPS points work the same way.
- Manage emergency contacts.
- See and add collaborative points on the map (water source, shelter, danger, blocked path and more).

**For rescue teams**
- See active incidents with the victim's last position, route and emergency contacts.
- Lay a search grid over the map, claim sectors and mark them as verified.
- Create teams and approve or reject join requests (team leader).

**General:** Portuguese, English and Spanish; light and dark themes.

## Highlights

- **Offline-first.** SOS alerts and GPS points are written to a local SQLite queue when the request
  fails. A sync service watches connectivity, retries on reconnect and on app start, and uploads GPS
  points in batches per activity. Logging out flushes the queue first, so one user's data is never
  sent with another user's session.
- **Search grid on the map.** Cells of 100 m × 100 m are computed from the victim's coordinates
  (`lib/core/utils/grid_math.dart`) and drawn over the map with their status (not verified, being
  searched, verified).
- **Offline maps.** Map tiles for the trip area are downloaded and cached before the hike starts.
- **No hardcoded endpoints.** The API URL is injected at build time with `--dart-define`.

## Tech stack

| Area | Technology |
|---|---|
| Framework | Flutter, Dart 3 |
| State | `provider` |
| Networking | `http` (REST + JWT) |
| Local storage | `sqflite` (offline queue), `shared_preferences` (session) |
| Location and connectivity | `geolocator`, `connectivity_plus` |
| Maps | `flutter_map` with OpenStreetMap tiles |
| Weather | [Open-Meteo](https://open-meteo.com/) (no API key needed) |

## Getting started

**Requirements:** [Flutter](https://docs.flutter.dev/get-started/install) 3 and the
[SafeRoute API](https://github.com/MatheusGomeesDev/Safe-Route-API) running.

```bash
git clone https://github.com/MatheusGomeesDev/Safe-Route-APP.git
cd Safe-Route-APP
flutter pub get
```

The API address is passed with `--dart-define=API_BASE_URL=...`. Without it, the app uses
`http://127.0.0.1:8080/api`.

| Where the app runs | Command |
|---|---|
| Browser or desktop, API on the same machine | `flutter run -d chrome` |
| Android emulator, API on the host | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api` |
| Phone on the same Wi-Fi | `flutter run --dart-define=API_BASE_URL=http://<PC_IP>:8080/api` |
| Release APK pointing to a server | `flutter build apk --release --dart-define=API_BASE_URL=http://<SERVER_IP>:8080/api` |

Sign in with one of the API's demo accounts, for example `trilheiro@rotasegura.test` (hiker) or
`admin@rotasegura.test` (admin), password `RotaSegura377`. All accounts are listed in the
[seed README](https://github.com/MatheusGomeesDev/Safe-Route-API/blob/main/db_seed/README.md).

## Project structure

```
lib/
├── core/        networking, local database, GPS, offline sync, offline maps, weather, theme
├── l10n/        translations (pt, en, es)
├── models/      API data models
├── providers/   state for each area of the app
└── screens/     screens (auth, main tabs, hiker, rescue)
```

## Tests

```bash
flutter test
```

One test calls the Open-Meteo API and needs an internet connection.

## Roadmap

SafeRoute reduces the risk of the two scenarios that motivated it (no signal in the field and a
hiker who doesn't come back on time), but does not eliminate them. These are the next steps the team
mapped during development.

**Safety features**
- [ ] **Overdue alert** when an activity isn't finished by the expected return time plus a tolerance
  margin. The return time is already recorded; this is the top priority.
- [ ] **Automatic notifications** to emergency contacts when an SOS is triggered, and push
  notifications to rescue teams when a new incident is created.
- [ ] **Cancelled state for incidents**, so a false alarm can be closed as such.
- [ ] **SOS without a planned activity**, and a way for a relative to report a missing person.
- [ ] **Backtrack guide** suggesting a way back based on the route already recorded.
- [ ] **Role management screen**, so an admin can grant the rescue-team role in the app.
- [ ] **Community moderation of collaborative points and trails.** Today any user can mark a point
  as inactive. The plan is for the hiking community to keep points and trails up to date by voting
  on and rating them, with each one's reliability rising or falling with those ratings.
- [ ] **Integration with official emergency services** (193 / fire department).
- [ ] **Longer term:** satellite communication and AI to prioritize search sectors.

**App and release**
- [ ] **Store release.** As a prototype, the app still uses the default package id
  (`com.example.safe_route_app`), signs release builds with the debug key and allows plain HTTP,
  because the prototype API runs without TLS.
- [ ] **Tile provider.** Bulk tile downloads should move from the public OpenStreetMap servers to a
  dedicated or paid tile provider, as OSM's usage policy requires.
- [ ] Validation still pending: running on iOS and measuring battery use in the field.
