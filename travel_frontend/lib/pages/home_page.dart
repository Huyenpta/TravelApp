
import 'package:flutter/material.dart';
import '../models/place.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Place>> placesFuture;

  final Set<int> favorites = {};
  String searchText = '';

  static const Color primaryColor = Color(0xFF7655CE);

  @override
  void initState() {
    super.initState();
    placesFuture = ApiService.getAllPlace();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildHeader(),
            buildCategories(),

            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Text(
                'Popular Destinations',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Scrollable destination area
            Expanded(
              child: buildDestinations(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: buildBottomNavigation(),
    );
  }

  // Header and search box
  Widget buildHeader() {
    return SizedBox(
      height: 180,
      child: Stack(
        children: [
          Container(
            height: 155,
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF9463DF),
                  Color(0xFF6252C4),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi Guy!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Where are you going next?',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 5,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Search your destination',
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Hotels, Flights and All
  Widget buildCategories() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 5),
      child: Row(
        children: [
          buildCategory(
            'Hotels',
            Icons.hotel,
            const Color(0xFFFCE7D9),
            const Color(0xFFE9A36D),
          ),
          const SizedBox(width: 12),
          buildCategory(
            'Flights',
            Icons.flight,
            const Color(0xFFFBDDDD),
            const Color(0xFFE88787),
          ),
          const SizedBox(width: 12),
          buildCategory(
            'All',
            Icons.explore,
            const Color(0xFFD5F1EF),
            const Color(0xFF63B9B3),
          ),
        ],
      ),
    );
  }

  Widget buildCategory(
    String title,
    IconData icon,
    Color background,
    Color iconColor,
  ) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 65,
            width: double.infinity,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  // Load dynamic data from Spring Boot API
  Widget buildDestinations() {
    return FutureBuilder<List<Place>>(
      future: placesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 40,
                  color: Colors.red,
                ),
                const SizedBox(height: 10),
                const Text('Failed to load destinations'),
                TextButton(
                  onPressed: () {
                    setState(() {
                      placesFuture = ApiService.getAllPlace();
                    });
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final places = (snapshot.data ?? [])
            .where(
              (place) => place.name
                  .toLowerCase()
                  .contains(searchText.toLowerCase()),
            )
            .toList();

        if (places.isEmpty) {
          return const Center(
            child: Text('No destinations found'),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          itemCount: places.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.95,
          ),
          itemBuilder: (context, index) {
            return buildPlaceCard(places[index]);
          },
        );
      },
    );
  }

  // Destination card
  Widget buildPlaceCard(Place place) {
    final isFavorite = favorites.contains(place.id);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/${place.image}',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey.shade300,
                child: const Icon(
                  Icons.landscape,
                  size: 50,
                  color: Colors.grey,
                ),
              );
            },
          ),

          // Dark gradient for readable text
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black54,
                ],
                stops: [0.4, 1.0],
              ),
            ),
          ),

          Positioned(
            top: 5,
            right: 5,
            child: IconButton(
              onPressed: () {
                setState(() {
                  if (isFavorite) {
                    favorites.remove(place.id);
                  } else {
                    favorites.add(place.id);
                  }
                });
              },
              icon: Icon(
                isFavorite
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: Colors.redAccent,
              ),
            ),
          ),

          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 19,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      place.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Bottom navigation
  Widget buildBottomNavigation() {
    return BottomAppBar(
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFEDE7FA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.home,
                  color: primaryColor,
                ),
                SizedBox(width: 5),
                Text(
                  'HOME',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.search,
            color: Color(0xFFB8AFD2),
          ),
          const Icon(
            Icons.work_outline,
            color: Color(0xFFB8AFD2),
          ),
          const Icon(
            Icons.person_outline,
            color: Color(0xFFB8AFD2),
          ),
        ],
      ),
    );
  }
}
