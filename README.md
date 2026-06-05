# FuelFit 🏃‍♀️🥗

A native iOS **sports nutrition & motivation coach** that builds personalized
pre/intra-workout nutrition plans and keeps athletes on track — powered by
**HealthKit** and **AI (Claude)**.

Built with SwiftUI using a clean MVVM + service-layer architecture.

---

## ✨ Features

- 🍽️ **Personalized meal plans** — pre- and intra-workout nutrition tailored to the user
- 🤖 **AI nutrition coach** — generates guidance and motivation via the Claude API
- ❤️ **HealthKit integration** — reads health & activity data to inform plans
- 🔔 **Smart notifications** — timely reminders around training
- 📊 **Dashboard** — daily nutrition & motivation at a glance
- 🗂️ **Archive** — review past plans and progress
- 💾 **Local persistence** — plans and profile stored on device

---

## 🛠️ Tech Stack

| | |
|---|---|
| **Language** | Swift |
| **UI** | SwiftUI |
| **Architecture** | MVVM + Service layer |
| **APIs** | HealthKit · Claude AI · UserNotifications |
| **Design** | Custom design system (colors, typography, components) |

---

## 🏗️ Architecture

```
FuelFit/
├── App/                  # App entry (FuelFitApp, AppState, ContentView)
├── DesignSystem/         # FuelFitColors, Typography, Components
├── Models/               # MealPlan, UserProfile, NutritionLibrary, MotivationCard
├── Services/             # HealthKitService, ClaudeService,
│                         # NotificationService, StorageService
└── Features/
    ├── Dashboard/        # DashboardView
    ├── PreIntra/         # PreIntraView + ViewModel
    └── Archive/          # ArchiveView + ViewModel
```

Clean separation: **Views** ↔ **ViewModels** ↔ **Services** ↔ **Models**.

---

## 🚀 Getting Started

1. Clone the repo
   ```bash
   git clone https://github.com/dilrubatuncez/fuelfit-ios.git
   ```
2. Open `FuelFit.xcodeproj` in Xcode (14+)
3. Build & run (`⌘R`) on an iOS 16+ simulator or device
4. Enter your Claude API key in the app's **Settings** screen (stored locally, never hardcoded)

> **Requirements:** Xcode 14+, iOS 16+, Swift 5.7+

---

## 👩‍💻 Developer

**Dilruba Tunçez** — Mobile & Web Developer
[Portfolio](https://portfolio-opal-ten-xth1rb9ylw.vercel.app) · [GitHub](https://github.com/dilrubatuncez) · [LinkedIn](https://linkedin.com/in/dilruba-tuncez-869b24200)
