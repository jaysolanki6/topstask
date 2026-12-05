import 'package:flutter/material.dart';
import '../database_helper.dart';

class FoodItem {
  final String name;
  final double price;
  final String description;

  FoodItem({
    required this.name,
    required this.price,
    required this.description,
  });
}

class FoodCapstoneScreen extends StatefulWidget {
  const FoodCapstoneScreen({super.key});

  @override
  State<FoodCapstoneScreen> createState() => _FoodCapstoneScreenState();
}

class _FoodCapstoneScreenState extends State<FoodCapstoneScreen> {
  int _selectedIndex = 0;

  final List<FoodItem> _foodItems = [
    FoodItem(name: "Dhokla", price: 50.0, description: "Soft and fluffy steamed snack from Gujarat."),
    FoodItem(name: "Thepla", price: 40.0, description: "Spiced flatbread made with fenugreek leaves."),
    FoodItem(name: "Khandvi", price: 60.0, description: "Yellow rolls made from gram flour and yogurt."),
    FoodItem(name: "Undhiyu", price: 120.0, description: "Mixed vegetable dish, a winter specialty."),
    FoodItem(name: "Jalebi Fafda", price: 100.0, description: "The classic Sunday morning breakfast."),
    FoodItem(name: "Locho", price: 45.0, description: "Surti special steamed snack with spicy chutney."),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Food Bookmarks"),
        centerTitle: true,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildBrowseTab(),
          const SavedBookmarksTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: "Browse"),
          BottomNavigationBarItem(icon: Icon(Icons.bookmarks), label: "Saved"),
        ],
      ),
    );
  }

  Widget _buildBrowseTab() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _foodItems.length,
      itemBuilder: (context, index) {
        final item = _foodItems[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("₹${item.price}"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => Navigator.pushNamed(context, '/food_detail', arguments: item),
          ),
        );
      },
    );
  }
}

class FoodDetailScreen extends StatefulWidget {
  const FoodDetailScreen({super.key});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  bool _isBookmarked = false;

  Future<void> _checkBookmarkStatus(String name) async {
    final status = await DatabaseHelper.instance.isBookmarked(name);
    if (mounted) {
      setState(() => _isBookmarked = status);
    }
  }

  Future<void> _handleBookmarkToggle(FoodItem item) async {
    if (_isBookmarked) {
      await DatabaseHelper.instance.deleteBookmarkByName(item.name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Removed from bookmarks")),
        );
      }
    } else {
      await DatabaseHelper.instance.insertBookmark({
        'name': item.name,
        'price': item.price,
        'description': item.description,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Added to bookmarks")),
        );
      }
    }
    _checkBookmarkStatus(item.name);
  }

  @override
  Widget build(BuildContext context) {
    final item = ModalRoute.of(context)!.settings.arguments as FoodItem;
    _checkBookmarkStatus(item.name);

    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.name,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "₹${item.price}",
              style: const TextStyle(fontSize: 20, color: Colors.green, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            const Text(
              "Description",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              item.description,
              style: const TextStyle(fontSize: 18, height: 1.4),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => _handleBookmarkToggle(item),
                icon: Icon(_isBookmarked ? Icons.bookmark_remove : Icons.bookmark_add),
                label: Text(_isBookmarked ? "Remove Bookmark" : "Bookmark Item"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isBookmarked ? Colors.red.shade400 : Colors.orange.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class SavedBookmarksTab extends StatefulWidget {
  const SavedBookmarksTab({super.key});

  @override
  State<SavedBookmarksTab> createState() => _SavedBookmarksTabState();
}

class _SavedBookmarksTabState extends State<SavedBookmarksTab> {
  List<Map<String, dynamic>> _bookmarks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final data = await DatabaseHelper.instance.getAllBookmarks();
    if (mounted) {
      setState(() {
        _bookmarks = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleDelete(String name) async {
    await DatabaseHelper.instance.deleteBookmarkByName(name);
    _loadBookmarks();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_bookmarks.isEmpty) {
      return const Center(
        child: Text(
          "No bookmarks saved yet",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _bookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = _bookmarks[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            title: Text(
              bookmark['name'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("₹${bookmark['price']}"),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => _handleDelete(bookmark['name']),
            ),
          ),
        );
      },
    );
  }
}
