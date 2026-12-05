import 'package:flutter/material.dart';
import '../database_helper.dart';

class PlaceOrderScreen extends StatefulWidget {
  @override
  _PlaceOrderScreenState createState() => _PlaceOrderScreenState();
}

class _PlaceOrderScreenState extends State<PlaceOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();

  void _saveOrder() async {
    if (_formKey.currentState!.validate()) {
      await DatabaseHelper.instance.insertOrder({
        'item_name': _nameController.text,
        'quantity': int.parse(_qtyController.text),
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Order Placed Successfully!")));
      Navigator.pushNamed(context, '/my_orders');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Place Order")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: "Item Name"),
                validator: (val) => val == null || val.isEmpty ? "Enter item name" : null,
              ),
              TextFormField(
                controller: _qtyController,
                decoration: InputDecoration(labelText: "Quantity"),
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || int.tryParse(val) == null || int.parse(val) <= 0) {
                    return "Enter a positive integer";
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(onPressed: _saveOrder, child: Text("Save Order")),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/my_orders'),
                child: Text("View My Orders"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyOrdersScreen extends StatefulWidget {
  @override
  _MyOrdersScreenState createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshOrders();
  }

  void _refreshOrders() async {
    final data = await DatabaseHelper.instance.queryAllOrders();
    setState(() {
      _orders = data;
      _isLoading = false;
    });
  }

  void _deleteOrder(int id) async {
    await DatabaseHelper.instance.deleteOrder(id);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Order Deleted")));
    _refreshOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Orders")),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _orders.isEmpty
              ? Center(child: Text("No orders found."))
              : ListView.builder(
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    return Card(
                      child: ListTile(
                        title: Text(order['item_name']),
                        subtitle: Text("Quantity: ${order['quantity']}"),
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
