# Tabibak (طبيبك)

A Flutter app for booking clinic appointments and sending remote medical consultations, designed for clinics in Gaza. The interface is in Arabic. It is not for emergencies and does not give a diagnosis.

## Features

- **Patients** browse clinics, doctors and free time slots, book appointments, and send text consultations with files
- **Doctors** review consultations, reply, and follow their schedule
- **Clinic administrators** activate doctors and manage slots and bookings
- An AI assistant with server-side rules
- Filters for clinics and doctors available today
- An offline banner and offline data support for weak internet

## Built with

Flutter, Riverpod and go_router for the app. Firebase Auth, Firestore, Storage and Cloud Functions (TypeScript) for the backend, with security rules.

## Status

The app runs on the local Firebase Emulator Suite with demo data. It has not been released, and full end-to-end testing on a device is still to be done.

## Run and test

```
cd functions
npm install
npm run serve      # starts the Firebase emulators
npm run seed       # in a second terminal, adds demo data
```

Then, from the project root:

```
flutter run
flutter test
```

The AI assistant needs an `ANTHROPIC_API_KEY` in `functions/.secret.local`. Never commit that file.
