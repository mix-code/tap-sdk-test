import 'package:flutter/material.dart';
import 'package:go_sell_sdk_flutter/go_sell_sdk_flutter.dart';
import 'package:go_sell_sdk_flutter/model/models.dart';
import 'package:flutter/services.dart';
import 'dart:io' show Platform;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:uuid/uuid.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '🤡Alaa Tap GoSell SDK Demo🤡',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: '🤡Alaa Tap Payment Demo🤡'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _paymentStatus = 'No payment initiated';
  String? _transactionId;
  final Uuid _uuid = Uuid();

  final String _sandboxSecretKey = dotenv.env['SANDBOX_SECRET_KEY'] ?? "";
  final String _productionSecretKey = dotenv.env['PRODUCTION_SECRET_KEY'] ?? "";
  final String _merchantId = dotenv.env['MERCHANT_ID'] ?? "";

  @override
  void initState() {
    super.initState();
    _configureTapSDK();
  }

  void _configureTapSDK() {
    GoSellSdkFlutter.configureApp(
      bundleId: "com.mix-code.mosaada", // Replace with your real iOS bundle ID"
      productionSecretKey: _productionSecretKey, // live key goes here
      sandBoxSecretKey: _sandboxSecretKey,
      lang: "en",
    );
  }

  Future<void> _processPayment() async {
    try {
      GoSellSdkFlutter.sessionConfigurations(
        allowedCadTypes: CardType.ALL,
        trxMode: TransactionMode.PURCHASE,
        transactionCurrency: "AED",
        amount: 55,
        customer: Customer(
          customerId: "",
          email: "john@example.com",
          isdNumber: "1",
          number: "1234567890",
          firstName: "John",
          lastName: "Doe",
          middleName: "test",
        ),
        paymentItems: <PaymentItem>[
          PaymentItem(
            name: "Premium Subscription",
            amountPerUnit: 55,
            quantity: Quantity(value: 1),
            totalAmount: 55,
          ),
        ],
        taxes: [],
        shippings: [],
        postURL: "https://yourwebsite.com",
        paymentDescription: "Monthly premium subscription",
        paymentMetaData: {"order_id": "1234"},
        paymentReference: Reference(
          acquirer: "acquirer",
          gateway: "gateway",
          payment: "payment",
          track: "track",
          transaction: "trans_123456",
          order: "order_123456",
        ),
        paymentStatementDescriptor: "Statement Descriptor",
        isUserAllowedToSaveCard: true,
        isRequires3DSecure: true,
        receipt: Receipt(true, false),
        authorizeAction: AuthorizeAction(
          type: AuthorizeActionType.CAPTURE,
          timeInHours: 10,
        ),

        merchantID: _merchantId,
        applePayMerchantID: "merchant.applePayMerchantID",
        allowsToSaveSameCardMoreThanOnce: false,
        cardHolderName: "",
        allowsToEditCardHolderName: true,
        paymentType: PaymentType.ALL,
        sdkMode: SDKMode.Sandbox,
        appearanceMode: SDKAppearanceMode.windowed,
      );

      // ✅ fixed: must pass "all" or "card"/"applepay"
      var result = await GoSellSdkFlutter.startPaymentSDK;
      print("result: $result");
      _handleSDKResult(result);
    } on PlatformException catch (e) {
      print('Error starting payment: $e');
      setState(() {
        _paymentStatus = '==========Payment failed: ${e.message}==========';
      });
    }
  }

  void _handleSDKResult(Map<dynamic, dynamic> result) {
    String status = (result['sdk_result'] ?? 'UNKNOWN')
        .toString()
        .toLowerCase();
    String? message = result['sdk_error_message'] ?? result['message'];
    String? transactionId = result['charge_id'];

    if (status == 'success') {
      setState(() {
        _paymentStatus = 'Payment successful!';
        _transactionId = transactionId;
      });
    } else if (status == 'failed') {
      setState(() {
        _paymentStatus = 'Payment failed: ${message ?? 'Unknown error'}';
      });
    } else if (status == 'sdk_error') {
      setState(() {
        _paymentStatus = 'SDK error: ${message ?? 'Unknown SDK error'}';
      });
    } else if (status == 'not_implemented') {
      setState(() {
        _paymentStatus = 'Feature not implemented';
      });
    } else if (status == 'cancelled') {
      setState(() {
        _paymentStatus = 'Payment cancelled';
      });
    } else {
      setState(() {
        _paymentStatus =
            'Unknown status: ${status} - ${message ?? 'No message'}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('🤡Alaa Tap GoSell SDK Demo🤡'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Tap the button below to initiate a payment:',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _processPayment,
              child: const Text('Start Payment'),
            ),
            const SizedBox(height: 20),
            Text('Payment Status: $_paymentStatus'),
            if (_transactionId != null) Text('Transaction ID: $_transactionId'),
          ],
        ),
      ),
    );
  }
}
