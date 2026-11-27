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
Presence changes all the time and has to switch to offline even if the phone
suddenly loses internet, and Realtime Database can do this with onDisconnect(),
which tells the server to write "offline" for us. Profiles change rarely and we
need to sort and list them (Travel Buddies orders them by name), so they fit
better as documents in a Firestore collection.

**(b) Which line stops traveler A from editing traveler B's profile, and what if it were missing?**
The line `request.auth.uid == userId` only allows a traveler to write the
document that has their own uid, so in the Rules Playground moaz updating ali's
profile was denied, while ali updating his own profile was allowed. Without this
line any signed-in traveler could change someone else's profile, for example
renaming them to "Hacked" or changing their email and phone.