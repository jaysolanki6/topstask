import 'package:flutter/material.dart';
import '../database_helper.dart';

class FoodOrderCRUD extends StatefulWidget {
  @override
  _FoodOrderCRUDState createState() => _FoodOrderCRUDState();
}

class _FoodOrderCRUDState extends State<FoodOrderCRUD> {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshOrders();
  }

  void _refreshOrders() async {
    try {
      final data = await DatabaseHelper.instance.queryAllOrders();
      if (data.isEmpty) {
        // Insert sample records if empty (Requirement Section D)
        await DatabaseHelper.instance.insertOrder({'item_name': 'Pizza', 'quantity': 1});
        await DatabaseHelper.instance.insertOrder({'item_name': 'Burger', 'quantity': 2});
        await DatabaseHelper.instance.insertOrder({'item_name': 'Sandwich', 'quantity': 1});
        final updatedData = await DatabaseHelper.instance.queryAllOrders();
        setState(() {
          _orders = updatedData;
          _isLoading = false;
        });
      } else {
        setState(() {
          _orders = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching orders: $e");
      setState(() => _isLoading = false);
    }
  }

  void _deleteOrder(int id) async {
    await DatabaseHelper.instance.deleteOrder(id);
    _refreshOrders();
  }

  void _showUpdateDialog(Map<String, dynamic> order) {
    final _qtyController = TextEditingController(text: order['quantity'].toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Update Quantity for ${order['item_name']}"),
        content: TextField(
          controller: _qtyController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: "New Quantity"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              int? newQty = int.tryParse(_qtyController.text);
              if (newQty != null && newQty > 0) {
                await DatabaseHelper.instance.updateOrder({
                  'id': order['id'],
                  'item_name': order['item_name'],
                  'quantity': newQty,
                });
                Navigator.pop(context);
                _refreshOrders();
              }
            },
            child: Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("AI CRUD - Food Orders")),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _orders.length,
              itemBuilder: (context, index) {
                final order = _orders[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(order['item_name']),
                    subtitle: Text("Quantity: ${order['quantity']}"),
                    onTap: () => _showUpdateDialog(order),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteOrder(order['id']),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
