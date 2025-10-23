import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/add_event_page.dart';
import 'firebase_options.dart';
import 'package:intl/intl.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

// Root widget of the application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Event Manager',
      // Consistent theme for the whole app
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 0, 255, 145),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const EventListPage(title: 'Events'),
    );
  }
}

// Home page widget displaying the list of events
class EventListPage extends StatefulWidget {
  const EventListPage({super.key, required this.title});
  final String title;

  @override
  State<EventListPage> createState() => _EventListPageState();
}

class _EventListPageState extends State<EventListPage> {
  // Get a reference to the 'events' collection in Firestore
  final Stream<QuerySnapshot> _eventsStream = FirebaseFirestore.instance
      .collection('events')
      .orderBy('timestamp', descending: true)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      // Use a StreamBuilder to listen for real-time updates from Firestore
      body: StreamBuilder<QuerySnapshot>(
        stream: _eventsStream,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          // Handle errors
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }

          // Show a loading indicator while waiting for data
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // If there are no events, show a message
          if (snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No events found.\nClick the "+" button to add one!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          // If we have data, display it in a ListView
          return ListView(
            children: snapshot.data!.docs.map((DocumentSnapshot document) {
              Map<String, dynamic> data =
                  document.data()! as Map<String, dynamic>;

              // Format the timestamp to a readable date and time
              DateTime eventTime = (data['timestamp'] as Timestamp).toDate();
              String formattedDate = DateFormat.yMMMd().add_jm().format(
                eventTime,
              );

              return ListTileTheme(
                textColor: Colors.white,
                iconColor: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.event_available, size: 40),
                  title: Text(
                    data['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${data['venue']}\n$formattedDate'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () {
                      // Delete the event document from Firestore
                      FirebaseFirestore.instance
                          .collection('events')
                          .doc(document.id)
                          .delete();
                    },
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to the AddEventPage
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEventPage()),
          );
        },
        tooltip: 'Add Event',
        child: const Icon(Icons.add),
      ),
    );
  }
}
