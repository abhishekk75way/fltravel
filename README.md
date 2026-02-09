# Travel Expense & Trip Accounting System

The **Travel Expense & Trip Accounting System** is a mobile application designed to help individuals and groups manage **trips, itineraries, expenses, and travel budgets** efficiently. It provides clear visibility into spending, enables fair bill splitting, and simplifies reporting and settlements.

##  Features

This app provides:

- Create and manage **trips** with:
  - Dates
  - Destination
  - Participants
- Set **budget limits** per trip
- Daily itinerary planning with activity time, location, and details
- Select preferred **currency** and support currency conversion
- Add **expenses** with category, amount, and date
- Upload **receipt images** for each expense
- **Split bills** among trip participants
- Track **settlement status**
- View summaries:
  - Daily
  - Category-wise
  - Trip-wise
- Monitor **budget progress**
- Receive alerts on overspending
- **Analytics & spending trends**
- Export reports in **PDF / CSV**
- Sync itinerary with **device calendar**

## Tech Stack

- **Flutter** — UI & frontend  
- **Hive** — Local database  
- **Provider** — State management  
- **image_picker** — Receipt upload  
- **device_calendar** — Calendar sync  
- **fl_chart** — Analytics charts  
- **pdf & printing** — Report export  
- **csv** — Export data format  

## Setup & Run

### 1. Clone repository

```bash
git clone https://github.com/abhishekk75way/fltravel.git
cd fltravel
````

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Generate Hive adapters

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Run the app

```bash
flutter run
```

### 5. Build & Release 

```bash
flutter build
flutter build apk --release
```