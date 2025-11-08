import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProductSearchApp());
}

class ProductSearchApp extends StatelessWidget {
  const ProductSearchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Search using Firestore',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ProductSearchScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ProductSearchScreen extends StatefulWidget {
  const ProductSearchScreen({super.key});

  @override
  State<ProductSearchScreen> createState() => _ProductSearchScreenState();
}

class _ProductSearchScreenState extends State<ProductSearchScreen> {
  final TextEditingController searchController = TextEditingController();
  Map<String, dynamic>? productData;
  bool isLoading = false;
  bool productNotFound = false;

  Future<void> searchProduct() async {
    final query = searchController.text.trim();

    if (query.isEmpty) return;

    setState(() {
      isLoading = true;
      productNotFound = false;
      productData = null;
    });

    try {
      // Search for product where name matches user input (case-sensitive)
      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('name', isEqualTo: query)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          productData = snapshot.docs.first.data();
        });
      } else {
        setState(() {
          productNotFound = true;
        });
      }
    } catch (e) {
      setState(() {
        productNotFound = true;
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Search using Firestore')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: 'Enter Product Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: searchProduct,
              child: const Text('Search'),
            ),
            const SizedBox(height: 24),

            // Show loading indicator
            if (isLoading) const CircularProgressIndicator(),

            // Show "Product not found" message
            if (productNotFound && !isLoading)
              const Text(
                "Product not found",
                style: TextStyle(color: Colors.red, fontSize: 16),
              ),

            // Display product details
            if (productData != null)
              Card(
                elevation: 4,
                margin: const EdgeInsets.all(8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Name: ${productData!['name']}",
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text("Quantity: ${productData!['quantity']}"),
                      Text("Price: ₹${productData!['price']}"),
                      const SizedBox(height: 8),
                      if ((productData!['quantity'] ?? 0) < 5)
                        const Text(
                          "Low Stock!",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
