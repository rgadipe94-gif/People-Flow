# PeopleFlow

PeopleFlow is a Flutter contacts app inspired by Google Contacts. It uses Material 3, stores data locally with SQLite, supports direct calling through the device dialer, and is designed to work fully offline.

## Project Summary

- Platform: Flutter
- Storage: SQLite used for offline data management
- Architecture: local-first CRUD with Provider state management
- Core goal: build a polished, real-feeling contacts app for interview/demo submission

## Features

- Responsive Material 3 interface for phones and larger screens
- Bottom navigation with `Contacts` and `Favorites`
- Add, edit, delete, and view contacts
- Favorite and unfavorite contacts
- Contact detail screen with call and email actions
- Search by name, phone, email, company, and address
- Delete confirmation dialog
- Smooth transitions, hero avatars, and polished UI cards
- Fully offline contact management with SQLite

## Tech Stack

- Flutter 3.41.x
- Provider
- SQLite via `sqflite`
- `url_launcher`

## Folder Structure

```text
lib/
  main.dart
  src/
    app.dart
    controllers/
    data/
    models/
    repositories/
    screens/
    theme/
    widgets/
test/
screenshots/
```

## Setup

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Run the app

```bash
flutter run
```

### 3. Build the APK

```bash
flutter build apk --release
```

Release APK path:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Usage

1. Open the app on the `Contacts` tab.
2. Tap `Add contact` to create a new contact.
3. Tap any contact to open the profile page.
4. Use the star action to mark favorites.
5. Edit or delete contacts from the profile or overflow menu.
6. Tap the call button to open the native dialer.
7. All contact data is saved locally in SQLite and remains available offline.

## Deliverables

### 1. Source Code on GitHub

Push this project using:

```bash
git add .
git commit -m "Build PeopleFlow offline contacts app"
git branch -M main
git remote add origin <your-github-repo-url>
git push -u origin main
```

### 2. Documentation

This `README.md` is the project documentation and includes:

- feature list
- installation steps
- usage instructions
- storage approach
- APK location

### 3. Screenshots or Video Demo

Add screenshots inside the `screenshots/` folder using these names:

- `01-home-contacts.png`
- `02-favorites-tab.png`
- `03-add-contact-form.png`
- `04-contact-profile.png`
- `05-edit-contact.png`
- `06-delete-confirmation.png`

Recommended screenshots to capture:

1. Contacts home screen
2. Favorites tab
3. Add Contact form
4. Contact profile screen
5. Edit Contact form
6. Delete confirmation dialog

If you prefer a video demo, record a 30-60 second walkthrough showing:

1. app launch
2. add contact
3. mark favorite
4. open profile
5. edit contact
6. delete contact

### 4. APK

Submit this file:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Suggested README Screenshot Section

After you capture screenshots, add them here:

```md
## Screenshots

![Contacts Home](screenshots/01-home-contacts.png)
![Favorites Tab](screenshots/02-favorites-tab.png)
![Add Contact](screenshots/03-add-contact-form.png)
![Contact Profile](screenshots/04-contact-profile.png)
```

## Quality Checks

Run these before submission:

```bash
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

## Submission Checklist

- GitHub repository created and pushed
- README included and updated
- Screenshots or video demo added
- APK attached
- App tested on device/emulator

## Notes

- SQLite was selected to satisfy the assignment requirement for offline storage.
- The app does not depend on network access for contact management.
- The calling action uses the native device dialer for a realistic user experience.
# flutter-peopleflow-app
