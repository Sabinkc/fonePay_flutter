// import 'package:flutter/material.dart';
// import 'fonepay_integration.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'fonePay Integration',
//       theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
//       home: const PaymentPage(),
//     );
//   }
// }

// class PaymentPage extends StatefulWidget {
//   const PaymentPage({super.key});

//   @override
//   State<PaymentPage> createState() => _PaymentPageState();
// }

// class _PaymentPageState extends State<PaymentPage> {
//   final FonePayIntegration fonePay = FonePayIntegration(
//     merchantId: 'NBQM',
//     secretKey: 'a7e3512f5032480a83137793cb2021dc',
//     returnUrl: 'https://yourdomain.com/payment-callback',
//   );

//   String _paymentStatus = '';
//   bool _isProcessing = false;

//   Future<void> _makePayment() async {
//     setState(() {
//       _isProcessing = true;
//       _paymentStatus = 'Processing payment...';
//     });

//     try {
//       final result = await fonePay.launchPayment(
//         context: context,
//         amount: 1000.00,
//         productName: 'Test Product',
//         productId: 'PROD001',
//       );

//       if (result != null) {
//         setState(() {
//           _paymentStatus =
//               'Status: ${result['status']}\n'
//               'Message: ${result['message']}\n'
//               'Amount: ${result['total_amount'] ?? 'N/A'}\n'
//               'Transaction ID: ${result['transaction_id'] ?? 'N/A'}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _paymentStatus = 'Error: $e';
//       });
//     } finally {
//       setState(() {
//         _isProcessing = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('fonePay Integration')),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               ElevatedButton(
//                 onPressed: _isProcessing ? null : _makePayment,
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 30,
//                     vertical: 15,
//                   ),
//                   textStyle: const TextStyle(fontSize: 18),
//                 ),
//                 child: _isProcessing
//                     ? const SizedBox(
//                         width: 20,
//                         height: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           valueColor: AlwaysStoppedAnimation(Colors.white),
//                         ),
//                       )
//                     : const Text('Pay with fonePay'),
//               ),
//               const SizedBox(height: 30),
//               Text(
//                 _paymentStatus,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(fontSize: 16),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'fonepay_integration.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'fonePay Integration',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const PaymentPage(),
    );
  }
}

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final FonePayIntegration fonePay = FonePayIntegration(
    merchantId: 'fonepay123', // Replace with your actual merchant ID
    secretKey: 'fonepay', // Replace with your actual secret key
    returnUrl: 'https://yourdomain.com/payment-callback', // Your callback URL
  );

  String _paymentStatus = '';
  bool _isProcessing = false;

  Future<void> _makePayment() async {
    setState(() {
      _isProcessing = true;
      _paymentStatus = 'Processing payment...';
    });

    try {
      final result = await fonePay.launchPayment(
        context: context,
        amount: 1000.00,
        productDescription: 'Test Product Purchase', // R1 parameter
        additionalInfo: 'Order #12345', // R2 parameter
      );

      if (result != null) {
        final status = result['status'];
        final isValid = result['is_signature_valid'] ?? false;
        final message = result['message'] ?? 'No message';

        setState(() {
          _paymentStatus =
              'Status: $status\n'
              'Signature Valid: $isValid\n'
              'Message: $message\n'
              'Transaction ID: ${result['transaction_id'] ?? 'N/A'}\n'
              'Trace ID: ${result['trace_id'] ?? 'N/A'}\n'
              'Paid Amount: ${result['paid_amount'] ?? 'N/A'}\n'
              'Requested Amount: ${result['requested_amount'] ?? 'N/A'}';
        });

        if (!isValid) {
          // Handle invalid signature - potential security issue
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Warning: Payment signature verification failed!'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _paymentStatus = 'Error: $e';
      });
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('fonePay Integration')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _isProcessing ? null : _makePayment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text('Pay with fonePay'),
              ),
              const SizedBox(height: 30),
              Text(
                _paymentStatus,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
