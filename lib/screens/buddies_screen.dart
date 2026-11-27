import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';
import '../data/last_seen.dart';

// The list comes from Firestore (users), each row's status from Realtime Database.
class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Travel Buddies')),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .orderBy('name')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Could not load buddies.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final docs = snapshot.data!.docs;
            if (docs.isEmpty) {
              return const Center(child: Text('No travelers yet'));
            }
            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) => BuddyTile(
                id: docs[index].id,
                name: docs[index].data()['name'] ?? '',
                travelStyle: docs[index].data()['travelStyle'] ?? '',
                isMe: docs[index].id == myId,
              ),
            );
          },
        ),
      ),
    );
  }
}

// One row: its own Realtime Database stream on status/<id>.
class BuddyTile extends StatelessWidget {
  const BuddyTile({
    super.key,
    required this.id,
    required this.name,
    required this.travelStyle,
    required this.isMe,
  });

  final String id;
  final String name;
  final String travelStyle;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('status/$id').onValue,
      builder: (context, snapshot) {
        final value = snapshot.data?.snapshot.value;
        final status = value is Map ? value : null; // null = no node
        final online = status?['state'] == 'online';
        final last = status?['lastSeen'];

        final String text;
        if (status == null) {
          text = 'never seen';
        } else if (online) {
          text = 'Online';
        } else {
          text = 'Last seen ${lastSeenText(last is int ? last : null)}';
        }

        return Card(
          child: ListTile(
            leading: Icon(
              Icons.circle,
              size: 14,
              color: online ? Colors.green : Colors.grey,
            ),
            title: Text(isMe ? '$name (you)' : name),
            subtitle: Text('$travelStyle · $text'),
          ),
        );
      },
    );
  }
}
