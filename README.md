# FitTrack

A health and wellness app for tracking water, workouts and weight. I built it with a teammate using Flutter and Firebase, as a third-year project for our mobile application development course.

## Features
- Email sign-up, login and password reset
- Add, edit and delete water, workout and weight records
- Dashboard with goal rings and a wellness score
- Progress charts and editable goals
- Rule-based wellness assistant that answers from your own data
- Simulated smartwatch sync
- Calorie camera prototype (simulated)

## Built with
Flutter, Dart, Firebase Authentication, Cloud Firestore, fl_chart

## Run it
The Firebase keys are not included, so you need your own free Firebase project.

1. Install Git, the Flutter SDK (Dart 3.12 or newer), Google Chrome, the Firebase CLI and the FlutterFire CLI.
2. `git clone https://github.com/ziadelmoussa/Fit-Track.git`, then `cd Fit-Track`.
3. In the Firebase console, create a project, enable Email/Password sign-in and create a Firestore database.
4. Run `firebase login`, then `flutterfire configure` to generate your own `lib/firebase_options.dart`.
5. Publish the rules in `firestore.rules`.
6. Run `flutter pub get`, then `flutter run -d chrome`.
7. Create an account, then tap **Generate Demo Data** on the Profile screen.

## Screenshots
![Login](screenshots/login.png)
![Dashboard](screenshots/dashboard.png)
![Smartwatch](screenshots/smartwatch.png)
![Profile](screenshots/profile.png)
