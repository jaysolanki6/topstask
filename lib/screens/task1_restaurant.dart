import 'package:flutter/material.dart';

class Restaurant {
  final String name;
  final String cuisine;
  final double rating;

  Restaurant(this.name, this.cuisine, this.rating);
}

class RestaurantListScreen extends StatelessWidget {
  final List<Restaurant> restaurants = [
    Restaurant("La Pinoz", "Pizza", 4.5),
    Restaurant("Honest", "Punjabi", 4.2),
    Restaurant("Gajanan", "South Indian", 4.8),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Restaurants")),
      body: ListView.builder(
        itemCount: restaurants.length,
        itemBuilder: (context, index) {
          final res = restaurants[index];
          return Card(
            child: ListTile(
              title: Text(res.name),
              subtitle: Text(res.cuisine),
              trailing: Text("⭐ ${res.rating}"),
              onTap: () {
                // Task 1: Navigation with arguments
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RestaurantDetailScreen(
                      name: res.name,
                      rating: res.rating,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class RestaurantDetailScreen extends StatelessWidget {
  final String name;
  final double rating;

  RestaurantDetailScreen({required this.name, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Restaurant Detail")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Name: $name", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text("Rating: ⭐ $rating", style: TextStyle(fontSize: 20)),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context), // Back Navigation
              child: Text("Go Back"),
            )
          ],
        ),
      ),
    );
  }
}
