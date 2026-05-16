import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BkashPaymentDialog extends StatefulWidget {
  final double amount;
  final String bookingType;
  final Map<String, dynamic> bookingData;
  final String tableName;
  
  const BkashPaymentDialog({
    super.key,
    required this.amount,
    required this.bookingType,
    required this.bookingData,
    required this.tableName,
  });

  @override
  State<BkashPaymentDialog> createState() => _BkashPaymentDialogState();
}

class _BkashPaymentDialogState extends State<BkashPaymentDialog> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> processPayment() async {
    if (_phoneController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => isLoading = true);
    
    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));
    
    final user = Supabase.instance.client.auth.currentUser;
    final transactionId = 'BKS-${DateTime.now().millisecondsSinceEpoch}';
    
    final bookingDataWithPayment = {
      ...widget.bookingData,
      'user_id': user?.id,
      'transaction_id': transactionId,
      'payment_status': 'completed',
      'status': 'pending',
      'booking_date': DateTime.now().toIso8601String(),
    };
    
    await Supabase.instance.client
        .from(widget.tableName)
        .insert(bookingDataWithPayment);
    
    if (mounted) {
      Navigator.pop(context);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking confirmed! Payment successful'), backgroundColor: Colors.green),
      );
    }
    
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(
              'https://upload.wikimedia.org/wikipedia/en/thumb/9/9f/Bkash_Logo.svg/1200px-Bkash_Logo.svg.png',
              height: 60,
              errorBuilder: (context, error, stackTrace) {
                return const Text('bKash', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.pink));
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Pay \$${widget.amount.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'bKash Account Number',
                prefixText: '+880 ',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'bKash PIN',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Pay Now'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}