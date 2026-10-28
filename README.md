# Neo Rental - Luxury Offline-First Car Rental Application 

An offline-first, high-fidelity luxury car rental mobile application built in Flutter. This application provides a premium user interface with a custom midnight styling, fluid transitions, and a complete checkout and loyalty transaction flow operating without external network requirements.

---

## Project Description

Neo Rental is a luxury vehicle rental application designed to demonstrate premium mobile user experiences, advanced custom animations, and responsive offline architecture. The project is built using a feature-based structure to isolate domain business modules (authentication, home landing, vehicle discovery, checkout, notifications, and profile tracking) and implements local persistent storage boxes via Hive and SharedPreferences.

The design utilizes a tailored midnight palette to reflect high-end executive dashboards:
*   Midnight Violet-Black (`0xFF0A0C16`) for primary scaffold backdrops.
*   Midnight Violet (`0xFF111424`) for cards and floating overlay sheets.
*   Emerald Green (`0xFF10B981`) for pricing tags, completed statuses, and checkmarks.
*   Amber Gold (`0xFFF97316` / `0xFFD97706`) for VIP tiers and points metrics.

---

## App Overview

The application lifecycle revolves around a reactive state management flow. When a session starts, authentication caches are loaded from local preferences. The user is presented with a dashboard showing promotional banners, vehicle category selectors, and popular choices. 

*   **Interactive Search & Custom Filters**: Restricts search results via range slider controls and categories.
*   **Parallax Details**: Detailed vehicle specifications cards and multi-image sliders.
*   **Interactive Stepper & Visual Gate Pickers**: Date selecting occurs inline using horizontal strips and days-counter controllers. Tapping airport locations displays interactive terminal gate grids.
*   **Loyalty & Wallet Integration**: Confirming a booking deducts mock funds from the persistent wallet cache and updates loyalty tiers based on active reservation volumes.
*   **Trip Alerts**: A notification center reacts to changes in booking statuses.

---

## Features

*   **Custom Inline Date & Stepper Controller**: Avoids standard screen overlay calendars in favor of a horizontal next-7-days strip combined with an interactive day stepper.
*   **Visual Airport Terminal Gate Grid**: Dynamically displays gate delivery buttons (e.g. T1 - Gate A3, T2 - Gate 10) on airport pickup selections.
*   **Dynamic Loyalty & Wallet System**: Calculates cashback points (10% of total) and sets VIP member tiers (Silver, Gold, VIP Platinum) dynamically based on user history. Supports payment checkouts directly from a ₹15,000 mock wallet balance.
*   **Animated Price Rolling Ticker**: Features implicit animations to roll numbers up/down dynamically on insurance toggles or coupon code application.
*   **Dashboard Notification Overlay**: Real-time app-wide notifications tracking trip confirmation statuses and pending license uploads.
*   **Offline-First Architecture**: Completely functional offline database storage boxes, syncing user profiles, bookmarks, search history, and bookings list.

---

## Project File Structure

```
lib/
├── core/
│   ├── routes/          # Application navigation routing paths
│   ├── theme/           # Premium dark and light theme styles
│   └── widgets/         # Shared UI inputs, buttons, and custom glass cards
├── database/            # Hive box wrappers and SharedPreferences adapters
├── features/
│   ├── authentication/  # Login, profile registration, and user model data
│   ├── booking/         # Checkout logic, date-picker, gate grids, and pricing tickers
│   ├── bookings/        # Upcoming, completed, and cancelled reservation logs
│   ├── car_details/     # Parallax layouts, specification cards, and favorite inputs
│   ├── home/            # Greeting header, category selections, and notification sheet
│   └── search/          # Range sliders and search query filtering
└── models/              # Entity classes (User, Car, Booking)
```

---

## Dependencies

| Dependency | Purpose |
| :--- | :--- |
| `flutter` | Core Mobile Application SDK |
| `provider` | State Management and Controller dependency injections |
| `hive` | High-performance, lightweight local key-value store |
| `hive_flutter` | Hive extension with Flutter utility bindings |
| `flutter_animate` | Liquid animations, fades, bounces, and translations |
| `google_fonts` | Typography customization (Outfit typeface) |
| `gap` | Explicit flexible padding blocks |
| `intl` | Date formatting and locale parsers |

---

## Screenshots

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="assets/images/Screenshot_1783666243.png" width="185" /> | <img src="assets/images/Screenshot_1783666272.png" width="185" /> | <img src="assets/images/Screenshot_1783666290.png" width="185" /> | <img src="assets/images/Screenshot_1783666294.png" width="185" /> |
| <img src="assets/images/Screenshot_1783666319.png" width="185" /> | <img src="assets/images/Screenshot_1783666323.png" width="185" /> | <img src="assets/images/Screenshot_1783666331.png" width="185" /> | <img src="assets/images/Screenshot_1783666365.png" width="185" /> |
| <img src="assets/images/Screenshot_1783666442.png" width="185" /> | <img src="assets/images/Screenshot_1783666446.png" width="185" /> | <img src="assets/images/Screenshot_1783666466.png" width="185" /> | <img src="assets/images/Screenshot_1783666471.png" width="185" /> |
| <img src="assets/images/Screenshot_1783666478.png" width="185" /> | <img src="assets/images/Screenshot_1783666485.png" width="185" /> | <img src="assets/images/Screenshot_1783666494.png" width="185" /> | <img src="assets/images/Screenshot_1783666499.png" width="185" /> |
| <img src="assets/images/Screenshot_1783666508.png" width="185" /> | <img src="assets/images/Screenshot_1783666512.png" width="185" /> | <img src="assets/images/Screenshot_1783666516.png" width="185" /> | <img src="assets/images/Screenshot_1783666524.png" width="185" /> |
| <img src="assets/images/Screenshot_1783666540.png" width="185" /> | <img src="assets/images/Screenshot_1783666548.png" width="185" /> | | |

---

## Upcoming Features

*   **Real-time Payment Integration**: Support for payment gateways (Razorpay, Stripe) for real booking transactions.
*   **Visual Mapbox GPS Navigation**: Direct visual pickup mapping showing the delivery vehicle moving in real-time.
*   **Driving License OCR Verification**: Automatic driver license scanning and verification using mobile cameras.
*   **Multi-currency Support**: Settings option to toggle pricing between Indian Rupees (₹), US Dollars ($), and Euros (€).

---

## Installation Steps

### Prerequisites
*   Flutter SDK (version 3.10.0 or higher)
*   Dart SDK (version 3.0.0 or higher)
*   Android Studio / Xcode for emulators

### Setup Guide
1.  **Clone the Repository**:
    ```bash
    git clone https://github.com/javid4962/car_rental.git
    cd car_rental
    ```

2.  **Download Flutter Dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Run Code Linter and Analysis**:
    ```bash
    flutter analyze
    ```

4.  **Execute the Application**:
    *   Connect your physical device or start an emulator, then execute:
    ```bash
    flutter run
    ```

---

## Author Information

*   **Developer**: Javid
*   **GitHub Profile**: [javid4962](https://github.com/javid4962)
