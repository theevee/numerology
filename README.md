# Celestial Numerology Flutter App

A comprehensive, beautifully designed cross-platform Numerology application built with Flutter & Dart. It computes a person's complete numerological blueprint, personal cosmic cycles, Pythagorean 3×3 birth chart matrix, karmic debts & lessons, and relationship compatibility.

---

## 🌟 Key Features

### 1. Core Blueprint & Supporting Numbers
- **Life Path Number (Con số đường đời)**: Calculated from the birth date using the standard Pythagorean reduction method (preserving Master Numbers `11`, `22`, and `33`).
- **Destiny / Expression Number (Con số sứ mệnh)**: Calculated from the full birth name using the Pythagorean alphabet letter mapping.
- **Soul Urge / Heart's Desire (Con số linh hồn)**: Computed exclusively from the vowels (`A, E, I, O, U`) in the name.
- **Personality Number (Con số nhân cách)**: Computed from the consonants in the name.
- **Birthday Number (Con số ngày sinh)**: Represents innate talents directly derived from the day of birth.
- **Attitude / Sun Number (Con số thái độ)**: How a person responds to new opportunities and challenges (`Day + Month`).
- **Maturity Number (Con số trưởng thành)**: The emerging superpower in the second half of life (`Life Path + Destiny`).
- **Interactive Calculation Trail**: Tap any number to view its exact step-by-step arithmetic breakdown, archetypes, ruling element, resonant crystals, and career alignments.

### 2. Daily & Long-Term Cosmic Cycles
- **Personal Day Number**: Daily vibrational rhythm and guidance.
- **Personal Month Number**: Monthly focus and atmospheric energy.
- **Personal Year Number**: Year theme and forecast.
- **9-Year Epicycle Interactive Roadmap**: Visualizes where the user currently stands across the 9-year cycle from Year 1 (Initiation) to Year 9 (Completion & Release).

### 3. Pythagorean 3×3 Grid & Arrows of Individuality
- **3×3 Matrix**: Automatically maps birthdate digits across:
  - **Mind Plane** (Row: 3 - 6 - 9)
  - **Soul / Emotional Plane** (Row: 2 - 5 - 8)
  - **Physical Plane** (Row: 1 - 4 - 7)
- **Arrows of Strength**: Detects presence of 1-2-3 (Planning), 4-5-6 (Willpower), 7-8-9 (Activity), 1-4-7 (Practicality), 2-5-8 (Emotional Balance), 3-6-9 (Intellect), 1-5-9 (Determination), and 3-5-7 (Spirituality).
- **Arrows of Challenge**: Identifies empty planes (e.g. Empty 1-5-9 Procrastination, Empty 4-5-6 Frustration).

### 4. Compatible Business Numbers
- Ranks every number `1`–`9` by how well it supports the person, rather than assigning them a fixed business number.
- **Affinity score (0–100%)**: a weighted blend of the Pythagorean harmony between the candidate number and the person's **Life Path (50%)**, **Destiny (30%)**, and **Soul Urge (20%)**. Master Numbers are normalized onto the single-digit grid (`11→2`, `22→4`, `33→6`), and if a name number is unavailable the remaining weights are renormalized.
- **Fit tiers**: *Excellent Fit* (≥90%), *Favorable* (82–89%), *Workable* (72–81%), *Handle With Care* (<72%).
- Top 3 matches are shown as detailed cards with an affinity bar and the venture style each number runs best; the remaining six are listed compactly.
- Tapping any number opens the full enterprise reading plus the exact weighted arithmetic behind its score.
- Practical guidance on where to apply the chosen number: trading name, domain, registration number, office number, or launch date.

### 5. Karmic Analysis
- **Karmic Debts (13/4, 14/5, 16/7, 19/1)**: Identifies past-life imbalances present in the birth day or intermediate totals, accompanied by constructive spiritual remedies.
- **Karmic Lessons**: Detects digits `1` through `9` missing from the name, providing practical exercises to master those virtues.

### 6. Relationship Compatibility Matcher
- Compare two people's Life Path vibrations.
- Dynamic synergy rating (0–100%), compatibility tier (*Soulmate Synergy*, *Harmonious Flow*, *Complementary Growth*, *Dynamic & Challenging*), relationship dynamics, and tailored communication advice.

### 7. Profile Management (Local SQLite Database)
- Create, edit, switch, and delete multiple profiles (self, family, partner, friends) persisted in a local SQLite database (`numerology.db`).
- SQLite table schema: `profiles` and `app_settings` with transactional integrity.

---

## 🚀 Getting Started

### Prerequisites
- Flutter 3.38+ / Dart 3.10+
- iOS Simulator, Android Emulator, macOS Desktop, or Chrome

### Running the App
```bash
# Get dependencies
flutter pub get

# Run on available device / emulator / desktop
flutter run

# Run on macOS desktop
flutter run -d macos

# Run on Chrome
flutter run -d chrome
```

### Running Tests & Static Analysis
```bash
# Run unit & widget tests
flutter test

# Run analyzer
flutter analyze
```

---

## 📂 Project Structure

```
lib/
├── constants/
│   ├── app_theme.dart                 # Midnight celestial color palette & dark theme
│   └── numerology_interpretations.dart # Knowledge base of numbers, archetypes, and cycles
├── models/
│   └── numerology_models.dart         # Data classes for numbers, grid, reports, profiles
├── services/
│   ├── numerology_calculator.dart     # Mathematical calculation engine & algorithms
│   └── profile_storage_service.dart   # SharedPreferences persistence layer
├── views/
│   ├── home_screen.dart               # Scaffold & bottom navigation tabs
│   ├── overview_tab.dart              # Core blueprint & auxiliary numbers
│   ├── cycles_tab.dart                # Personal day/month/year & 9-year cycle
│   ├── grid_tab.dart                  # 3x3 birth chart matrix & arrows
│   ├── karmic_tab.dart                # Karmic debts & missing number lessons
│   ├── compatibility_tab.dart         # Partner comparison & relationship advice
│   ├── profile_input_dialog.dart      # Dialog to enter name and birthdate
│   └── saved_profiles_sheet.dart      # Switch and manage saved profiles
├── widgets/
│   ├── number_card.dart               # Reusable styled card with master badges
│   ├── calculation_breakdown_sheet.dart # Step-by-step arithmetic breakdown sheet
│   └── pythagorean_grid_view.dart     # 3x3 interactive grid widget
└── main.dart                          # Application entry point
```
