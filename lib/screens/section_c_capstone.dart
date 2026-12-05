import 'package:flutter/material.dart';
import '../database_helper.dart';

class FoodItem {
  final String name;
  final double price;
  final String description;
  FoodItem(this.name, this.price, this.description);
}

class FoodCapstoneScreen extends StatefulWidget {
  @override
  _FoodCapstoneScreenState createState() => _FoodCapstoneScreenState();
}

class _FoodCapstoneScreenState extends State<FoodCapstoneScreen> {
  int _selectedIndex = 0;

  final List<FoodItem> _foodItems = [
    FoodItem("Dhokla", 50.0, "Soft and fluffy steamed snack from Gujarat."),
    FoodItem("Thepla", 40.0, "Spiced flatbread made with fenugreek leaves."),
    FoodItem("Khandvi", 60.0, "Yellow rolls made from gram flour and yogurt."),
    FoodItem("Undhiyu", 120.0, "Mixed vegetable dish, a winter specialty."),
    FoodItem("Jalebi Fafda", 100.0, "The classic Sunday morning breakfast."),
    FoodItem("Locho", 45.0, "Surti special steamed snack with spicy chutney."),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Food Bookmarks")),
      body: _selectedIndex == 0 ? _buildBrowseTab() : SavedBookmarksTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Browse"),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: "Saved"),
        ],
      ),
    );
  }

  Widget _buildBrowseTab() {
    return ListView.builder(
      itemCount: _foodItems.length,
      itemBuilder: (context, index) {
        final item = _foodItems[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: ListTile(
            title: Text(item.name),
            subtitle: Text("₹${item.price}"),
            onTap: () {
              Navigator.pushNamed(context, '/food_detail', arguments: item);
            },
          ),
        );
      },
    );
  }
}

class FoodDetailScreen extends StatefulWidget {
  @override
  _FoodDetailScreenState createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  bool _isBookmarked = false;

  void _checkBookmark(String name) async {
    bool bookmarked = await DatabaseHelper.instance.isBookmarked(name);
    if (mounted) setState(() => _isBookmarked = bookmarked);
  }

  void _toggleBookmark(FoodItem item) async {
    if (_isBookmarked) {
      await DatabaseHelper.instance.deleteBookmarkByName(item.name);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Removed from Bookmarks")));
    } else {
      await DatabaseHelper.instance.insertBookmark({
        'name': item.name,
        'price': item.price,
        'description': item.description,
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Added to Bookmarks")));
    }
    _checkBookmark(item.name);
  }

  @override
  Widget build(BuildContext context) {
    final FoodItem item = ModalRoute.of(context)!.settings.arguments as FoodItem;
    _checkBookmark(item.name);

    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.name, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text("Price: ₹${item.price}", style: TextStyle(fontSize: 20, color: Colors.green)),
            SizedBox(height: 20),
            Text(item.description, style: TextStyle(fontSize: 18)),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _toggleBookmark(item),
                icon: Icon(_isBookmarked ? Icons.bookmark_remove : Icons.bookmark_add),
                label: Text(_isBookmarked ? "Remove Bookmark" : "Bookmark Item"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isBookmarked ? Colors.redAccent : Colors.blueAccent,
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
  @override
  _SavedBookmarksTabState createState() => _SavedBookmarksTabState();
}

class _SavedBookmarksTabState extends State<SavedBookmarksTab> {
  List<Map<String, dynamic>> _bookmarks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBookmarks();
  }

  void _fetchBookmarks() async {
    final data = await DatabaseHelper.instance.queryAllBookmarks();
    if (mounted) {
      setState(() {
        _bookmarks = data;
        _isLoading = false;
      });
    }
  }

  void _deleteBookmark(String name) async {
    await DatabaseHelper.instance.deleteBookmarkByName(name);
    _fetchBookmarks();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Center(child: CircularProgressIndicator());
    if (_bookmarks.isEmpty) return Center(child: Text("No bookmarks saved yet"));

    return ListView.builder(
      itemCount: _bookmarks.length,
      itemBuilder: (context, index) {
        final b = _bookmarks[index];
        return Card(
          child: ListTile(
            title: Text(b['name']),
            subtitle: Text("₹${b['price']}"),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteBookmark(b['name']),
            ),
          ),
        );
      },
    );
  }
}
