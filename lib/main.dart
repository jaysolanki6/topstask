import 'package:flutter/material.dart';
import 'screens/task1_restaurant.dart';
import 'screens/task2_address_form.dart';
import 'screens/task3_favourites.dart';
import 'screens/task4_orders.dart';
import 'screens/section_c_capstone.dart';
import 'screens/section_d_ai.dart';

void main() {
  runApp(const FoodAppAssessment());
}

class FoodAppAssessment extends StatelessWidget {
  const FoodAppAssessment({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'topstask11',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
        useMaterial3: true,
      ),
      // Named Routes
      initialRoute: '/',
      routes: {
        '/': (context) => const MainDashboard(),
        '/task1': (context) => RestaurantListScreen(),
        '/task2': (context) => AddressFormScreen(),
        '/task3': (context) => FavouritesScreen(),
        '/task4': (context) => PlaceOrderScreen(),
        '/my_orders': (context) => MyOrdersScreen(),
        '/section_c': (context) => FoodCapstoneScreen(),
        '/food_detail': (context) => FoodDetailScreen(),
        '/section_d': (context) => FoodOrderCRUD(),
      },
    );
  }
}

class MainDashboard extends StatelessWidget {
  const MainDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("M6-A1 Assessment Dashboard"),
        centerTitle: true,
        backgroundColor: Colors.orangeAccent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader("Section B: Practical Tasks"),
          _buildMenuButton(context, "Task 1: Restaurant Navigation", '/task1', Icons.restaurant),
          _buildMenuButton(context, "Task 2: Delivery Address Form", '/task2', Icons.location_on),
          _buildMenuButton(context, "Task 3: Favourites Browser", '/task3', Icons.favorite),
          _buildMenuButton(context, "Task 4: SQLite Orders", '/task4', Icons.shopping_cart),
          
          const Divider(height: 40),
          _buildSectionHeader("Section C: Mini Capstone"),
          _buildMenuButton(context, "Offline Food Bookmarks", '/section_c', Icons.bookmark),
          
          const Divider(height: 40),
          _buildSectionHeader("Section D: AI Augmented"),
          _buildMenuButton(context, "AI CRUD Project", '/section_d', Icons.psychology),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange)),
    );
  }

  Widget _buildMenuButton(BuildContext context, String title, String route, IconData icon) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.pushNamed(context, route),
      ),
    );
  }
}
