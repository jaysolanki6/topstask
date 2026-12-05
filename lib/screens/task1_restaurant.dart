import 'package:flutter/material.dart';

class Restaurant {
  final String name;
  final String cuisine;
  final double rating;

  Restaurant({
    required this.name,
    required this.cuisine,
    required this.rating,
  });
}

class RestaurantListScreen extends StatelessWidget {
  final List<Restaurant> restaurants = [
    Restaurant(name: "La Pinoz", cuisine: "Pizza", rating: 4.5),
    Restaurant(name: "Honest", cuisine: "Punjabi", rating: 4.2),
    Restaurant(name: "Gajanan", cuisine: "South Indian", rating: 4.8),
  ];

  RestaurantListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Restaurants")),
      body: ListView.builder(
        itemCount: restaurants.length,
        itemBuilder: (context, index) {
          final restaurant = restaurants[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(restaurant.name),
              subtitle: Text(restaurant.cuisine),
              trailing: Text("⭐ ${restaurant.rating}"),
              onTap: () => _navigateToDetails(context, restaurant),
            ),
          );
        },
      ),
    );
  }

  void _navigateToDetails(BuildContext context, Restaurant restaurant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RestaurantDetailScreen(
          name: restaurant.name,
          rating: restaurant.rating,
        ),
      ),
    );
  }
}

class RestaurantDetailScreen extends StatelessWidget {
  final String name;
  final double rating;

  const RestaurantDetailScreen({
    super.key,
    required this.name,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Restaurant Detail")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              "Rating: ⭐ $rating",
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Go Back"),
            )
          ],
        ),
      ),
    );
  }
}
