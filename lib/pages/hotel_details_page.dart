// lib/pages/hotel_details_page.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/material.dart';

class HotelDetailsPage extends StatefulWidget {
  final Map<String, dynamic> hotel;
  const HotelDetailsPage({required this.hotel, super.key});

  @override
  State<HotelDetailsPage> createState() => _HotelDetailsPageState();
}

class _HotelDetailsPageState extends State<HotelDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  String firstName = "";
  String lastName = "";
  String phone = "";
  String email = "";

  DateTime? enterDate;
  DateTime? leaveDate;

  int total = 0;

  /// ---- REPLACEMENT FOR INTL ---- ///
  String formatDate(DateTime d) {
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }

  String formatCurrency(num n) {
    return "\$${n.toStringAsFixed(2)}";
  }
  /// -------------------------------- ///

  @override
  void initState() {
    super.initState();
    _calculateTotal();
  }

  void _calculateTotal() {
    if (enterDate != null && leaveDate != null) {
      final nights = leaveDate!.difference(enterDate!).inDays;
      if (nights > 0) {
        total = (nights * _pricePerNight()).toInt();
      } else {
        total = 0;
      }
    } else {
      total = 0;
    }
    setState(() {});
  }

  num _pricePerNight() {
    final raw = widget.hotel['price'];
    if (raw is num) return raw;
    if (raw is String) return num.tryParse(raw) ?? 0;
    return 0;
  }

  Future<void> _pickDate(BuildContext ctx, {required bool isEnter}) async {
    final now = DateTime.now();
    final initial = isEnter
        ? (enterDate ?? now)
        : (leaveDate ?? (enterDate?.add(const Duration(days: 1)) ?? now.add(const Duration(days: 1))));

    final firstDate = isEnter ? now : (enterDate?.add(const Duration(days: 1)) ?? now);

    final picked = await showDatePicker(
      context: ctx,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      if (isEnter) {
        enterDate = picked;
        if (leaveDate != null && !leaveDate!.isAfter(enterDate!)) {
          leaveDate = null;
        }
      } else {
        leaveDate = picked;
      }
      _calculateTotal();
    });
  }
  Future<void> saveBooking(Map<String, dynamic> booking) async {
    final prefs = await SharedPreferences.getInstance();

    // Load existing list
    List<String> existing = prefs.getStringList('bookings') ?? [];

    // Add new booking as JSON string
    existing.add(jsonEncode(booking));

    // Save back to storage
    await prefs.setStringList('bookings', existing);
  }

  void _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    if (enterDate == null || leaveDate == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please choose both dates.')));
      return;
    }

    if (!leaveDate!.isAfter(enterDate!)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Leave date must be after enter date.')));
      return;
    }

    final booking = {
      'hotelName': widget.hotel['name'],
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
      'enterDate': enterDate!.toIso8601String(),
      'leaveDate': leaveDate!.toIso8601String(),
      'total': total,
    };

    // ⭐ SAVE BOOKING
    await saveBooking(booking);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Booking saved — total: ${formatCurrency(total)}')),
    );

    // Optionally go to MyBookingPage
    // Navigator.push(context, MaterialPageRoute(builder: (_) => const MyBookingPage()));
  }


  @override
  Widget build(BuildContext context) {
    final hotel = widget.hotel;
    final pricePerNight = _pricePerNight();

    final amenities = (hotel['amenities'] is List)
        ? List<String>.from(hotel['amenities'])
        : <String>[];

    final gallery = (hotel['gallery'] is List)
        ? List<String>.from(hotel['gallery'])
        : <String>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(hotel['name'] ?? 'Hotel Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              hotel['image'] ?? '',
              height: 240,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(height: 240, color: Colors.grey[300]),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            hotel['name'] ?? '',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          Row(children: [
            const Icon(Icons.star, color: Colors.amber),
            const SizedBox(width: 6),
            Text((hotel['rating'] ?? '').toString()),
            const SizedBox(width: 20),
            Text(
              "${formatCurrency(pricePerNight)} / night",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ]),

          const SizedBox(height: 20),

          // AMENITIES
          const Text('Amenities',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: amenities.map((a) => Chip(label: Text(a))).toList(),
          ),

          const SizedBox(height: 24),

          // GALLERY
          const Text('Gallery',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: gallery.length,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    gallery[i],
                    width: 160,
                    height: 130,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(width: 160, height: 130, color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          // BOOKING FORM
          const Text('Booking Details',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          Form(
            key: _formKey,
            child: Column(children: [

              // Names
              Row(children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'First Name'),
                    onChanged: (v) => firstName = v.trim(),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Last Name'),
                    onChanged: (v) => lastName = v.trim(),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
              ]),

              const SizedBox(height: 12),

              // Contact
              Row(children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Phone'),
                    keyboardType: TextInputType.phone,
                    onChanged: (v) => phone = v.trim(),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (v) => email = v.trim(),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      final re = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                      return re.hasMatch(v) ? null : 'Invalid';
                    },
                  ),
                ),
              ]),

              const SizedBox(height: 20),

              // DATE PICKERS
              Row(children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(context, isEnter: true),
                    child: InputDecorator(
                      decoration:
                      const InputDecoration(labelText: 'Enter Date'),
                      child: Text(
                        enterDate == null ? 'Select' : formatDate(enterDate!),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(context, isEnter: false),
                    child: InputDecorator(
                      decoration:
                      const InputDecoration(labelText: 'Leave Date'),
                      child: Text(
                        leaveDate == null ? 'Select' : formatDate(leaveDate!),
                      ),
                    ),
                  ),
                ),
              ]),

              const SizedBox(height: 20),

              // TOTAL
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total:',
                      style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(
                    formatCurrency(total),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitBooking,
                  child: const Text('Confirm Booking'),
                ),
              ),
            ]),
          ),

          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}