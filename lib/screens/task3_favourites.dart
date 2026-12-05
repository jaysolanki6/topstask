import 'package:flutter/material.dart';

class Restaurant {
  final String name;
  final String cuisine;
  Restaurant(this.name, this.cuisine);
}

class FavouritesScreen extends StatefulWidget {
  @override
  _FavouritesScreenState createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  int _selectedIndex = 0;
  final List<Restaurant> _allRestaurants = [
    Restaurant("Pizza Hut", "Italian"),
    Restaurant("Burger King", "Fast Food"),
    Restaurant("Subway", "Healthy"),
    Restaurant("Domino's", "Pizza"),
    Restaurant("Starbucks", "Coffee"),
  ];
  final List<Restaurant> _favouriteRestaurants = [];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> _pages = [
      _buildRestaurantList(),
      _buildFavouritesList(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text("Restaurant Browser")),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Restaurants'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favourites'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildRestaurantList() {
    return ListView.builder(
      itemCount: _allRestaurants.length,
      itemBuilder: (context, index) {
        final res = _allRestaurants[index];
        return GestureDetector(
          onLongPress: () {
            setState(() {
              if (!_favouriteRestaurants.contains(res)) {
                _favouriteRestaurants.add(res);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${res.name} added to Favourites!")),
                );
              }
            });
          },
          child: Card(
            margin: EdgeInsets.all(8),
            child: ListTile(
              title: Text(res.name),
              subtitle: Text(res.cuisine),
              trailing: Icon(Icons.touch_app, size: 16, color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFavouritesList() {
    if (_favouriteRestaurants.isEmpty) {
      return Center(child: Text("No favourites yet", style: TextStyle(fontSize: 18)));
    }
    return ListView.builder(
      itemCount: _favouriteRestaurants.length,
      itemBuilder: (context, index) {
        final res = _favouriteRestaurants[index];
        return Card(
          margin: EdgeInsets.all(8),
          child: ListTile(
            title: Text(res.name),
            subtitle: Text(res.cuisine),
            leading: Icon(Icons.favorite, color: Colors.red),
          ),
        );
      },
    );
  }
}
