import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'customer_navigation_bar.dart';
import 'models/cart_model.dart';
import 'order_success_page.dart';

const Color kPrimaryColor = Color(0xFFB7916E);
const Color kBackgroundColor = Color(0xFFF6F6F6);

class PaymentPage extends StatefulWidget {
  const PaymentPage({Key? key}) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String selectedMethod = '';

  /* SIMULATED CR-04: Duplicate Payment Submission Prevention
class _PaymentPageState extends State<PaymentPage> {
  String selectedMethod = '';
  bool isSubmitting = false;
  
false = Customer can click confirm paymment.
true = Customer cannot click the button during the order is being processed.
   */

  Future<void> _createOrder() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final cartItems = CartModel.items;
    if (cartItems.isEmpty) return;

    final vendorKey = cartItems.first.vendorKey;
    final vendorName = cartItems.first.vendorName;

    double total = 0;
    final items = cartItems.map((item) {
      total += item.price * item.quantity;
      return {
        'name': item.name,
        'price': item.price,
        'quantity': item.quantity,
      };
    }).toList();

    await FirebaseDatabase.instance.ref('orders').push().set({
      'vendorId': vendorKey,
      'vendorName': vendorName,
      'customerId': user.uid,
      'paymentMethod': selectedMethod,
      'status': 'Pending',
      'totalAmount': total,
      'items': items,
      'createdAt': ServerValue.timestamp,
    });
  }

  Widget _paymentOption({required String method, required IconData icon}) {
    final isSelected = selectedMethod == method;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMethod = method;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? kPrimaryColor : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: kPrimaryColor.withOpacity(0.15),
              child: Icon(icon, color: kPrimaryColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                method,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: kPrimaryColor),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = CartModel.totalPrice;

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Payment",
          style: TextStyle(
            color: Colors.brown,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.brown),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Total Amount
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Amount',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'RM ${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: kPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'Choose Payment Method',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            _paymentOption(
              method: 'Online Banking / FPX',
              icon: Icons.account_balance,
            ),
            _paymentOption(
              method: 'Credit / Debit Card',
              icon: Icons.credit_card,
            ),
            _paymentOption(method: 'E-Wallet', icon: Icons.wallet),
            _paymentOption(method: 'Cash', icon: Icons.money),

            const Spacer(),

            /// Confirm Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: selectedMethod.isEmpty
                    ? null
                    : () async {
                        final paidTotal = CartModel.totalPrice;

                        // Copy cart items BEFORE clearing
                        final cartItems = List<CartItem>.from(CartModel.items);

                        await _createOrder();

                        CartModel.clear();

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderSuccessPage(
                              total: paidTotal,
                              cartItems: cartItems,

                              /*
                              
            SIMULATED CR-04: Duplicate Payment Submission Prevention
    onPressed: selectedMethod.isEmpty || isSubmitting
    ? null
    : () async {
        if (FirebaseAuth.instance.currentUser == null ||
            CartModel.items.isEmpty) {
          return;
        }

        setState(() {
          isSubmitting = true;
        });

        final paidTotal = CartModel.totalPrice;
        final cartItems = List<CartItem>.from(CartModel.items);

        try {
          await _createOrder();

          if (!mounted) return;

          CartModel.clear();

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => OrderSuccessPage(
                total: paidTotal,
                cartItems: cartItems,
              ),
            ),
          );
        } catch (e) {
          if (!mounted) return;

          setState(() {
            isSubmitting = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Order submission failed. Please try again.',
              ),
            ),
          );
        }
      },
                              
                              
                              
                              */
                            ),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Confirm Payment',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,

                    /*
                    SIMULATED CR-04: Duplicate Payment Submission Prevention

    child: isSubmitting
    ? const CircularProgressIndicator(
        color: Colors.white,
      )
    : const Text(
        'Confirm Payment',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
                    
                    */
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomerNavigationBar(currentIndex: 2),
    );
  }
}
