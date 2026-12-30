# Electric Track

Electric Track is a starter project for discovering EV charging stations. It contains an Android app built with Flutter/Dart, a JavaScript REST API built with Node.js/Express, a React admin dashboard, and MongoDB for station data.

## Folder structure

```text
.
├── Source-Code/
│   └── mobile/                 # Flutter Android app: home, search, map, favorites
├── api/
│   ├── src/
│   │   ├── models/             # MongoDB users and stations (reviews embedded in stations)
│   │   ├── routes/             # Auth, stations, reviews, favorites endpoints
│   │   ├── utils/              # Request validation
│   │   ├── app.js              # Express middleware and routes
│   │   └── server.js           # MongoDB connection and HTTP startup
│   ├── test/                   # Node.js built-in tests
│   └── .env.example            # Local API configuration template
├── admin/                      # React + Vite station-management dashboard
├── docker-compose.yml          # Local MongoDB service
└── README.md
```

## Run locally

Requirements: Flutter SDK, Node.js 20+, npm, and Docker Desktop (or a MongoDB server).

1. Start MongoDB from the repository root:

   ```powershell
   docker compose up -d mongodb
   ```

2. Start the API in a terminal:

   ```powershell
   cd api
   Copy-Item .env.example .env
   npm install
   npm run seed
   npm run dev
   ```

   The API listens on `http://localhost:4000`. `GET /health` checks API availability;
   station endpoints are under `/api/stations`, and mobile registration is
   `POST /api/auth/register`. Before starting, edit `api/.env` and set `JWT_SECRET`
   to a private random value of at least 32 characters.

3. Start the admin dashboard in another terminal:

   ```powershell
   cd admin
   npm install
   npm run dev
   ```

   Open the Vite URL (normally `http://localhost:5173`). Set `VITE_API_URL` in
   `admin/.env` to override the API URL.

4. Run the Android app in a third terminal:

   ```powershell
   cd Source-Code/mobile
   flutter run
   ```

   The default API URL uses Android Emulator's host bridge
   (`http://10.0.2.2:4000/api`). For a physical device, pass your computer's
   reachable LAN URL, for example:

   ```powershell
   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:4000/api
   ```

   The Android debug manifest allows cleartext HTTP for local development only.
   For a physical phone, keep the phone and computer on the same Wi-Fi network
   and use the computer's reachable LAN IP. The API and MongoDB must be running
   on the computer. Use HTTPS and a production API URL for release builds.

   For the Google Maps screen, add `MAPS_API_KEY=your-restricted-key` to your
   user Gradle properties file at `%USERPROFILE%\.gradle\gradle.properties`
   (create the file if it does not exist).
   Restrict the key to this Android app and the Maps SDK for Android. Do not
   commit the key.

   For an Android debug APK, install Android Studio (which includes JDK 17) or
   configure JDK 17 as `JAVA_HOME`, then run from `Source-Code/mobile`. For an
   emulator, the default API URL is `http://10.0.2.2:4000/api`. For a physical
   phone, replace the example IP with the computer's Wi-Fi IPv4 address:

   ```powershell
   flutter build apk --debug --dart-define=API_BASE_URL=http://192.168.1.10:4000/api
   ```

   The APK is created at
   `Source-Code/mobile/build/app/outputs/flutter-apk/app-debug.apk`.
   Configure a valid Maps SDK API key before installing if you want the map
   screen to load. Use an HTTPS API URL and your own release signing config for
   a production APK.

## API overview

- `GET /api/stations` — list stations; supports `?search=...`, `?connector=CCS2`,
  and `?available=true`.
- `POST /api/stations` — add a station.
- `PATCH /api/stations/:id` — update station fields or its open/closed status.
- `DELETE /api/stations/:id` — remove a station.
- `POST /api/auth/register` — register with name, email, phone, and password.
- `POST /api/auth/login` — log in with the registered email or phone number
  and password to receive an access token.
- `GET /api/favorites` — list the signed-in user's saved stations.
- `POST /api/favorites/:stationId` — save a station to favorites.
- `DELETE /api/favorites/:stationId` — remove a favorite.
- `POST /api/stations/:id/reviews` — add a guest review with `author`, `rating`,
  and `comment`.
- `GET /health` — service health check.

Registration stores a bcrypt password hash. Login returns a seven-day bearer
token; favorites require that token and the mobile app stores it in Android's
secure storage. Station-management endpoints are still unauthenticated; add
role-based authorization before exposing them publicly.

MongoDB stores users in `users` and charging stations in `stations`. Favorites
are station references on each user; reviews are embedded under their station.
The React admin uses the station CRUD endpoints to create, edit, and delete
locations.

Guest station reviews can be submitted without an account. Review names are
optional and default to "Guest".

Stations can include an `openingHours` string (for example, `"Open 24 hours"` or
`"06:00-23:00"`) and a `userNotes` string array; older records display "Hours not
provided" and "No user notes yet".

The mobile station search supports Type 2, CCS (including CCS2), and CHAdeMO
connector filters, speed filters (slow below 7 kW, fast 7-22 kW, rapid above
22 kW), and a city selector based on the final comma-separated part of each
station address.

## Checks

```powershell
cd api
npm test
npm run lint
cd ..\admin
npm run build
cd ..\Source-Code\mobile
flutter analyze
flutter test
```

This starter provides station discovery and management, not live charger telemetry,
booking, payments, geolocation, or navigation. Those can be added as separate features.
