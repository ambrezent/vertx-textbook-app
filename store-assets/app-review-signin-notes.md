# App Review Sign-In Information

Paste this into **App Store Connect → App Information → App Review Information** so Apple's reviewers can log in and test the app.

## Sign-in Required
Yes — the app requires a user account to access textbook content.

## Demo Account Credentials
Username / Email: `<REPLACE_WITH_TEST_EMAIL>`
Password: `<REPLACE_WITH_TEST_PASSWORD>`

> Create a dedicated review account ahead of submission. Do not use a real user's credentials. Make sure the account has at least one enrolled class and one available textbook so reviewers can exercise the main flows.

## Sign-in Instructions
1. Launch the app.
2. On the sign-in screen, tap **Sign in with email** (or use the Google / Facebook buttons if the reviewer prefers — a social login is not required).
3. Enter the demo account credentials above.
4. Once signed in, the home screen shows the student's enrolled classes and textbooks.

## Notes for the Reviewer
- The demo account has sample enrollments and at least one textbook available for reading.
- Push notifications require the user to grant permission on first launch; this is expected behavior.
- In-app purchases: none in this build.
- Third-party services used: Google Sign-In, Facebook Login, Firebase Messaging, Firestore, YouTube video embed.

## Contact
Primary contact: `<REPLACE_WITH_NAME>`
Email: `<REPLACE_WITH_SUPPORT_EMAIL>`
Phone: `<REPLACE_WITH_PHONE>`

## Notes for This Build (1.0.0 build 5)
- Only change vs. previous build: the app icon has been updated to the new brand icon (blue gradient with white X).
- No changes to functionality, authentication, or content access.
