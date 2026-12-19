# Mustaf E-Learning

A responsive offline-first Flutter learning app. Accounts, courses, lessons,
enrollments, and lesson completion are stored on the current device using
SharedPreferences. No backend or network connection is required.

## Run locally

```shell
flutter pub get
flutter run
```

On first launch the app adds five sample courses and their lessons. Create an
account from the sign-in screen; the app keeps the account on the device and
restores the signed-in session on the next launch.

## Features

- Local registration, sign-in, profile editing, password changes, and sign-out.
- Browse and search courses by title, instructor, description, or category.
- Create, edit, and delete courses and lessons.
- Enroll in courses and mark lessons complete to track course progress.
- Adaptive navigation for phone and larger screens.
- User passwords are stored as salted SHA-256 digests, not plain text.

## Validation

```shell
flutter analyze
flutter test
```
