// import 'dart:async';
// import 'dart:convert';
// import 'dart:math';
// import 'package:crypto/crypto.dart';
// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';

// class FonePayIntegration {
//   final String merchantId;
//   final String secretKey;
//   final String returnUrl;

//   FonePayIntegration({
//     required this.merchantId,
//     required this.secretKey,
//     required this.returnUrl,
//   });

//   String _generateTransactionId() {
//     final random = Random();
//     return 'TXN${DateTime.now().millisecondsSinceEpoch}${random.nextInt(9999)}';
//   }

//   String _generateSignature(Map<String, dynamic> params) {
//     final sortedKeys = params.keys.toList()..sort();
//     final concatenatedString = sortedKeys
//         .map((key) => '${params[key]}')
//         .join(',');
//     final bytes = utf8.encode('$concatenatedString,$secretKey');
//     return sha256.convert(bytes).toString();
//   }

//   Future<Map<String, dynamic>?> launchPayment({
//     required BuildContext context,
//     required double amount,
//     required String productName,
//     required String productId,
//   }) async {
//     final transactionId = _generateTransactionId();

//     final params = {
//       'total_amount': amount.toStringAsFixed(2),
//       'transaction_uuid': transactionId,
//       'product_code': productId,
//       'product_service_charge': '0',
//       'product_delivery_charge': '0',
//       'success_url': returnUrl,
//       'failure_url': returnUrl,
//       'cancel_url': returnUrl,
//       'signed_field_names': 'total_amount,transaction_uuid,product_code',
//     };

//     final signature = _generateSignature(params);
//     params['signature'] = signature;

//     final result = await Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (context) =>
//             FonePayWebView(paymentParams: params, merchantId: merchantId),
//       ),
//     );

//     return result;
//   }
// }

// class FonePayWebView extends StatefulWidget {
//   final Map<String, dynamic> paymentParams;
//   final String merchantId;

//   const FonePayWebView({
//     Key? key,
//     required this.paymentParams,
//     required this.merchantId,
//   }) : super(key: key);

//   @override
//   State<FonePayWebView> createState() => _FonePayWebViewState();
// }

// class _FonePayWebViewState extends State<FonePayWebView> {
//   late final WebViewController _controller;
//   bool _isLoading = true;
//   double _loadingProgress = 0;

//   @override
//   void initState() {
//     super.initState();
//     _initWebViewController();
//   }

//   void _initWebViewController() {
//     final paymentUrl = _buildPaymentUrl();

//     final WebViewController controller = WebViewController();

//     controller
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onProgress: (int progress) {
//             setState(() {
//               _loadingProgress = progress / 100;
//             });
//           },
//           onPageStarted: (String url) {
//             setState(() {
//               _isLoading = true;
//             });
//           },
//           onPageFinished: (String url) {
//             setState(() {
//               _isLoading = false;
//             });
//           },
//           onWebResourceError: (WebResourceError error) {
//             Navigator.of(context).pop({
//               'status': 'error',
//               'message': 'Web resource error: ${error.description}',
//             });
//           },
//           onNavigationRequest: (NavigationRequest request) {
//             if (request.url.contains(widget.paymentParams['success_url']) ||
//                 request.url.contains(widget.paymentParams['failure_url']) ||
//                 request.url.contains(widget.paymentParams['cancel_url'])) {
//               _handlePaymentResponse(request.url);
//               return NavigationDecision.prevent;
//             }
//             return NavigationDecision.navigate;
//           },
//         ),
//       )
//       ..loadRequest(Uri.parse(paymentUrl));

//     _controller = controller;
//   }

//   String _buildPaymentUrl() {
//     final baseUrl = 'https://fonepay.com/api/merchantRequest';
//     final queryParams = widget.paymentParams.entries
//         .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
//         .join('&');

//     return '$baseUrl?$queryParams&merchant_id=${widget.merchantId}';
//   }

//   void _handlePaymentResponse(String url) {
//     final uri = Uri.parse(url);
//     final params = uri.queryParameters;

//     if (params.containsKey('status')) {
//       Navigator.of(context).pop({
//         'status': params['status'],
//         'transaction_id': params['transaction_id'],
//         'transaction_uuid': params['transaction_uuid'],
//         'total_amount': params['total_amount'],
//         'message': params['message'],
//       });
//     } else {
//       Navigator.of(context).pop({
//         'status': 'unknown',
//         'message': 'Payment completed with unknown status',
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('fonePay Payment'),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () {
//             Navigator.of(context).pop({
//               'status': 'cancelled',
//               'message': 'Payment cancelled by user',
//             });
//           },
//         ),
//         actions: [
//           if (_isLoading)
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: SizedBox(
//                 width: 24,
//                 height: 24,
//                 child: CircularProgressIndicator(
//                   value: _loadingProgress,
//                   strokeWidth: 3,
//                 ),
//               ),
//             ),
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: () {
//               _controller.reload();
//             },
//           ),
//         ],
//       ),
//       body: WebViewWidget(controller: _controller),
//     );
//   }
// }

import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class FonePayIntegration {
  final String merchantId; // PID
  final String secretKey;
  final String returnUrl; // RU

  FonePayIntegration({
    required this.merchantId,
    required this.secretKey,
    required this.returnUrl,
  });

  String _generateProductReferenceNumber() {
    final random = Random();
    return 'PRN${DateTime.now().millisecondsSinceEpoch}${random.nextInt(9999)}';
  }

  String _generateRequestSignature(Map<String, dynamic> params) {
    // Order: PID,MD,PRN,AMT,CRN,DT,R1,R2,RU
    final message =
        '${params['PID']},'
        '${params['MD']},'
        '${params['PRN']},'
        '${params['AMT']},'
        '${params['CRN']},'
        '${params['DT']},'
        '${params['R1']},'
        '${params['R2']},'
        '${params['RU']}';

    // Generate HMAC-SHA512 hash
    final key = utf8.encode(secretKey);
    final bytes = utf8.encode(message);
    final hmac = Hmac(sha512, key);
    final digest = hmac.convert(bytes);

    return digest.toString();
  }

  String _generateResponseSignature(Map<String, dynamic> params) {
    // Order: PRN,PID,PS,RC,UID,BC,INI,P_AMT,R_AMT
    final message =
        '${params['PRN']},'
        '${params['PID']},'
        '${params['PS']},'
        '${params['RC']},'
        '${params['UID']},'
        '${params['BC']},'
        '${params['INI']},'
        '${params['P_AMT']},'
        '${params['R_AMT']}';

    // Generate HMAC-SHA512 hash
    final key = utf8.encode(secretKey);
    final bytes = utf8.encode(message);
    final hmac = Hmac(sha512, key);
    final digest = hmac.convert(bytes);

    return digest.toString();
  }

  Future<Map<String, dynamic>?> launchPayment({
    required BuildContext context,
    required double amount,
    required String productDescription, // R1
    String additionalInfo = 'N/A', // R2
  }) async {
    final prn = _generateProductReferenceNumber();
    final currentDate = DateTime.now();

    // Format date as MM/DD/YYYY
    final formattedDate =
        '${currentDate.month.toString().padLeft(2, '0')}/'
        '${currentDate.day.toString().padLeft(2, '0')}/'
        '${currentDate.year}';

    final params = {
      'PID': merchantId,
      'MD': 'P', // Payment mode
      'PRN': prn,
      'AMT': amount.toStringAsFixed(2),
      'CRN': 'NPR', // Currency (Nepalese Rupees)
      'DT': formattedDate,
      'R1': productDescription,
      'R2': additionalInfo,
      'RU': returnUrl,
    };

    // Generate signature
    final signature = _generateRequestSignature(params);
    params['DV'] = signature;

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FonePayWebView(paymentParams: params),
      ),
    );

    return result;
  }

  bool verifyPaymentResponse(Map<String, dynamic> responseParams) {
    try {
      // Extract required parameters for signature verification
      final verificationParams = {
        'PRN': responseParams['PRN'] ?? '',
        'PID': responseParams['PID'] ?? '',
        'PS': responseParams['PS']?.toString() ?? '',
        'RC': responseParams['RC'] ?? '',
        'UID': responseParams['UID'] ?? '',
        'BC': responseParams['BC'] ?? 'N/A',
        'INI': responseParams['INI'] ?? 'N/A',
        'P_AMT': responseParams['P_AMT']?.toString() ?? '',
        'R_AMT': responseParams['R_AMT']?.toString() ?? '',
      };

      // Generate expected signature
      final expectedSignature = _generateResponseSignature(verificationParams);
      final receivedSignature = responseParams['DV'] ?? '';

      return expectedSignature.toLowerCase() == receivedSignature.toLowerCase();
    } catch (e) {
      return false;
    }
  }
}

class FonePayWebView extends StatefulWidget {
  final Map<String, dynamic> paymentParams;

  const FonePayWebView({Key? key, required this.paymentParams})
    : super(key: key);

  @override
  State<FonePayWebView> createState() => _FonePayWebViewState();
}

class _FonePayWebViewState extends State<FonePayWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initWebViewController();
  }

  void _initWebViewController() {
    final WebViewController controller = WebViewController();

    // Generate HTML form that auto-submits to fonePay
    final htmlContent = _generateHtmlForm();

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            Navigator.of(context).pop({
              'status': 'error',
              'message': 'Web resource error: ${error.description}',
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.contains(widget.paymentParams['RU'])) {
              _handlePaymentResponse(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadHtmlString(htmlContent);

    _controller = controller;
  }

  String _generateHtmlForm() {
    // Use development URL for testing, production for live
    const baseUrl = 'https://dev-clientapi.fonepay.com/api/merchantRequest';

    final formFields = widget.paymentParams.entries
        .map((entry) {
          return '<input type="hidden" name="${entry.key}" value="${entry.value}" />';
        })
        .join('\n');

    return '''
      <!DOCTYPE html>
      <html>
      <head>
        <title>Redirecting to fonePay</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
      </head>
      <body style="margin: 0; padding: 20px; display: flex; justify-content: center; align-items: center; min-height: 100vh; background: #f5f5f5;">
        <div style="text-align: center;">
          <h2 style="color: #1976d2;">Redirecting to fonePay...</h2>
          <p style="color: #666;">Please wait while we redirect you to the secure payment gateway.</p>
          <div style="margin: 20px 0;">
            <div style="width: 40px; height: 40px; border: 4px solid #f3f3f3; border-top: 4px solid #1976d2; border-radius: 50%; animation: spin 1s linear infinite; margin: 0 auto;"></div>
          </div>
        </div>
        
        <form id="fonepayForm" action="$baseUrl" method="GET">
          $formFields
        </form>
        
        <style>
          @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
          }
        </style>
        
        <script>
          setTimeout(function() {
            document.getElementById('fonepayForm').submit();
          }, 2000);
        </script>
      </body>
      </html>
    ''';
  }

  void _handlePaymentResponse(String url) {
    final uri = Uri.parse(url);
    final params = uri.queryParameters;

    // Verify the response signature
    final fonePay = FonePayIntegration(
      merchantId: widget.paymentParams['PID'],
      secretKey: '', // Secret key should be stored securely
      returnUrl: widget.paymentParams['RU'],
    );

    final isSignatureValid = fonePay.verifyPaymentResponse(params);

    if (params.containsKey('PS')) {
      final paymentStatus = params['PS']?.toLowerCase() == 'true';
      final responseCode = params['RC'] ?? 'unknown';

      Navigator.of(context).pop({
        'status': paymentStatus ? 'success' : 'failed',
        'is_signature_valid': isSignatureValid,
        'transaction_id': params['PRN'],
        'trace_id': params['UID'],
        'bank_code': params['BC'],
        'initiator': params['INI'],
        'paid_amount': params['P_AMT'],
        'requested_amount': params['R_AMT'],
        'response_code': responseCode,
        'message': _getStatusMessage(paymentStatus, responseCode),
      });
    } else {
      Navigator.of(context).pop({
        'status': 'unknown',
        'is_signature_valid': false,
        'message': 'Payment completed with unknown status',
      });
    }
  }

  String _getStatusMessage(bool paymentStatus, String responseCode) {
    if (paymentStatus) {
      return 'Payment successful';
    } else {
      switch (responseCode.toLowerCase()) {
        case 'failed':
          return 'Payment failed';
        case 'cancelled':
          return 'Payment cancelled by user';
        case 'timeout':
          return 'Payment timeout';
        default:
          return 'Payment failed with code: $responseCode';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('fonePay Payment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop({
              'status': 'cancelled',
              'message': 'Payment cancelled by user',
            });
          },
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
