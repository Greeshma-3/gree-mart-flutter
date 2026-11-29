import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const GreeMartApp());
}

class GreeMartApp extends StatelessWidget {
  const GreeMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gree Mart',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// LOGIN SCREEN

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> login() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message ?? 'Login failed')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shopping_bag, color: Colors.green, size: 75),
                const SizedBox(height: 15),
                const Text(
                  'Gree Mart',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const Text('Welcome back! Login to continue'),
                const SizedBox(height: 35),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : login,
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('LOGIN'),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('New user? '),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegistrationScreen(),
                          ),
                        );
                      },
                      child: const Text('Register'),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminLoginScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text('Admin Login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// REGISTRATION SCREEN

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> register() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    if (passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text,
          );

      await credential.user?.updateDisplayName(nameController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Please login.'),
        ),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Registration failed')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.person_add, size: 65, color: Colors.green),
                const SizedBox(height: 20),
                const Text(
                  'Join Gree Mart',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password (minimum 6 characters)',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : register,
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('CREATE ACCOUNT'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// PRODUCT MODEL

class Product {
  final String id;
  final String name;
  final double price;
  final String unit;
  final String emoji;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.emoji,
  });

  factory Product.fromFirestore(String id, Map<String, dynamic> data) {
    return Product(
      id: id,
      name: (data['name'] ?? 'Unnamed product').toString(),
      price: (data['price'] as num?)?.toDouble() ?? 0,
      unit: (data['unit'] ?? '').toString(),
      emoji: (data['emoji'] ?? '🛒').toString(),
    );
  }

  String get priceLabel {
    final unitText = unit.isEmpty ? '' : ' / $unit';
    return '₹${price.toStringAsFixed(2)}$unitText';
  }
}

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});
}

// HOME SCREEN

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String get userId => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get cartCollection =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('cart');

  Future<void> addToCart(Product product) async {
    try {
      final itemRef = cartCollection.doc(product.id);

      // Store a product snapshot with its quantity. FieldValue.increment
      // makes repeated taps update the same cart document.
      await itemRef.set({
        'productId': product.id,
        'name': product.name,
        'price': product.price,
        'unit': product.unit,
        'emoji': product.emoji,
        'quantity': FieldValue.increment(1),
      }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.name} added to cart'),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not update cart: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerName =
        FirebaseAuth.instance.currentUser?.displayName ?? 'Customer';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gree Mart'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: cartCollection.snapshots(),
            builder: (context, snapshot) {
              var count = 0;
              for (final doc in snapshot.data?.docs ?? []) {
                count += (doc.data()['quantity'] as num?)?.toInt() ?? 0;
              }

              return IconButton(
                tooltip: 'Shopping cart',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                icon: Badge(
                  label: Text('$count'),
                  isLabelVisible: count > 0,
                  child: const Icon(Icons.shopping_cart),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Order history',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
              );
            },
            icon: const Icon(Icons.receipt_long),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              if (!context.mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, $customerName!',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Fresh products at your doorstep'),
            const SizedBox(height: 20),
            const Text(
              'Our Products',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .where('active', isEqualTo: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Could not load products. Check your internet and Firestore rules.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final productDocs = snapshot.data?.docs ?? [];

                  if (productDocs.isEmpty) {
                    return const Center(
                      child: Text('No products available right now.'),
                    );
                  }

                  final firestoreProducts = productDocs
                      .map((doc) => Product.fromFirestore(doc.id, doc.data()))
                      .toList();

                  return GridView.builder(
                    itemCount: firestoreProducts.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                    itemBuilder: (context, index) {
                      final product = firestoreProducts[index];

                      return Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                product.emoji,
                                style: const TextStyle(fontSize: 45),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                product.name,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(product.priceLabel),
                              const Spacer(),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => addToCart(product),
                                  child: const Text('Add to Cart'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CART SCREEN

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get cartCollection =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('cart');

  Future<void> changeQuantity(
    String documentId,
    int currentQuantity,
    int change,
  ) async {
    final newQuantity = currentQuantity + change;
    final itemRef = cartCollection.doc(documentId);

    if (newQuantity <= 0) {
      await itemRef.delete();
    } else {
      await itemRef.update({'quantity': newQuantity});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: cartCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load your cart.'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data?.docs ?? [];

          if (items.isEmpty) {
            return const Center(
              child: Text(
                'Your cart is empty!',
                style: TextStyle(fontSize: 20),
              ),
            );
          }

          double total = 0;
          for (final doc in items) {
            final data = doc.data();
            final price = (data['price'] as num?)?.toDouble() ?? 0;
            final quantity = (data['quantity'] as num?)?.toInt() ?? 0;
            total += price * quantity;
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ...items.map((doc) {
                      final data = doc.data();
                      final name = (data['name'] ?? 'Product').toString();
                      final emoji = (data['emoji'] ?? '🛒').toString();
                      final price = (data['price'] as num?)?.toDouble() ?? 0;
                      final quantity = (data['quantity'] as num?)?.toInt() ?? 0;
                      final unit = (data['unit'] ?? '').toString();

                      return Card(
                        child: ListTile(
                          leading: Text(
                            emoji,
                            style: const TextStyle(fontSize: 30),
                          ),
                          title: Text(name),
                          subtitle: Text(
                            '₹${(price * quantity).toStringAsFixed(2)}'
                            '${unit.isEmpty ? '' : ' ($unit)'}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () async {
                                  try {
                                    await changeQuantity(doc.id, quantity, -1);
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Update failed: $e'),
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.remove),
                              ),
                              Text('$quantity'),
                              IconButton(
                                onPressed: () async {
                                  try {
                                    await changeQuantity(doc.id, quantity, 1);
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Update failed: $e'),
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    Text(
                      'Total: ₹${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        );
                      },
                      child: const Text('Proceed to Checkout'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// CHECKOUT SCREEN
// Replace this placeholder with your shop's real UPI ID before accepting orders.
const String merchantUpiId = 'YOUR_UPI_ID@bank';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final upiReferenceController = TextEditingController();

  String paymentMethod = 'COD';
  bool isSubmitting = false;

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get cartCollection =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('cart');

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    upiReferenceController.dispose();
    super.dispose();
  }

  Future<void> placeOrder() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all delivery details.')),
      );
      return;
    }

    final phone = phoneController.text.trim();
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 10-digit mobile number.')),
      );
      return;
    }

    if (paymentMethod == 'UPI' && upiReferenceController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter the UPI transaction reference number.'),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      // Read the latest cart at checkout rather than trusting an old screen.
      final cartSnapshot = await cartCollection.get();

      if (cartSnapshot.docs.isEmpty) {
        throw Exception('Your cart is empty.');
      }

      final orderItems = <Map<String, dynamic>>[];
      double total = 0;

      for (final doc in cartSnapshot.docs) {
        final data = doc.data();
        final quantity = (data['quantity'] as num?)?.toInt() ?? 0;
        final price = (data['price'] as num?)?.toDouble() ?? 0;

        if (quantity <= 0 || price < 0) {
          throw Exception('Invalid cart item. Please update your cart.');
        }

        orderItems.add({
          'productId': data['productId'] ?? doc.id,
          'name': data['name'] ?? 'Product',
          'price': price,
          'unit': data['unit'] ?? '',
          'emoji': data['emoji'] ?? '🛒',
          'quantity': quantity,
        });
        total += price * quantity;
      }

      final orderRef = FirebaseFirestore.instance.collection('orders').doc();

      final batch = FirebaseFirestore.instance.batch();

      batch.set(orderRef, {
        'userId': userId,
        'customerName': nameController.text.trim(),
        'phone': phone,
        'deliveryAddress': addressController.text.trim(),
        'items': orderItems,
        'total': total,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentMethod == 'COD'
            ? 'pending'
            : 'verification_pending',
        'upiReference': paymentMethod == 'UPI'
            ? upiReferenceController.text.trim()
            : null,
        'orderStatus': 'placed',
        'createdAt': FieldValue.serverTimestamp(),
      });

      for (final doc in cartSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(
            orderId: orderRef.id,
            total: total,
            paymentMethod: paymentMethod,
            items: orderItems,
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not place order: $e')));
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Delivery details',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Customer name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: const InputDecoration(
                labelText: '10-digit mobile number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: addressController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Full delivery address',
                hintText: 'House number, street, area, city, PIN code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Payment method',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            RadioListTile<String>(
              title: const Text('Cash on Delivery'),
              value: 'COD',
              groupValue: paymentMethod,
              onChanged: isSubmitting
                  ? null
                  : (value) => setState(() => paymentMethod = value!),
            ),
            RadioListTile<String>(
              title: const Text('UPI (Google Pay / PhonePe / Paytm)'),
              value: 'UPI',
              groupValue: paymentMethod,
              onChanged: isSubmitting
                  ? null
                  : (value) => setState(() => paymentMethod = value!),
            ),
            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: cartCollection.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text('Could not load order summary.');
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final cartDocs = snapshot.data?.docs ?? [];

                if (cartDocs.isEmpty) {
                  return const Text('Your cart is empty.');
                }

                double checkoutTotal = 0;
                final summaryRows = <Widget>[];

                for (final doc in cartDocs) {
                  final data = doc.data();
                  final name = (data['name'] ?? 'Product').toString();
                  final unit = (data['unit'] ?? '').toString();
                  final price = (data['price'] as num?)?.toDouble() ?? 0;
                  final quantity = (data['quantity'] as num?)?.toInt() ?? 0;
                  final lineTotal = price * quantity;
                  checkoutTotal += lineTotal;

                  summaryRows.add(
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '$quantity × ₹${price.toStringAsFixed(2)}'
                                  '${unit.isEmpty ? '' : ' / $unit'}',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${lineTotal.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...summaryRows,
                        const Divider(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total payable',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '₹${checkoutTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (paymentMethod == 'UPI') ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pay to this UPI ID',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        merchantUpiId,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Pay the exact order amount using your UPI app. '
                        'After payment, enter the UPI transaction reference '
                        'number (UTR) below. Your payment will be manually verified.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: upiReferenceController,
                decoration: const InputDecoration(
                  labelText: 'UPI transaction reference / UTR',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : placeOrder,
                child: isSubmitting
                    ? const CircularProgressIndicator()
                    : const Text('Place Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ORDER HISTORY SCREEN

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  String formatOrderDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate().toLocal();
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');
      return '$day/$month/$year at $hour:$minute';
    }
    return 'Date pending';
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'processing':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter by the signed-in customer. We sort locally below so this
    // query does not require a Firestore composite index.
    final ordersQuery = FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ordersQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Could not load orders. Firestore error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = [...(snapshot.data?.docs ?? [])];

          // Sort newest first in the app instead of using Firestore orderBy.
          orders.sort((a, b) {
            final aTime = a.data()['createdAt'];
            final bTime = b.data()['createdAt'];

            final aDate = aTime is Timestamp
                ? aTime
                : Timestamp.fromMillisecondsSinceEpoch(0);
            final bDate = bTime is Timestamp
                ? bTime
                : Timestamp.fromMillisecondsSinceEpoch(0);

            return bDate.compareTo(aDate);
          });

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                'You have not placed any orders yet.',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final orderDoc = orders[index];
              final order = orderDoc.data();
              final items = (order['items'] as List<dynamic>? ?? []);
              final total = (order['total'] as num?)?.toDouble() ?? 0;
              final orderStatus = (order['orderStatus'] ?? 'placed').toString();
              final paymentMethod = (order['paymentMethod'] ?? 'Unknown')
                  .toString();
              final paymentStatus = (order['paymentStatus'] ?? 'pending')
                  .toString();

              final itemSummary = items
                  .map((rawItem) {
                    final item = Map<String, dynamic>.from(rawItem as Map);
                    final itemName = (item['name'] ?? 'Product').toString();
                    final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
                    return '$itemName × $quantity';
                  })
                  .join(', ');

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.green,
                  ),
                  title: Text(
                    'Order #${orderDoc.id.substring(0, 8).toUpperCase()}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '₹${total.toStringAsFixed(2)} • '
                    '${formatOrderDate(order['createdAt'])}',
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            label: Text(orderStatus.toUpperCase()),
                            backgroundColor: statusColor(orderStatus)
                                .withValues(alpha: 0.12),
                            labelStyle: TextStyle(
                              color: statusColor(orderStatus),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Chip(label: Text('Payment: $paymentStatus')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Items: $itemSummary'),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Payment method: $paymentMethod'),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Delivery address: '
                        '${order['deliveryAddress'] ?? 'Not available'}',
                      ),
                    ),
                    if (order['upiReference'] != null &&
                        order['upiReference'].toString().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('UPI reference: ${order['upiReference']}'),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ADMIN LOGIN SCREEN

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> adminLogin() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter admin email and password.')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final uid = credential.user!.uid;
      final profile = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!profile.exists || profile.data()?['role'] != 'admin') {
        await FirebaseAuth.instance.signOut();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Access denied. This account is not an admin.'),
          ),
        );
        return;
      }

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Admin login failed.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not verify admin access: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Login'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.admin_panel_settings,
                size: 72,
                color: Colors.green,
              ),
              const SizedBox(height: 20),
              const Text(
                'Gree Mart Admin',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Admin email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : adminLogin,
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text('ADMIN LOGIN'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ADMIN DASHBOARD

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  // Status options match the NextENT assignment.
  static const List<String> orderStatuses = [
    'placed',
    'processing',
    'delivered',
  ];

  String formatDate(dynamic value) {
    if (value is! Timestamp) return 'Date pending';
    final date = value.toDate().toLocal();
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} ${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> updateStatus(
    BuildContext context,
    String orderId,
    String status,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).update(
        {'orderStatus': status},
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order status updated to $status.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not update order: $e')));
      }
    }
  }

  Future<void> updatePaymentStatus(
    BuildContext context,
    String orderId,
    String status,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).update(
        {'paymentStatus': status},
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment status updated to $status.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not update payment: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersQuery = FirebaseFirestore.instance
        .collection('orders')
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ordersQuery,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Could not load orders: ${snapshot.error}'),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = [...(snapshot.data?.docs ?? [])];
          orders.sort((a, b) {
            final aTime = a.data()['createdAt'];
            final bTime = b.data()['createdAt'];
            final aDate = aTime is Timestamp
                ? aTime
                : Timestamp.fromMillisecondsSinceEpoch(0);
            final bDate = bTime is Timestamp
                ? bTime
                : Timestamp.fromMillisecondsSinceEpoch(0);
            return bDate.compareTo(aDate);
          });

          if (orders.isEmpty) {
            return const Center(child: Text('No customer orders yet.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final doc = orders[index];
              final data = doc.data();
              final total = (data['total'] as num?)?.toDouble() ?? 0;
              final status = (data['orderStatus'] ?? 'placed').toString();
              final paymentStatus = (data['paymentStatus'] ?? 'pending')
                  .toString();
              final items = (data['items'] as List<dynamic>? ?? [])
                  .map((raw) {
                    final item = Map<String, dynamic>.from(raw as Map);
                    return '${item['name'] ?? 'Product'} × '
                        '${item['quantity'] ?? 0}';
                  })
                  .join(', ');

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: ExpansionTile(
                  title: Text(
                    '${data['customerName'] ?? 'Customer'} • '
                    '₹${total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Order ${doc.id.substring(0, 8).toUpperCase()} • '
                    '${formatDate(data['createdAt'])}',
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Phone: ${data['phone'] ?? '-'}'),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Address: ${data['deliveryAddress'] ?? '-'}'),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Items: $items'),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Payment method: ${data['paymentMethod'] ?? '-'}',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Update order status',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DropdownButton<String>(
                      isExpanded: true,
                      value: orderStatuses.contains(status) ? status : 'placed',
                      items: orderStatuses
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value.toUpperCase()),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          updateStatus(context, doc.id, value);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Update payment status',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DropdownButton<String>(
                      isExpanded: true,
                      value:
                          const [
                            'pending',
                            'verification_pending',
                            'paid',
                            'failed',
                          ].contains(paymentStatus)
                          ? paymentStatus
                          : 'pending',
                      items: const [
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text('PENDING'),
                        ),
                        DropdownMenuItem(
                          value: 'verification_pending',
                          child: Text('VERIFICATION PENDING'),
                        ),
                        DropdownMenuItem(value: 'paid', child: Text('PAID')),
                        DropdownMenuItem(
                          value: 'failed',
                          child: Text('FAILED'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          updatePaymentStatus(context, doc.id, value);
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ORDER SUCCESS SCREEN

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final double total;
  final String paymentMethod;
  final List<Map<String, dynamic>> items;

  const OrderSuccessScreen({
    super.key,
    required this.orderId,
    required this.total,
    required this.paymentMethod,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final paymentMessage = paymentMethod == 'UPI'
        ? 'UPI demo payment submitted. Payment verification is pending.'
        : 'Cash on Delivery';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Order Confirmation'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const CircleAvatar(
                radius: 48,
                backgroundColor: Color(0xFFE8F5E9),
                child: Icon(Icons.check_circle, size: 76, color: Colors.green),
              ),
              const SizedBox(height: 20),
              const Text(
                'Order placed successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Thank you for shopping with Gree Mart.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 26),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order details',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Order ID',
                        style: TextStyle(color: Colors.black54),
                      ),
                      SelectableText(
                        orderId,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Divider(height: 24),
                      ...items.map((item) {
                        final name = (item['name'] ?? 'Product').toString();
                        final quantity =
                            (item['quantity'] as num?)?.toInt() ?? 0;
                        final price = (item['price'] as num?)?.toDouble() ?? 0;
                        final lineTotal = quantity * price;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(child: Text('$name × $quantity')),
                              Text('₹${lineTotal.toStringAsFixed(2)}'),
                            ],
                          ),
                        );
                      }),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total amount',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '₹${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Payment method',
                        style: TextStyle(color: Colors.black54),
                      ),
                      Text(
                        paymentMethod == 'UPI'
                            ? 'UPI (Demo)'
                            : 'Cash on Delivery',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        paymentMessage,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OrderHistoryScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('View My Orders'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('Continue Shopping'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
