import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyBookingPage extends StatefulWidget {
  const MyBookingPage({super.key});

  @override
  State<MyBookingPage> createState() => _MyBookingPageState();
}

class _MyBookingPageState extends State<MyBookingPage> {
  List<Map<String, dynamic>> bookings = [];

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList("bookings") ?? [];

    setState(() {
      bookings = saved
          .map((item) => jsonDecode(item) as Map<String, dynamic>)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Booking"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: bookings.isEmpty
          ? const Center(
        child: Text(
          "No bookings yet",
          style: TextStyle(fontSize: 20),
        ),
      )
          : ListView.builder(
        itemCount: bookings.length,
        itemBuilder: (context, i) {
          final b = bookings[i];
          return Card(
            margin: const EdgeInsets.all(12),
            child: ListTile(
              title: Text(b['hotelName']),
              subtitle: Text(
                "From: ${b['enterDate']}\n"
                    "To: ${b['leaveDate']}\n"
                    "Guest: ${b['firstName']} ${b['lastName']}",
              ),
              trailing: Text("\$${b['total']}"),
            ),
          );
        },
      ),
    );
  }
}
