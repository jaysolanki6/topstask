import 'package:flutter/material.dart';
import '../database_helper.dart';

class FoodOrderCRUD extends StatefulWidget {
  const FoodOrderCRUD({super.key});

  @override
  State<FoodOrderCRUD> createState() => _FoodOrderCRUDState();
}

class _FoodOrderCRUDState extends State<FoodOrderCRUD> {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final data = await DatabaseHelper.instance.getAllOrders();
      
      if (data.isEmpty) {
        await _seedSampleData();
        return;
      }

      if (mounted) {
        setState(() {
          _orders = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading orders: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _seedSampleData() async {
    await DatabaseHelper.instance.insertOrder({'item_name': 'Pizza', 'quantity': 1});
    await DatabaseHelper.instance.insertOrder({'item_name': 'Burger', 'quantity': 2});
    await DatabaseHelper.instance.insertOrder({'item_name': 'Sandwich', 'quantity': 1});
    _loadOrders();
  }

  Future<void> _handleDelete(int id) async {
    try {
      await DatabaseHelper.instance.deleteOrder(id);
      _loadOrders();
    } catch (e) {
      debugPrint("Delete failed: $e");
    }
  }

  void _showUpdateDialog(Map<String, dynamic> order) {
    final qtyController = TextEditingController(text: order['quantity'].toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Update ${order['item_name']}"),
        content: TextField(
          controller: qtyController,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: "Quantity",
            hintText: "Enter new quantity",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final newQty = int.tryParse(qtyController.text);
              if (newQty != null && newQty > 0) {
                await DatabaseHelper.instance.updateOrder({
                  'id': order['id'],
                  'item_name': order['item_name'],
                  'quantity': newQty,
                });
                if (mounted) {
                  Navigator.pop(context);
                  _loadOrders();
                }
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Management"),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_orders.isEmpty) {
      return const Center(child: Text("No orders available"));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        final order = _orders[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            title: Text(
              order['item_name'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("Quantity: ${order['quantity']}"),
            onTap: () => _showUpdateDialog(order),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => _handleDelete(order['id']),
            ),
          ),
        );
      },
    );
  }
}
