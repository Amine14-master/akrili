
# Imonow Project Setup Guide

## 1. Firebase Setup
Since the `flutterfire` command failed previously, I have activated the CLI for you. You can now try configuring Firebase again.

1.  Open a terminal in `d:\transfer\imonow\imonow`.
2.  Run: `flutterfire configure --project=imonow`
    *   If it asks you to log in, run `firebase login` first.
    *   Select the platforms you want (Android, iOS, Web).

## 2. Admin Panel (React)
The admin panel is running at `http://localhost:3000`.
*   It currently uses mock data.
*   To connect it to Firebase:
    1.  Create a Firebase project.
    2.  Add a Web App to the Firebase project.
    3.  Copy the config object.
    4.  Install firebase: `npm install firebase` in `imonowadmin` folder.
    5.  Initialize firebase in the React app and replace the mock data in `App.js` with Firestore listeners.

## 3. Mobile App (Flutter)
The mobile app code is ready with the requested flows:
*   **Owner Flow**: Checks for profile, allows adding apartments.
*   **Seeker Flow**: Shows apartments, allows sending requests (Name, Phone, Persons).
*   **Data**: Currently uses a local `AppStore` with mock data.
*   To connect to Firebase:
    1.  Complete step 1 (flutterfire configure).
    2.  Add `cloud_firestore` to `pubspec.yaml`.
    3.  Update `store.dart` to fetch/save to Firestore instead of local lists.
