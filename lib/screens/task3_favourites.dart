import 'package:flutter/material.dart';

class Restaurant {
  final String name;
  final String cuisine;

  Restaurant({required this.name, required this.cuisine});
}

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  int _selectedIndex = 0;

  final List<Restaurant> _restaurants = [
    Restaurant(name: "Pizza Hut", cuisine: "Italian"),
    Restaurant(name: "Burger King", cuisine: "Fast Food"),
    Restaurant(name: "Subway", cuisine: "Healthy"),
    Restaurant(name: "Domino's", cuisine: "Pizza"),
    Restaurant(name: "Starbucks", cuisine: "Coffee"),
  ];

  final List<Restaurant> _favourites = [];

  void _toggleFavourite(Restaurant restaurant) {
    if (_favourites.contains(restaurant)) return;

    setState(() {
      _favourites.add(restaurant);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${restaurant.name} added to Favourites"),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Restaurant Browser")),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildBrowseTab(),
          _buildFavouritesTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Browse',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favourites',
          ),
        ],
      ),
    );
  }

  Widget _buildBrowseTab() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _restaurants.length,
      itemBuilder: (context, index) {
        final item = _restaurants[index];
        return GestureDetector(
          onLongPress: () => _toggleFavourite(item),
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(item.cuisine),
              trailing: const Icon(Icons.touch_app, size: 18, color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFavouritesTab() {
    if (_favourites.isEmpty) {
      return const Center(
        child: Text(
          "No favourites yet",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _favourites.length,
      itemBuilder: (context, index) {
        final item = _favourites[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.favorite, color: Colors.red),
            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item.cuisine),
          ),
        );
      },
    );
  }
}
