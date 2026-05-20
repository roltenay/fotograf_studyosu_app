import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firestore_service.dart';
import 'auth_screen.dart';
import 'booking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final String _currentUserId = FirebaseAuth.instance.currentUser!.uid;
  final String _currentUserEmail = FirebaseAuth.instance.currentUser!.email ?? "Bilinmiyor";
  String _userRole = 'customer'; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _getUserRole();
  }

  Future<void> _getUserRole() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(_currentUserId).get();
      if (doc.exists && doc.data() != null) {
        setState(() {
          final data = doc.data() as Map<String, dynamic>;
          _userRole = data['role'] ?? 'customer';
          _isLoading = false;
        });
      } else {
        setState(() { _isLoading = false; });
      }
    } catch (e) {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: Text(_userRole == 'admin' ? 'Studio Yonetim' : 'Fotograf Studyom'),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () async {
              FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const AuthScreen()),
                  (Route<dynamic> route) => false,
                );
              }
              _firestoreService.saveLog(_currentUserId, "Kullanici cikis yapti.").catchError((_) {});
            },
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('appointments').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Henuz rezervasyon bulunamadi.'));
          }

          final List<DocumentSnapshot> allDocs = snapshot.data!.docs;
          final List<DocumentSnapshot> filteredDocs = [];

          for (var doc in allDocs) {
            final data = doc.data() as Map<String, dynamic>;
            if (_userRole == 'admin' || data['customerId'] == _currentUserId) {
              filteredDocs.add(doc);
            }
          }

          if (filteredDocs.isEmpty) return const Center(child: Text('Henuz rezervasyon bulunamadi.'));

          return ListView.builder(
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
              final doc = filteredDocs[index];
              final data = doc.data() as Map<String, dynamic>;
              final docId = doc.id;

              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text("${data['packageType']} - ${data['dateTime']}"),
                  subtitle: Text("Durum: ${data['status']} | Baski: ${data['selectedPrint']}"),
                  trailing: _userRole == 'admin' 
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => _firestoreService.updateAppointmentStatus(docId, _currentUserId, 'Onaylandi')),
                            IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => _firestoreService.updateAppointmentStatus(docId, _currentUserId, 'Reddedildi')),
                          ],
                        )
                      : IconButton(
                          icon: const Icon(Icons.print, color: Colors.blue),
                          onPressed: () => _showPrintSelectionDialog(docId),
                        ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: _userRole == 'customer' 
          ? FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => BookingScreen(userEmail: _currentUserEmail))),
            )
          : null,
    );
  }

  void _showPrintSelectionDialog(String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Baski Secimi'),
        content: const Text('Lutfen album/baski turu secin:'),
        actions: [
          TextButton(onPressed: () { _firestoreService.updatePrintSelection(docId, _currentUserId, 'Buyuk Boy Album'); Navigator.pop(context); }, child: const Text('Buyuk Boy Album')),
          TextButton(onPressed: () { _firestoreService.updatePrintSelection(docId, _currentUserId, 'Kanvas Baski'); Navigator.pop(context); }, child: const Text('Kanvas Baski')),
        ],
      ),
    );
  }
}