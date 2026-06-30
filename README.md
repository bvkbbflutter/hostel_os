# 🏢 HostelOS – Flutter Hostel Management System

A complete, production-ready Flutter hostel management application with offline-first architecture, role-based access control, and automated monthly rent tracking.

---

## ✨ Core Features

### 🔐 Role-Based Access Control
| Role | Access |
|------|--------|
| **Owner** | Full access – hostels, rooms, residents, rent, reports |
| **Manager** | Rooms, residents, rent collection, complaints |
| **Accountant** | Rent records, payment collection, reports |
| **Resident** | Own rent history, complaints, hostel search |
| **Maintenance** | Assigned complaints/tickets |

### 💰 Monthly Rent Tracking (Core Feature)
- **Per-resident, per-month** rent records with statuses: `Paid` / `Pending` / `Overdue` / `Partial` / `Waived`
- One-tap rent generation for all active residents at start of each month
- Auto-overdue detection when due date passes
- Partial payment support with running balance
- Full payment history with receipt numbers
- Collection rate analytics

### 🔔 Rent Reminder System
- Local push notifications for upcoming due dates (configurable days before)
- Overdue alerts with days-overdue count
- Payment confirmation notifications
- Bulk generation notifications

### 🏠 Hostel & Room Management
- Multi-hostel support for one owner
- Rooms with auto-created beds on room creation
- Visual bed grid with status colors
- Real-time occupancy tracking

### 📴 Offline-First Architecture
```
Firebase Firestore
      ↓
Riverpod StreamProvider
      ↓
Hive Local Cache
      ↓
UI (instant)
```

---

## 🚀 Quick Setup

### 1. Configure Firebase

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure your Firebase project
flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID
```

This generates `lib/firebase_options.dart` with your real config.

### 2. Enable Firebase Services
In [Firebase Console](https://console.firebase.google.com):
- ✅ Authentication (Email/Password)
- ✅ Firestore Database
- ✅ Storage
- ✅ Cloud Messaging (FCM)

### 3. Deploy Firestore Rules & Indexes

```bash
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
```

### 4. Install Dependencies & Run

```bash
flutter pub get
flutter run
```

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/       # AppConstants (box names, collections, statuses)
│   ├── router/          # GoRouter with role-based redirect
│   ├── theme/           # AppTheme, AppColors
│   └── utils/           # HiveService, RentReminderService, SyncService
│
├── data/
│   ├── models/          # Hive models with Firestore adapters
│   │   ├── user_model.dart
│   │   ├── hostel_model.dart
│   │   ├── room_model.dart
│   │   └── rent_record_model.dart
│
├── domain/
│   └── entities/        # Pure Dart entities
│       ├── user_entity.dart
│       ├── hostel_entity.dart
│       ├── room_entity.dart
│       ├── bed_entity.dart
│       ├── resident_entity.dart
│       ├── rent_record_entity.dart
│       └── complaint_entity.dart
│
└── presentation/
    ├── providers/        # Riverpod providers
    │   ├── auth_provider.dart
    │   ├── hostel_provider.dart
    │   ├── room_provider.dart
    │   ├── resident_provider.dart
    │   └── rent_provider.dart       ← Core rent logic
    │
    ├── screens/
    │   ├── auth/         # Login, Register, Splash
    │   ├── dashboard/    # Owner, Manager, Resident, Accountant
    │   ├── hostel/       # List, Detail, Add
    │   ├── rooms/        # List, Detail, Add
    │   ├── beds/         # Grid view with status colors
    │   ├── residents/    # List, Detail, Add
    │   ├── rent/         # Dashboard, Monthly Status ⭐, Collection, History
    │   ├── search/       # Hostel search with filters
    │   ├── complaints/   # List, Add
    │   ├── notifications/
    │   ├── profile/
    │   └── settings/
    │
    └── widgets/
        ├── common/       # StatCard
        └── rent/         # RentStatusBadge
```

---

## 🗄️ Firestore Collections

| Collection | Purpose |
|------------|---------|
| `users` | User accounts with roles & permissions |
| `hostels` | Hostel profiles |
| `rooms` | Room config with pricing |
| `beds` | Individual beds with occupancy status |
| `residents` | Resident check-in records |
| `rent_records` | **Monthly rent tracking (core)** |
| `complaints` | Resident complaints |
| `notifications` | System notifications |
| `audit_logs` | Immutable change history |

### Rent Record Document (key collection)
```json
{
  "residentId": "abc123",
  "hostelId": "hos456",
  "monthKey": "2025-01",
  "month": 1,
  "year": 2025,
  "rentAmount": 8000,
  "maintenanceCharges": 500,
  "totalAmount": 8500,
  "amountPaid": 8500,
  "balanceDue": 0,
  "status": "paid",
  "dueDate": "2025-01-05",
  "paidDate": "2025-01-03",
  "paymentMethod": "upi",
  "transactionId": "TXN123456",
  "receiptNumber": "RCP-20250103-AB12CD"
}
```

---

## 🔄 Monthly Rent Workflow

```
1st of month → Generate Records (button or auto via Cloud Function)
     ↓
Records created for ALL active residents with status: pending
     ↓
Due date approaches → Local notifications sent (5 days before)
     ↓
Manager opens Monthly Rent Status screen
     ↓
Tap "Collect Rent" → Enter amount + payment method → Confirm
     ↓
Record updated: status = paid / partial
     ↓
Receipt number auto-generated
     ↓
Past due date + not paid → Auto-mark as overdue
```

---

## 📱 Screens Overview

| Screen | Role | Feature |
|--------|------|---------|
| Owner Dashboard | Owner | Stats, quick actions, hostel list |
| **Monthly Rent Status** ⭐ | Owner/Manager/Accountant | All residents rent status per month |
| Rent Dashboard | Owner/Manager/Accountant | Overdue list, collection summary |
| Rent Collection | Owner/Manager/Accountant | Mark payment, choose method |
| Rent History | All | Per-resident month-wise history |
| Bed Grid | Owner/Manager | Visual bed status map |
| Add Resident | Owner/Manager | Checks in resident, creates first rent record |
| Hostel Search | Resident | Find hostels by city/type |

---

## 📦 Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `hive_flutter` | Offline-first local DB |
| `go_router` | Navigation |
| `firebase_core/auth/firestore` | Backend |
| `firebase_messaging` | Push notifications |
| `flutter_local_notifications` | Local rent reminders |
| `connectivity_plus` | Online/offline detection |
| `intl` | Date/currency formatting |
| `uuid` | Unique ID generation |

---

## 🔧 Next Steps (Phase 2)

- [ ] Cloud Function: Auto-generate monthly rent records on 1st of each month
- [ ] Cloud Function: Auto-mark overdue records daily
- [ ] FCM push notifications (server-side)
- [ ] UPI deep link integration
- [ ] PDF receipt generation
- [ ] Analytics dashboard with fl_chart
- [ ] Visitor management with QR codes
- [ ] Inventory tracking
- [ ] Food/mess management
- [ ] Waiting list system

---

## 📝 Notes

- All `.g.dart` files are **pre-generated** — no need to run `build_runner`
- Hand-written Hive adapters (no code generation dependency)
- Uses plain `flutter_riverpod` (no `riverpod_generator`)
- `sdk: ^3.10.1` throughout
