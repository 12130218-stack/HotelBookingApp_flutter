import 'package:flutter/material.dart';
import 'hotel_details_page.dart';
import 'booking_form_page.dart';
class HotelListPage extends StatefulWidget {
  const HotelListPage({super.key});

  @override
  State<HotelListPage> createState() => _HotelListPageState();
}

class _HotelListPageState extends State<HotelListPage> {
  String searchQuery = '';
  String? selectedCity;
  double selectedMaxPrice = 500;
  double selectedMinStars = 0;

  List<String> cities = ['Beirut', 'Tripoli', 'Sour', 'Zahle'];

  List<Map<String, dynamic>> hotels = [
    {
      'id': '1',
      'name': 'City Palace Hotel',
      'city': 'Beirut',
      'rating': 4.5,
      'price': 120.0,
      'image':
      'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1000&q=80',
      'amenities': ['WiFi', 'Gym', 'Pool'],
      'gallery': [
        'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1551776235-dde6d4829808?auto=format&fit=crop&w=800&q=80',
      ],
    },
    {
      'id': '2',
      'name': 'Rest House Tyre',
      'city': 'Sour',
      'rating': 5.0,
      'price': 250.0,
      'image':
      'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1000&q=80',
      'amenities': ['Beach', 'Spa', 'Restaurant'],
      'gallery': [
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=900&q=80',
        'https://images.unsplash.com/photo-1551907234-a498e5a15891?auto=format&fit=crop&w=900&q=80'
      ]
    },
    {
      'id': '3',
      'name': 'Grand Kadri Hotel',
      'city': 'Zahle',
      'rating': 4.3,
      'price': 170.0,
      'image':
      'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=1000&q=80',
      'amenities': ['Free Breakfast', 'Gym', 'Restaurant'],
      'gallery': [
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=900&q=80',
        'https://images.unsplash.com/photo-1551907234-a498e5a15891?auto=format&fit=crop&w=900&q=80',
      ],
    },
    {
      'id': '4',
      'name': 'Lamunia Hotel',
      'city': 'Tripoli',
      'rating': 4.6,
      'price': 150.0,
      'image':
      'https://images.unsplash.com/photo-1496417263034-38ec4f0b665a?auto=format&fit=crop&w=1000&q=80',
      'amenities': ['Beach', 'Spa', 'Restaurant'],
      'gallery': [
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=900&q=80',
        'https://images.unsplash.com/photo-1551907234-a498e5a15891?auto=format&fit=crop&w=900&q=80',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = hotels.where((h) {
      final nameMatch =
      h['name'].toLowerCase().contains(searchQuery.toLowerCase());
      final cityMatch = selectedCity == null || h['city'] == selectedCity;
      final priceMatch = h['price'] <= selectedMaxPrice;
      final starsMatch = h['rating'] >= selectedMinStars;
      return nameMatch && cityMatch && priceMatch && starsMatch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title:
        const Text("Hotels", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.book_online_outlined, size: 28),
            tooltip: "My Booking",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyBookingPage()),
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
                ],
              ),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: "Search hotels...",
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
                onChanged: (v) => setState(() => searchQuery = v),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // FILTER BUTTON
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: const Icon(Icons.filter_alt),
                  label: const Text("Filters"),
                  onPressed: openFilterPanel,
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // HOTEL LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final h = filtered[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => HotelDetailsPage(hotel: h)),
                    );
                  },
                  child: hotelCard(context, h),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // HOTEL CARD WIDGET
  Widget hotelCard(BuildContext context, Map<String, dynamic> h) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGE
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
                child: Image.network(
                  h['image'],
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              // GRADIENT
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.5),
                        Colors.transparent
                      ],
                    ),
                  ),
                ),
              ),

              // PRICE BADGE
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "\$${h['price']}",
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
              ),
            ],
          ),

          // DETAILS
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  h['name'],
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 18, color: Colors.black54),
                    const SizedBox(width: 4),
                    Text(
                      h['city'],
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 14),
                    ),
                    const Spacer(),
                    Icon(Icons.star, color: Colors.amber.shade700),
                    Text(
                      h['rating'].toString(),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // FILTER PANEL
  void openFilterPanel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModal) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Filters",
                    style:
                    TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                // CITY
                DropdownButtonFormField<String>(
                  value: selectedCity,
                  decoration: const InputDecoration(
                      labelText: "City", border: OutlineInputBorder()),
                  items: cities
                      .map((c) =>
                      DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    setModal(() => selectedCity = v);
                  },
                ),
                const SizedBox(height: 20),

                // PRICE
                Text("Max Price: \$${selectedMaxPrice.toInt()}"),
                Slider(
                  value: selectedMaxPrice,
                  min: 50,
                  max: 500,
                  onChanged: (v) {
                    setModal(() => selectedMaxPrice = v);
                  },
                ),
                const SizedBox(height: 10),

                // STARS
                Text("Minimum Stars: ${selectedMinStars.toStringAsFixed(1)}"),
                Slider(
                  value: selectedMinStars,
                  min: 0,
                  max: 5,
                  onChanged: (v) {
                    setModal(() => selectedMinStars = v);
                  },
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {});
                    },
                    child: const Text("Apply Filters",
                        style: TextStyle(fontSize: 16)),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}