# Wanderly — CSE431 Mobile Programming Labs

A Flutter travel app built up lab by lab (Labs 2–5): sign in, a traveler profile,
live destinations with favorites and an offline cache, and Travel Buddies with
live online/offline presence.

The Firebase config (`lib/firebase_options.dart`, `android/app/google-services.json`)
is not committed. To run the project, connect your own Firebase project with
`flutterfire configure`.

## Lab 5 — Security Rules

The published rules are kept in [`firestore.rules`](firestore.rules) and
[`database.rules.json`](database.rules.json).

**(a) Why is presence in Realtime Database and profiles in Firestore?**
Presence is a tiny value that changes every few seconds and must flip to offline
even when a phone loses signal, and Realtime Database has `onDisconnect()` built in,
so the server writes "offline" for us. Profiles are slow-changing records that we
want to sort and query (Travel Buddies orders them by name), which is what
Firestore's collections and documents are made for.

**(b) Which line stops traveler A from editing traveler B's profile, and what if it were missing?**
The line `request.auth.uid == userId` in the `allow create, update` rule only lets a
signed-in traveler write the document whose id is their own uid, so A's write to
`users/<B's uid>` is denied (shown in the Rules Playground). Without it, any
signed-in traveler could overwrite another traveler's name, email, phone and travel
style, for example renaming B to "Hacked".
