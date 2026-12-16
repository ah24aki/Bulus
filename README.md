<div align="center">

# 📍 Buluş

**A map-based campus event app with QR check-in**
**QR ile katılım takibi yapan harita tabanlı kampüs etkinlik uygulaması**

![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4-6DB33F?logo=springboot&logoColor=white)
![Java](https://img.shields.io/badge/Java-21-ED8B00?logo=openjdk&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![OpenStreetMap](https://img.shields.io/badge/Map-OpenStreetMap-7EBC6F?logo=openstreetmap&logoColor=white)

[English](#english) · [Türkçe](#türkçe)

<img src="docs/screenshots/bulus-showcase.png" alt="Buluş screens: map, event details, nearby events and my events" width="860"/>

</div>

---

## English

### The problem

On campus, event announcements get lost in group chats. People don't know **where** an event is, **when** it starts, or **who** is coming — and organizers have no reliable way to know who actually showed up.

### The solution

**Buluş** ("meet up" in Turkish) puts every event on a map. Anyone can create an event at a location, others discover it on the map or in a "nearby" list, join it, and confirm their attendance by scanning the organizer's **QR code**.

### Features

- 🗺️ **Interactive map** (OpenStreetMap) with color-coded pins per category, search and category filters
- 📍 **Nearby events** sorted by distance from the user's GPS location
- ➕ **Create events** by picking a point on the map, with date, time, category and capacity
- ✅ **Join events** with capacity limits and duplicate protection
- 📷 **QR check-in** — the organizer shows a QR code, attendees scan it to record real attendance
- ⏱️ **Time-window validation** on the server: check-in opens 1 hour before the start and closes when the event ends
- 👤 **Accounts** with BCrypt-hashed passwords and a persistent login session
- 👀 **Guest mode** — browse the map without an account; joining or creating asks you to sign in
- 🗂️ **My events** — events I created and events I joined
- 🔒 **Ownership rules** — only the organizer can delete an event

### Screenshots

<img src="docs/screenshots/bulus-all-screens.png" alt="All Buluş screens: welcome, map, nearby events, event details, my events and profile" width="760"/>

### Architecture

```mermaid
flowchart LR
    subgraph Phone["📱 Flutter app"]
        UI[Screens] --> API[ApiService<br/>http + JSON]
    end
    subgraph Server["☕ Spring Boot"]
        C[Controllers<br/>Auth · Event] --> R[JPA Repositories]
    end
    DB[(PostgreSQL<br/>users · events · attendance)]
    OSM[OpenStreetMap tiles]
    API -- REST / JSON --> C
    R -- SQL --> DB
    OSM -.-> UI
```

All screens talk to the backend through a single `ApiService` class. The server validates every rule again (password length, ownership, capacity, check-in window), so the app cannot bypass them.

### Tech stack

| Layer | Technologies |
| --- | --- |
| Mobile | Flutter (Dart), Material 3, `flutter_map`, `latlong2`, `geolocator`, `mobile_scanner`, `qr_flutter`, `shared_preferences`, `http` |
| Backend | Java 21, Spring Boot 4, Spring Web MVC, Spring Data JPA (Hibernate), `spring-security-crypto` (BCrypt) |
| Database | PostgreSQL 16 |
| Map | OpenStreetMap (free, open data) |

### REST API

| Method | Endpoint | Description |
| --- | --- | --- |
| POST | `/api/auth/register` | Create an account (password stored as a BCrypt hash) |
| POST | `/api/auth/login` | Sign in |
| GET | `/api/events` | All events with organizer name and attendee count |
| GET | `/api/events/nearby?lat=&lng=&radiusKm=` | Events within a radius, with distance |
| GET | `/api/events/{id}` | One event |
| POST | `/api/events` | Create an event |
| DELETE | `/api/events/{id}?userId=` | Delete (organizer only) |
| POST | `/api/events/{id}/join` | Join an event |
| POST | `/api/events/{id}/checkin` | Record attendance (QR) |
| GET | `/api/events/user/{userId}` | Events the user created and joined |

### Project structure

```
Bulus/
├── mobile-app/                 Flutter application
│   └── lib/
│       ├── screens/            map, nearby, event detail, add event, QR, auth…
│       ├── services/           api_service.dart (all HTTP calls)
│       ├── models/             User, Event (+ fromJson)
│       ├── widgets/            reusable UI parts
│       ├── session.dart        persistent login (SharedPreferences)
│       ├── theme.dart          colors and global theme
│       └── utils.dart          helpers (dates, categories, messages)
└── server/                     Spring Boot REST API
    └── src/main/java/com/bulus/
        ├── controller/         AuthController, EventController
        ├── model/              JPA entities: User, Event, Attendance
        ├── repository/         Spring Data repositories
        ├── dto/                request / response objects
        └── config/             BCrypt password encoder
```

### Getting started

**Requirements:** Flutter SDK, Java 21, PostgreSQL 16, Android device or emulator.

**1. Database**

```sql
CREATE DATABASE etkinlik_db;
```

Tables are created automatically by Hibernate on first run.

**2. Server**

Credentials are never stored in the repository. Either set environment variables:

```bash
export DB_PASSWORD=your_password          # Windows PowerShell: $env:DB_PASSWORD="your_password"
# optional: DB_URL, DB_USERNAME, PORT
```

or copy `server/application-local.properties.example` to `server/application-local.properties` (git-ignored) and fill it in. Then:

```bash
cd server
./mvnw spring-boot:run                    # Windows: .\mvnw.cmd spring-boot:run
```

The API runs on `http://localhost:8080`.

**3. Mobile app**

```bash
cd mobile-app
flutter pub get
flutter run                               # Android emulator uses http://10.0.2.2:8080/api by default
```

On a real phone, pass your computer's address:

```bash
flutter run --dart-define=API_URL=http://192.168.x.x:8080/api
```

or connect over USB and forward the port: `adb reverse tcp:8080 tcp:8080` with `API_URL=http://localhost:8080/api`.

### Security notes

- Passwords are hashed with **BCrypt**; they are never returned by the API or stored on the phone.
- Login errors use one generic message, so the API does not reveal which e-mails are registered.
- Database credentials come from environment variables or a git-ignored local file.
- Business rules (ownership, capacity, check-in window) are enforced on the server.

### Roadmap

- [ ] JWT authentication instead of sending `userId` with requests
- [ ] Questions & answers under each event
- [ ] Follow organizers and get notified about their new events
- [ ] Rate events after attending
- [ ] Directions, calendar export and Google sign-in

---

## Türkçe

### Problem

Kampüste etkinlik duyuruları grup sohbetlerinde kayboluyor. Etkinliğin **nerede**, **ne zaman** olduğu ve **kimlerin** katılacağı bilinmiyor; düzenleyenin de gerçekte kimin geldiğini öğrenmesinin güvenilir bir yolu yok.

### Çözüm

**Buluş**, tüm etkinlikleri harita üzerinde gösterir. Herkes bir konuma etkinlik oluşturabilir; diğer kullanıcılar etkinliği haritada veya "Yakınımda" listesinde bulur, katılır ve düzenleyenin **QR kodunu** okutarak katılımını kaydeder.

### Özellikler

- 🗺️ Kategoriye göre renklendirilmiş işaretçiler, arama ve filtreleme içeren **interaktif harita** (OpenStreetMap)
- 📍 GPS konumuna göre mesafeye sıralı **yakındaki etkinlikler**
- ➕ Haritadan konum seçerek tarih, saat, kategori ve kontenjanla **etkinlik oluşturma**
- ✅ Kontenjan ve tekrar kontrolüyle **etkinliğe katılma**
- 📷 **QR ile yoklama** — düzenleyen QR gösterir, katılımcı okutur
- ⏱️ Sunucu tarafında **zaman kontrolü**: yoklama başlangıçtan 1 saat önce açılır, etkinlik bitince kapanır
- 👤 **BCrypt** ile şifrelenmiş parolalar ve kalıcı oturum
- 👀 **Misafir modu** — hesapsız harita gezintisi
- 🗂️ **Etkinliklerim** — oluşturduğum ve katıldığım etkinlikler
- 🔒 Etkinliği yalnızca **düzenleyen silebilir**

### Mimari

Uygulama **Flutter**, sunucu **Spring Boot**, veritabanı **PostgreSQL**. Tüm sayfalar sunucuyla tek bir `ApiService` sınıfı üzerinden **REST / JSON** ile haberleşir. Harita görüntüleri ücretsiz **OpenStreetMap**'ten, işaretçiler ise kendi sunucumuzdan gelir. Tüm kurallar sunucuda tekrar kontrol edilir.

### Kurulum

1. PostgreSQL'de `etkinlik_db` veritabanını oluşturun (tablolar otomatik oluşur).
2. Veritabanı şifresini `DB_PASSWORD` ortam değişkeniyle verin ya da `server/application-local.properties.example` dosyasını `application-local.properties` olarak kopyalayıp doldurun. Bu dosya Git'e eklenmez.
3. Sunucu: `cd server` → `.\mvnw.cmd spring-boot:run`
4. Uygulama: `cd mobile-app` → `flutter pub get` → `flutter run`
   Gerçek telefonda: `flutter run --dart-define=API_URL=http://<bilgisayar-ip>:8080/api`

### Gelecek çalışmalar

JWT ile kimlik doğrulama, etkinliğe soru sorma, düzenleyeni takip etme, katılım sonrası puanlama, yol tarifi, takvime ekleme ve Google ile giriş.

---

<div align="center">

Developed as a Mobile Programming course project at **Bingöl University** · Bingöl Üniversitesi Mobil Programlama dersi projesi

</div>
