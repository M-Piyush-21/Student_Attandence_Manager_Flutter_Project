# Student Attendance Manager — Project Documentation

---

## 1. Brief Explanation of the Assigned Case Study and Its Objective

### Case Study Overview

The assigned case study required designing and developing a Flutter-based mobile application related to **Student Attendance Manager**. Teachers require a quick digital solution for attendance tracking. The project focuses on understanding the real-world problem, analyzing user requirements, and designing an intuitive mobile interface. The application demonstrates how mobile technology can simplify everyday tasks and improve user experience through efficient design and functionality.

### Objective

The primary objectives of this case study were:

- Build a functional Flutter mobile application with multiple screens and smooth navigation between them.

- Integrate the application with a real REST API backend using **Dart Shelf** server, connected to a **MongoDB** database, demonstrating full-stack development.

- Implement core attendance management features including:
  - **Student Records Management** — Full CRUD operations for student data
  - **Attendance Marking** — Checkbox-based UI for daily attendance
  - **Date-Based Storage** — Attendance records stored per date
  - **Report Generation** — Summary and detailed attendance reports
  - **CSV Export** — Export attendance data as downloadable CSV files

- Apply Flutter best practices such as:
  - Singleton pattern for database helper
  - Form validation with error handling
  - Async/await HTTP calls with loading states
  - Standardized folder structure (models, screens, widgets, utils, database)
  - Material 3 design system with light/dark theme support

- Design a clean and user-friendly UI using Flutter's Material 3 design system.

- Demonstrate database design skills using MongoDB with two collections:
  - **students** — Student records with unique roll numbers
  - **attendance** — Date-based attendance records linked to students

### Problem Being Solved

Teachers often rely on traditional paper-based attendance registers, which are:
- Time-consuming to maintain
- Prone to errors and data loss
- Difficult to generate reports from
- Hard to track attendance trends over time

This application addresses those issues by:

- Providing a digital interface to add, edit, and delete student records
- Allowing teachers to mark daily attendance using an intuitive checkbox UI
- Storing attendance data in a MongoDB database with date-based indexing
- Generating attendance summary reports with percentage calculations
- Exporting detailed and summary reports as CSV files for offline analysis
- Displaying real-time dashboard statistics (total students, present/absent today, attendance rate)

### Scope of the Application

#### Student Management Features
- Add new students with name and unique roll number
- Edit existing student details
- Delete students (cascading deletion of related attendance records)
- View all students sorted by roll number using ListView.builder
- Form validation to prevent empty fields and duplicate roll numbers

#### Attendance Marking Features
- Checkbox-based UI for marking individual students present or absent
- Date picker to select any date for attendance marking
- Mark All Present / Mark All Absent bulk actions
- Real-time present/absent/total status chips
- Color-coded student avatars (green for present, red for absent)
- Upsert logic — update existing attendance if already marked for a date

#### Report & Export Features
- Date range selector (From date → To date) for generating reports
- Per-student attendance summary with total days, present days, absent days, and percentage
- Color-coded progress bars (green ≥75%, orange ≥50%, red <50%)
- Export Detailed Report — Day-by-day attendance for all students as CSV
- Export Summary Report — Per-student summary with attendance percentage as CSV
- Browser-based file download for CSV exports

#### Dashboard Features
- Today's date display
- Summary cards showing Total Students, Present Today, Absent Today, Attendance Rate
- Quick action buttons for Mark Attendance, Manage Students, and View Reports
- Pull-to-refresh to reload dashboard data
- Graceful error handling when server is unreachable

---

## 2. Application Design — UI Layout and Navigation Flow

### Navigation Architecture

The application uses Flutter's **MaterialPageRoute** navigation with `Navigator.push()` and `Navigator.pop()` for screen transitions.

### Screen Navigation Flow

```
HomeScreen (Dashboard)
  ├── Mark Attendance → AttendanceScreen
  ├── Manage Students → StudentListScreen
  │     └── Add/Edit Student → AlertDialog (modal)
  │     └── Delete Student → Confirmation AlertDialog
  └── View Reports → ReportScreen
        └── Export CSV → Browser Download
```

### Screen-by-Screen UI Layout

#### 1. Home Screen (Dashboard)

**Purpose:** Primary landing screen with attendance overview and quick navigation.

**UI Components:**
- **AppBar** with centered title "Attendance Manager"
- **Date Header Card** — Displays current date with calendar icon in primaryContainer color
- **Summary Cards Grid** (2×2 GridView) — Four SummaryCard widgets showing:
  - Total Students (indigo, people icon)
  - Present Today (green, check_circle icon)
  - Absent Today (red, cancel icon)
  - Attendance Rate (orange, bar_chart icon)
- **Quick Actions Section** — Three ActionButton cards:
  - Mark Attendance — navigates to AttendanceScreen
  - Manage Students — navigates to StudentListScreen
  - View Reports — navigates to ReportScreen
- **RefreshIndicator** — Pull-to-refresh reloads dashboard data
- **Error Handling** — Shows red SnackBar if server connection fails

**Data Flow:**
- On init, fetches all students and today's attendance from the REST API
- Reloads data when returning from any child screen

#### 2. Student List Screen (Manage Students)

**Purpose:** Full CRUD management of student records.

**UI Components:**
- **AppBar** with title "Manage Students" and refresh button
- **Empty State** — Shows people_outline icon with "No students added yet" message
- **Student List** — `ListView.builder` rendering `StudentTile` widgets for each student
- **StudentTile** — Card with:
  - CircleAvatar with first letter of student name
  - Student name (bold) and roll number (subtitle)
  - Edit (pencil) and Delete (trash, red) icon buttons
- **FloatingActionButton** — "+" button to add new student
- **Add/Edit Dialog** — AlertDialog with:
  - Form with TextFormField for Student Name (person icon) and Roll Number (numbers icon)
  - Validation — required fields check
  - Cancel and Add/Update buttons
  - Error SnackBar for duplicate roll numbers
- **Delete Confirmation** — AlertDialog with warning message and red Delete button

**Data Flow:**
- Fetches all students via GET `/api/students`
- Add student via POST `/api/students`
- Update student via PUT `/api/students/:id`
- Delete student via DELETE `/api/students/:id` (cascading attendance deletion)

#### 3. Attendance Screen (Mark Attendance)

**Purpose:** Checkbox-based UI for marking daily attendance.

**UI Components:**
- **AppBar** with title "Mark Attendance" and PopupMenuButton:
  - Mark All Present
  - Mark All Absent
- **Date Selector Bar** — Tappable row with calendar icon, formatted date, and dropdown arrow
  - Opens DatePicker (range: 2020 to today)
- **Status Chips Row** — Three color-coded Chip widgets:
  - Present count (green)
  - Absent count (red)
  - Total count (indigo)
- **Student Checkbox List** — `ListView.builder` with `CheckboxListTile` for each student:
  - Checkbox with green active color
  - CircleAvatar color changes based on present/absent status
  - Student name (bold) and roll number
- **Empty State** — Shows "No students registered" with guidance message
- **Save Button** — `FilledButton.icon` in bottomNavigationBar:
  - Full-width "Save Attendance" button
  - Shows CircularProgressIndicator while saving
  - Displays success SnackBar and navigates back on save

**Data Flow:**
- Loads students and existing attendance for selected date
- Pre-fills checkboxes from existing attendance records
- Saves all attendance records via POST `/api/attendance` with upsert logic

#### 4. Report Screen (Attendance Reports)

**Purpose:** Generate and export attendance reports for a date range.

**UI Components:**
- **AppBar** with title "Attendance Reports" and download PopupMenuButton:
  - Export Detailed Report (day-by-day)
  - Export Summary Report (per-student)
- **Date Range Selector Card**:
  - "From" and "To" OutlinedButton date pickers
  - Arrow icon between dates
  - "Generate Report" FilledButton with loading state
  - Validation — From date must be before To date
- **Report Results List** — `ListView.builder` with student summary cards:
  - CircleAvatar with color based on attendance percentage
  - Student name and roll number
  - Attendance percentage (large, bold, color-coded)
  - LinearProgressIndicator bar (color-coded by percentage)
  - Mini stats row: Total / Present / Absent counts
- **Empty State** — "Select a date range and generate report"
- **No Data State** — "No attendance data found for the selected date range"

**Color Coding Logic:**
- Green: ≥75% attendance
- Orange: ≥50% attendance
- Red: <50% attendance

**Data Flow:**
- Fetches summary via GET `/api/reports/summary?from=...&to=...`
- Exports detailed CSV via GET `/api/reports/detailed?from=...&to=...`
- CSV download triggered via `dart:html` Blob + AnchorElement for browser download

---

## 3. Implementation — Working Flutter Application

### Technology Stack

| Component | Technology |
|-----------|------------|
| Frontend | Flutter 3.41.4 (Dart) |
| Backend Server | Dart Shelf + shelf_router |
| Database | MongoDB 8.0.4 (local, via mongo_dart) |
| HTTP Communication | Flutter http package |
| Date Formatting | intl package |
| CSV Generation | csv package |
| File Download | dart:html (browser download) |
| UI Framework | Material 3 Design System |
| Theme | Light + Dark theme with system auto-detection |

### Project Structure

#### Frontend (Flutter)

```
student_attendance_manager/lib/
├── main.dart                          # App entry point, theme configuration
├── database/
│   └── database_helper.dart           # HTTP client — REST API calls to backend
├── models/
│   ├── student.dart                   # Student model (id, name, rollNumber)
│   └── attendance_record.dart         # AttendanceRecord model (studentId, date, isPresent)
├── screens/
│   ├── home_screen.dart               # Dashboard with summary cards & quick actions
│   ├── student_list_screen.dart       # Student CRUD with ListView.builder
│   ├── attendance_screen.dart         # Checkbox UI for marking attendance
│   └── report_screen.dart             # Date-range reports with progress bars & CSV export
├── widgets/
│   ├── student_tile.dart              # Reusable student list tile card widget
│   └── summary_card.dart             # Reusable statistics card widget
└── utils/
    └── csv_exporter.dart              # CSV generation & browser download
```

#### Backend (Dart Shelf Server)

```
student_attendance_manager/server/
├── pubspec.yaml                       # Server dependencies (shelf, shelf_router, mongo_dart)
└── bin/
    └── server.dart                    # REST API server with MongoDB connection & CORS
```

### Database Schema (MongoDB)

**Database Name:** `student_attendance`

#### Collection: `students`

| Field | Type | Description |
|-------|------|-------------|
| `_id` | ObjectId | Auto-generated MongoDB primary key |
| `name` | String | Student full name |
| `roll_number` | String | Unique roll number (indexed, unique constraint) |

#### Collection: `attendance`

| Field | Type | Description |
|-------|------|-------------|
| `_id` | ObjectId | Auto-generated MongoDB primary key |
| `student_id` | ObjectId | Reference to student document |
| `date` | String | Attendance date in `yyyy-MM-dd` format |
| `is_present` | Boolean | `true` = Present, `false` = Absent |

**Indexes:**
- `students.roll_number` — Unique index (prevents duplicate roll numbers)
- `attendance.{student_id, date}` — Compound unique index (one record per student per date)

### API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/students` | List all students sorted by roll number |
| POST | `/api/students` | Add a new student |
| PUT | `/api/students/:id` | Update student name and roll number |
| DELETE | `/api/students/:id` | Delete student and all related attendance records |
| GET | `/api/attendance/:date` | Get attendance records for a specific date |
| POST | `/api/attendance` | Save/update attendance records (upsert) |
| GET | `/api/reports/summary?from=&to=` | Get per-student attendance summary for date range |
| GET | `/api/reports/detailed?from=&to=` | Get day-by-day attendance for date range |

### Key Implementation Details

#### Singleton Database Helper Pattern
```dart
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static const String _baseUrl = 'http://localhost:8888/api';
  DatabaseHelper._init();
}
```
All screens access the database through `DatabaseHelper.instance`, ensuring a single point of API communication.

#### Attendance Upsert Logic
Attendance records use MongoDB's `upsert: true` option. When marking attendance for a date that already has records, the existing records are updated instead of creating duplicates. This is enforced by the compound unique index on `{student_id, date}`.

#### CORS Middleware
The backend server includes CORS middleware to allow the Flutter web frontend (running on a different port) to communicate with the API server:
```dart
const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
};
```

#### CSV Browser Download
Since the Flutter app runs on web, file downloads are handled using `dart:html`:
```dart
static void _downloadFile(String fileName, String content) {
  final bytes = utf8.encode(content);
  final blob = html.Blob([bytes], 'text/csv');
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();
  html.Url.revokeObjectUrl(url);
}
```

#### Error Handling
All screens implement try-catch blocks for API calls with user-friendly error messages displayed via SnackBar widgets.

---

## 4. Screenshots / Demonstration

Screenshots showing the functionality of the application:

1. **Home Screen** — Dashboard with summary cards showing Total Students, Present Today, Absent Today, and Attendance Rate with quick action buttons
2. **Student List Screen** — ListView of students with edit/delete options and FAB for adding new students
3. **Add Student Dialog** — Form with name and roll number fields with validation
4. **Attendance Screen** — Checkbox list with date picker, status chips, and Save button
5. **Attendance Screen (Marked)** — Students checked as present/absent with color-coded avatars
6. **Report Screen** — Date range selector with Generate Report button
7. **Report Results** — Per-student summary cards with progress bars and percentage
8. **CSV Export** — Downloaded CSV file opened in spreadsheet application
9. **MongoDB Data** — MongoDB Compass showing students and attendance collections

---

## 5. Documentation — Application Workflow

### Teacher Workflow — Managing Students

1. Open the application → Home Screen (Dashboard) loads.
2. Tap **Manage Students** → Student List Screen opens.
3. Tap the **+** floating action button → Add Student dialog appears.
4. Enter student **Name** and **Roll Number** → Tap **Add**.
5. Student appears in the list sorted by roll number.
6. To edit: Tap the **pencil icon** → Edit dialog with pre-filled fields → Tap **Update**.
7. To delete: Tap the **trash icon** → Confirmation dialog → Tap **Delete**.
8. Navigate back → Dashboard updates with new student count.

### Teacher Workflow — Marking Attendance

1. From the Dashboard, tap **Mark Attendance** → Attendance Screen opens.
2. Today's date is pre-selected. Tap the date bar to change date using the date picker.
3. All registered students appear in a list with checkboxes.
4. **Check** a checkbox to mark a student **Present** (green avatar).
5. **Uncheck** a checkbox to mark a student **Absent** (red avatar).
6. Use the **⋮ menu** → **Mark All Present** or **Mark All Absent** for bulk actions.
7. Status chips update in real-time showing Present, Absent, and Total counts.
8. Tap **Save Attendance** → Records are saved to MongoDB.
9. Success SnackBar appears and screen navigates back to Dashboard.
10. Dashboard summary cards update with today's attendance data.

### Teacher Workflow — Generating Reports

1. From the Dashboard, tap **View Reports** → Report Screen opens.
2. Tap **From** date button → Select start date from date picker.
3. Tap **To** date button → Select end date from date picker.
4. Tap **Generate Report** → Loading indicator appears.
5. Per-student summary cards appear with:
   - Student name and roll number
   - Attendance percentage with color coding
   - Progress bar visualization
   - Total / Present / Absent counts
6. Students with <50% attendance show red, 50-74% show orange, ≥75% show green.

### Teacher Workflow — Exporting Reports

1. After generating a report, tap the **download icon** in the AppBar.
2. Choose **Export Detailed Report** (day-by-day) or **Export Summary Report** (per-student).
3. CSV file is automatically downloaded to the browser's Downloads folder.
4. Success SnackBar confirms "Report downloaded!"
5. Open the CSV file in Excel, Google Sheets, or any spreadsheet application.

### Detailed Report CSV Format

| Roll Number | Name | Date | Status |
|-------------|------|------|--------|
| 001 | John Doe | 2026-03-10 | Present |
| 001 | John Doe | 2026-03-11 | Absent |
| 002 | Jane Smith | 2026-03-10 | Present |

### Summary Report CSV Format

| Roll Number | Name | Total Days | Present Days | Absent Days | Attendance % |
|-------------|------|------------|--------------|-------------|--------------|
| 001 | John Doe | 10 | 8 | 2 | 80.0% |
| 002 | Jane Smith | 10 | 6 | 4 | 60.0% |

---

## 6. How to Run the Application

### Prerequisites

- Flutter SDK (3.0+)
- Dart SDK (3.0+)
- MongoDB (running locally on port 27017)

### Steps

#### 1. Start MongoDB
```bash
# MongoDB should be running as a service, or start manually:
mongod --config /opt/homebrew/etc/mongod.conf
```

#### 2. Start the Backend Server
```bash
cd student_attendance_manager/server
dart pub get
dart run bin/server.dart
```
Server starts at `http://localhost:8888`

#### 3. Start the Flutter App
```bash
cd student_attendance_manager
flutter pub get
flutter run -d chrome --web-port=8080
```
App opens in Chrome at `http://localhost:8080`

---

## 7. Features Implemented

| Feature | Description | Status |
|---------|-------------|--------|
| Local MongoDB Database | Student records and attendance stored in MongoDB | ✅ |
| Checkbox UI for Attendance | CheckboxListTile with color-coded avatars | ✅ |
| Date-Based Attendance Storage | Attendance records indexed by date (yyyy-MM-dd) | ✅ |
| Export Attendance Reports | CSV export with browser download (Detailed + Summary) | ✅ |
| ListView Builder for Student Lists | Efficient scrollable lists using ListView.builder | ✅ |
| Student CRUD Operations | Add, Edit, Delete students with form validation | ✅ |
| Dashboard with Summary Cards | Real-time stats (Total, Present, Absent, Rate) | ✅ |
| Date Picker | Select any date for attendance marking | ✅ |
| Mark All Present/Absent | Bulk action via popup menu | ✅ |
| Color-Coded Reports | Green/Orange/Red based on attendance percentage | ✅ |
| Progress Bar Visualization | LinearProgressIndicator per student in reports | ✅ |
| REST API Backend | Dart Shelf server with full CRUD + report endpoints | ✅ |
| CORS Support | Cross-origin requests enabled for web frontend | ✅ |
| Dark/Light Theme | System-adaptive Material 3 theming | ✅ |
| Error Handling | Graceful SnackBar messages for all failure scenarios | ✅ |
| Unique Constraints | Unique roll numbers + one attendance record per student per date | ✅ |

---

## 8. Known Constraints

- Application runs on a local server (localhost) — not deployed to cloud
- MongoDB runs locally — requires MongoDB to be installed and running
- CSV export uses browser download (dart:html) — works on web platform only
- No authentication system — any user can access all features
- No pagination — all students loaded at once (suitable for classroom-sized data)
- Real-time sync not implemented — requires manual refresh to see changes from other clients
