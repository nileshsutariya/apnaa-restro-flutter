# Apnaa Restro – Flutter Mobile Application

A complete, modern, user-friendly Flutter mobile application for **Apnaa Restro** (Smart POS & Restaurant Management System), matching the web application's brand identity, color palette, real-time Socket.IO workflow, and REST APIs.

## Features
- **Brand-Matched UI/UX**: Exact Apnaa Restro color system (`#70B56A` Sage/Restro Green, `#ECF1EB` Soft Green Light, `#243922` Deep Forest Green, `#DCE7DB` Border Green, and full Dark Mode `#2E7746` / `#121212` / `#000000`) with **Nunito** typography.
- **Easy Mobile-First Operation**:
  - **Smart Bottom Navigation** with quick access to **Dashboard**, **POS**, **Orders**, **Kitchen**, and a **More Menu** sheet for **Reservations**, **Customers**, **Invoices**, **Inventory**, **Reports**, **Feedback**, and **Settings**.
  - **Scope & Plan-Feature Aware** access control matching the web backend.
- **POS Terminal**:
  - Dining types (`Dine In`, `Delivery`, `Take Away`), Table selection, Customer picker/quick-add, QR Orders import, Draft orders.
  - Category filter chips, instant search, Variant & Addon bottom sheet.
  - Exclusive & Inclusive tax calculation + Service Charge calculation.
  - **Send to Kitchen**, **Pay & Complete**, and **Split / Partial Payments**.
- **Live Orders & Kitchen Display (KDS)**:
  - Real-time updates via **Socket.IO** (`new_order`, `order_update`, `order_update_backend`).
  - One-tap item status progression (`Preparing` -> `Completed`), Table order summary, payment collection, and cancellation.
- **Back Office**:
  - **Dashboard** with KPI cards, top selling items, reservations, and quick stats.
  - **Reservations** (date filters, search, add/edit/delete).
  - **Customers** (paginated list, search, add/edit/delete).
  - **Invoices** (date filters, search, digital receipt viewer).
  - **Inventory** (All / In Stock / Low / Out filters, add item, stock IN/OUT/WASTAGE movements).
  - **Reports** (Today / Yesterday / 7 Days / This Month / Custom Range analytics & charts).
  - **Feedback** (overall rating breakdown, category scores, customer reviews).
  - **Settings** (Store profile, Tables, Categories, Payment Types, Taxes, Staff Users, Dark/Light Theme toggle).

## Getting Started

1. **Ensure Flutter SDK (>= 3.3.0)** is installed on your development machine.
2. If native build runners (`android/` gradle wrapper or `ios/` Xcode project) are needed on your machine, run:
   ```bash
   cd flutter
   flutter create . --platforms=android,ios
   ```
   *(This preserves `lib/`, `assets/`, and `pubspec.yaml` while generating any missing platform runner files.)*
3. Fetch dependencies:
   ```bash
   flutter pub get
   ```
4. Configure API URL (optional, defaults to production `https://restro.apnaa.in/backend/api/v1` in `lib/core/config/app_config.dart`, or override via `--dart-define`):
   ```bash
   flutter run --dart-define=API_BASE_URL=https://restro.apnaa.in/backend/api/v1
   ```
5. Build release APK:
   ```bash
   flutter build apk --release
   ```
