import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../firestore_service.dart';

class BookingScreen extends StatefulWidget {
  final String userEmail;
  const BookingScreen({super.key, required this.userEmail});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  String _selectedPackage = 'Vesikalik Cekim';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Rezervasyon')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<String>(
              value: _selectedPackage,
              items: <String>['Vesikalik Cekim', 'Dis Cekim', 'Dugun Hikayesi'].map((String value) {
                return DropdownMenuItem<String>(value: value, child: Text(value));
              }).toList(),
              onChanged: (newValue) {
                setState(() { _selectedPackage = newValue!; });
              },
            ),
            TextField(controller: _dateController, decoration: const InputDecoration(labelText: 'Tarih (GG/AA/YYYY)')),
            TextField(controller: _timeController, decoration: const InputDecoration(labelText: 'Saat (SS:DD)')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final userId = FirebaseAuth.instance.currentUser!.uid;
                await _firestoreService.createAppointment(
                  userId: userId,
                  customerEmail: widget.userEmail,
                  date: _dateController.text,
                  time: _timeController.text,
                  packageType: _selectedPackage,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Rezervasyonu Tamamla'),
            )
          ],
        ),
      ),
    );
  }
}