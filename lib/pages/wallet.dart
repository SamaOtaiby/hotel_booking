import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../services/constant.dart';
import '../services/database.dart';
import '../services/shared_prefrence.dart';
import '../services/widgetsupport.dart';

class Wallet extends StatefulWidget {
  const Wallet({super.key});

  @override
  State<Wallet> createState() => _WalletState();
}

class _WalletState extends State<Wallet> {
  TextEditingController moneycontroller = TextEditingController();//input money

  Map<String, dynamic>? paymentIntent;

  String? wallet, id;//store wallet balance and user ID
  bool isLoading = true;
  String? errorMessage;

  String getCurrentDateFormatted() {
    final now = DateTime.now();
    final day = DateFormat('dd').format(now);
    final month = DateFormat('MMM').format(now);
    return '$day\n$month';
  }

  getthesharedpref() async {
    try {
      wallet = await SharedpreferenceHelper().getUserWallet();
      id = await SharedpreferenceHelper().getUserId();

      if (wallet == null || wallet!.isEmpty) {
        wallet = "0";
        if (id != null) {
          await SharedpreferenceHelper().saveUserWallet("0");
        }
      }

      if (id != null && id!.isNotEmpty) {
        transactionstream = await DatabaseMethods().getUserTransactions(id!);
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print("Error loading wallet data: $e");
      setState(() {
        isLoading = false;
        errorMessage = "Failed to load wallet data";
        wallet = "0";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getthesharedpref();
  }

  Stream? transactionstream;

  Widget allTransaction() {
    return StreamBuilder(
      stream: transactionstream,
      builder: (context, AsyncSnapshot snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error loading transactions"));
        }

        if (!snapshot.hasData || snapshot.data.docs.isEmpty) {
          return Center(
            child: Text(
              "No transactions yet",
              style: AppWidget.normaltextstyle(16.0),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: snapshot.data.docs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = snapshot.data.docs[index];
            return Container(
              width: MediaQuery.of(context).size.width / 1.3,
              margin: EdgeInsets.only(left: 40.0, right: 40.0, bottom: 20.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        bottomLeft: Radius.circular(20),
                      ),
                    ),
                    child: Text(
                      ds["Date"] ?? "",
                      textAlign: TextAlign.center,
                      style: AppWidget.boldwhitetextstyle(24.0),
                    ),
                  ),
                  SizedBox(width: 50.0),
                  Column(
                    children: [
                      Text(
                        "Amount Added ",
                        style: AppWidget.normaltextstyle(18.0),
                      ),
                      Text(
                        "\$" + (ds["Amount"] ?? "0"),
                        style: AppWidget.headlinetextstyle(30.0),
                      )
                    ],
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text("WALLET", style: AppWidget.headlinetextstyle(30.0)),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red),
            SizedBox(height: 20),
            Text(errorMessage!),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  isLoading = true;
                  errorMessage = null;
                });
                getthesharedpref();
              },
              child: Text("Retry"),
            ),
          ],
        ),
      )
          : Container(
        child: Column(
          children: [
            SizedBox(height: 10.0),
            Center(
              child: Container(
                margin: EdgeInsets.only(left: 20.0, right: 20.0),
                child: Material(
                  elevation: 3.0,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: EdgeInsets.all(10),
                    width: MediaQuery.of(context).size.width / 1.2,
                    decoration: BoxDecoration(
                      color: Color(0xFFececf8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          "images/wallet.png",
                          height: 80,
                          width: 80,
                          fit: BoxFit.cover,
                        ),
                        SizedBox(width: 50.0),
                        Column(
                          children: [
                            Text(
                              "Your Wallet",
                              style: AppWidget.normaltextstyle(20.0),
                            ),
                            Text(
                              "\$" + (wallet ?? "0"),
                              style: AppWidget.headlinetextstyle(34.0),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 30.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    moneycontroller.text = "50";
                    makePayment("50");
                  },
                  child: Container(
                    height: 40,
                    width: 100,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white,
                        width: 2.0,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "50",
                        style: AppWidget.boldwhitetextstyle(25.0),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 30.0),
                GestureDetector(
                  onTap: () {
                    moneycontroller.text = "100";
                    makePayment("100");
                  },
                  child: Container(
                    height: 40,
                    width: 100,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white,
                        width: 2.0,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "100",
                        style: AppWidget.boldwhitetextstyle(25.0),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 30.0),
                GestureDetector(
                  onTap: () {
                    moneycontroller.text = "200";
                    makePayment("200");
                  },
                  child: Container(
                    height: 40,
                    width: 100,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white,
                        width: 2.0,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "200",
                        style: AppWidget.boldwhitetextstyle(25.0),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.0),
            GestureDetector(
              onTap: () {
                openBox();
              },
              child: Container(
                height: 50,
                margin: EdgeInsets.only(left: 20.0, right: 20.0),
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    "Add Money",
                    style: AppWidget.boldwhitetextstyle(20.0),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.0),
            Expanded(
              child: Container(
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  color: Color(0xFFececf8),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(60),
                    topRight: Radius.circular(60),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 10.0),
                    Text(
                      "Your transactions",
                      style: AppWidget.headlinetextstyle(20.0),
                    ),
                    SizedBox(height: 10.0),
                    Expanded(child: allTransaction()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> makePayment(String amount) async {
    try {
      // Validate amount
      if (amount.isEmpty || int.tryParse(amount) == null || int.parse(amount) <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("Please enter a valid amount greater than 0"),
          ),
        );
        return;
      }

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text("Initializing payment..."),
                ],
              ),
            ),
          );
        },
      );

      print("🔵 Creating payment intent for: \$$amount");
      paymentIntent = await createPaymentIntent(amount, 'USD');

      if (paymentIntent == null || paymentIntent!['client_secret'] == null) {
        Navigator.pop(context); // Close loading dialog
        throw Exception("Failed to create payment intent. Check your Stripe secret key.");
      }

      print("Payment intent created successfully");
      print("Client secret: ${paymentIntent!['client_secret'].substring(0, 20)}...");

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent!['client_secret'],
          style: ThemeMode.dark,
          merchantDisplayName: 'Adnan',
        ),
      );

      Navigator.pop(context); // Close loading dialog
      print("✅ Payment sheet initialized successfully");

      displayPaymentSheet(amount);

    } catch (e, s) {
      // CClose loading dialog if it's open
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      print('Payment initialization error: $e');
      print('Stack trace: $s');

      String errorMsg = "Payment initialization failed";
      if (e.toString().contains("secret key")) {
        errorMsg = "Invalid Stripe API key. Please check your configuration.";
      } else if (e.toString().contains("network")) {
        errorMsg = "Network error. Please check your internet connection.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            errorMsg,
            style: TextStyle(fontSize: 16),
          ),
          duration: Duration(seconds: 4),
          action: SnackBarAction(
            label: "Details",
            textColor: Colors.white,
            onPressed: () {
              print("Full error: $e");
            },
          ),
        ),
      );
    }
  }

  displayPaymentSheet(String amount) async {
    try {
      print("Presenting payment sheet...");

      await Stripe.instance.presentPaymentSheet().then((value) async {
        print(" Payment successful!");

        int updatedamount = int.parse(wallet ?? "0") + int.parse(amount);
        await DatabaseMethods().updateWallet(id!, updatedamount.toString());
        await SharedpreferenceHelper().saveUserWallet(updatedamount.toString());

        String currentdate = getCurrentDateFormatted();
        Map<String, dynamic> addTransaction = {
          "Date": currentdate,
          "Amount": moneycontroller.text,
        };
        await DatabaseMethods().addUserTransaction(addTransaction, id!);

        // Refresh wallet data
        await getthesharedpref();

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 60),
                SizedBox(height: 20),
                Text(
                  "Payment Successful!",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text("\$$amount added to your wallet"),
              ],
            ),
          ),
        );
//FOR DEBUGGING
        paymentIntent = null;
      }).onError((error, stackTrace) {
        print("Payment sheet error: $error");
        print("Stack trace: $stackTrace");
      });
    } on StripeException catch (e) {
      print(" Stripe exception: ${e.error.message}");

      if (e.error.code != FailureCode.Canceled) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text("Payment Failed"),
            content: Text(e.error.message ?? "An error occurred"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("OK"),
              ),
            ],
          ),
        );
      } else {
        print("Payment cancelled by user");
      }
    } catch (e) {
      print(" Unexpected error: $e");
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("Error"),
          content: Text("An unexpected error occurred"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            ),
          ],
        ),
      );
    }
  }
/////FOR DEBUGGING ONLY
  createPaymentIntent(String amount, String currency) async {
    try {
      print("Sending request to Stripe API...");
      print(" Amount: $amount $currency");

      Map<String, dynamic> body = {
        'amount': calculateAmount(amount),
        'currency': currency,
        'payment_method_types[]': 'card',
      };

      var response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
         // 'Authorization': 'Bearer $secretkey',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      print(" Response status: ${response.statusCode}");
        ///FOR DEBUGGING ONLY
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        print(" Payment intent created successfully");
        return jsonDecode(response.body);
      } else {
        print("Stripe API error: ${response.body}");
        var errorData = jsonDecode(response.body);
        throw Exception(errorData['error']['message'] ?? 'Payment failed');
      }
    } catch (err) {
      print('Error creating payment intent: ${err.toString()}');
      rethrow;
    }
  }

  calculateAmount(String amount) {
    final calculatedAmount = (int.parse(amount) * 100);
    return calculatedAmount.toString();
  }

  Future openBox() => showDialog(
    context: context,
    builder: (context) => AlertDialog(
      content: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Icon(Icons.cancel),
                  ),
                  SizedBox(width: 50.0),
                  Text(
                    "Add Money",
                    style: TextStyle(
                      color: Color(0xff008080),
                      fontWeight: FontWeight.bold,
                      fontSize: 20.0,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.0),
              Text("Enter amount"),
              SizedBox(height: 10.0),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black38, width: 2.0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: moneycontroller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "Enter Money",
                  ),
                ),
              ),
              SizedBox(height: 20.0),
              GestureDetector(
                onTap: () async {
                  if (moneycontroller.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Please enter an amount")),
                    );
                    return;
                  }
                  Navigator.pop(context);
                  makePayment(moneycontroller.text);
                },
                child: Center(
                  child: Container(
                    width: 100,
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Color(0xFF008080),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        "Add",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}