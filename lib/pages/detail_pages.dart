import 'dart:convert';

import 'package:hotel_booking/pages/wallet.dart';
import 'package:hotel_booking/services/constant.dart';

import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:random_string/random_string.dart';

import '../services/database.dart';
import '../services/shared_prefrence.dart';
import '../services/widgetsupport.dart';

class DetailPage extends StatefulWidget {
  String name, price, wifi, hdtv, kitchen, bathroom, desc, hotelid;
  DetailPage({
    required this.bathroom,
    required this.desc,
    required this.hdtv,
    required this.kitchen,
    required this.name,
    required this.price,
    required this.wifi,
    required this.hotelid,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Map<String, dynamic>? paymentIntent;
  TextEditingController guestscontroller = TextEditingController();
  int? finalamount;
  DateTime? startDate;
  DateTime? endDate;
  int daysDifference = 1;
  int numberOfGuests = 1;
  String? username, userid, userimage, wallet, id;
  bool isBooking = false;

  getontheload() async {
    try {
      username = await SharedpreferenceHelper().getUserName();
      wallet = await SharedpreferenceHelper().getUserWallet();
      userid = await SharedpreferenceHelper().getUserId();
      userimage = await SharedpreferenceHelper().getUserImage();
      id = await SharedpreferenceHelper().getUserId();

      // Initialize wallet to "0" if null
      if (wallet == null || wallet!.isEmpty) {
        wallet = "0";
      }

      print("Username: $username");
      print("User Image: $userimage");
      print("User ID: $userid");
      print("Wallet: $wallet");

      setState(() {});
    } catch (e) {
      print("Error loading user data: $e");
      setState(() {
        wallet = "0";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    finalamount = int.parse(widget.price);
    guestscontroller.text = "1"; // Set default value
    getontheload();
  }

  Future<void> _selectStartDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime.now(), // Don't allow past dates
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        startDate = picked;
        // Reset end date if it's before new start date
        if (endDate != null && endDate!.isBefore(picked)) {
          endDate = null;
        }
        _calculateDifference();
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    if (startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            "Please select check-in date first",
            style: TextStyle(fontSize: 16.0),
          ),
        ),
      );
      return;
    }

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: endDate ?? startDate!.add(Duration(days: 1)),
      firstDate: startDate!.add(Duration(days: 1)), // Must be after start date
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        endDate = picked;
        _calculateDifference();
      });
    }
  }

  void _calculateDifference() {
    if (startDate != null && endDate != null) {
      daysDifference = endDate!.difference(startDate!).inDays;
      if (daysDifference < 1) {
        daysDifference = 1;
      }
      _updateFinalAmount();
    }
  }

  void _updateFinalAmount() {
    int basePrice = int.parse(widget.price);
    int guests = int.tryParse(guestscontroller.text) ?? 1;
    if (guests < 1) guests = 1;

    finalamount = basePrice * daysDifference * guests;
    setState(() {});
  }

  String _formatDate(DateTime? date) {
    return date != null
        ? DateFormat("dd, MMM yyyy").format(date)
        : "Select date";
  }

  Future<void> _handleBooking() async {
    // Validation
    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            "Please select check-in and check-out dates",
            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
          ),
        ),
      );
      return;
    }

    if (guestscontroller.text.isEmpty || int.tryParse(guestscontroller.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            "Please enter valid number of guests",
            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
          ),
        ),
      );
      return;
    }

    if (wallet == null || id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "User data not loaded. Please try again.",
            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
          ),
        ),
      );
      return;
    }

    setState(() {
      isBooking = true;
    });

    try {
      int walletBalance = int.parse(wallet!);

      if (walletBalance >= finalamount!) {
        int updatedamount = walletBalance - finalamount!;

        await DatabaseMethods().updateWallet(
          id!,
          updatedamount.toString(),
        );

        String bookid = randomAlphaNumeric(10);
        Map<String, dynamic> addBooking = {
          "CheckIn": _formatDate(startDate),
          "CheckOut": _formatDate(endDate),
          "Guests": guestscontroller.text,
          "HotelName": widget.name,
          "Total": finalamount.toString(),
          "Username": username ?? "Guest",
        };

        await DatabaseMethods().addUserBooking(addBooking, id!, bookid);
        await DatabaseMethods().addHotelOwnerBooking(addBooking, widget.hotelid, bookid);
        await SharedpreferenceHelper().saveUserWallet(updatedamount.toString());

        // Update local wallet value
        wallet = updatedamount.toString();

        setState(() {
          isBooking = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              "Hotel Booked Successfully!",
              style: TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );

        // Navigate back after 2 seconds
        Future.delayed(Duration(seconds: 2), () {
          Navigator.pop(context);
        });
      } else {
        setState(() {
          isBooking = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              "Insufficient balance! Please add money to your wallet.\nRequired: \$${finalamount}\nAvailable: \$${wallet}",
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      setState(() {
        isBooking = false;
      });

      print("Booking error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "Booking failed. Please try again.",
            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height / 2.5,
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(50),
                        bottomRight: Radius.circular(50),
                      ),
                      child: Image.asset(
                        "images/hotel1.jpg",
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: EdgeInsets.all(5),
                      margin: EdgeInsets.only(top: 50.0, left: 20.0),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(60),
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 30.0,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.0),
                    Text(widget.name, style: AppWidget.headlinetextstyle(27.0)),
                    Text(
                      "\$${widget.price} per night",
                      style: AppWidget.normaltextstyle(27.0),
                    ),
                    Divider(thickness: 2.0),
                    SizedBox(height: 10.0),
                    Text(
                      "What this place offers",
                      style: AppWidget.headlinetextstyle(22.0),
                    ),
                    SizedBox(height: 5.0),
                    if (widget.wifi == "true")
                      Row(
                        children: [
                          Icon(
                            Icons.wifi,
                            color: const Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ),
                          SizedBox(width: 10.0),
                          Text(
                            "WiFi",
                            style: AppWidget.normaltextstyle(23.0),
                          ),
                        ],
                      ),
                    SizedBox(height: 20.0),
                    if (widget.hdtv == "true")
                      Row(
                        children: [
                          Icon(
                            Icons.tv,
                            color: const Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ),
                          SizedBox(width: 10.0),
                          Text(
                            "HDTV",
                            style: AppWidget.normaltextstyle(23.0),
                          ),
                        ],
                      ),
                    SizedBox(height: 20.0),
                    if (widget.kitchen == "true")
                      Row(
                        children: [
                          Icon(
                            Icons.kitchen,
                            color: const Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ),
                          SizedBox(width: 10.0),
                          Text(
                            "Kitchen",
                            style: AppWidget.normaltextstyle(23.0),
                          ),
                        ],
                      ),
                    SizedBox(height: 20.0),
                    if (widget.bathroom == "true")
                      Row(
                        children: [
                          Icon(
                            Icons.bathroom,
                            color: const Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ),
                          SizedBox(width: 10.0),
                          Text(
                            "Bathroom",
                            style: AppWidget.normaltextstyle(23.0),
                          ),
                        ],
                      ),
                    Divider(thickness: 2.0),
                    SizedBox(height: 5.0),
                    Text(
                      "About this place",
                      style: AppWidget.headlinetextstyle(22.0),
                    ),
                    SizedBox(height: 5.0),
                    Text(widget.desc, style: AppWidget.normaltextstyle(16.0)),
                    SizedBox(height: 20.0),
                    Material(
                      elevation: 2.0,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 10.0),
                            Text(
                              "\$${finalamount} for ${daysDifference} night${daysDifference > 1 ? 's' : ''}",
                              style: AppWidget.headlinetextstyle(20.0),
                            ),
                            SizedBox(height: 5.0),
                            Text(
                              "Check-in Date",
                              style: AppWidget.normaltextstyle(20.0),
                            ),
                            Divider(),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    _selectStartDate(context);
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Icon(
                                      Icons.calendar_month,
                                      color: Colors.white,
                                      size: 30.0,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.0),
                                Text(
                                  _formatDate(startDate),
                                  style: AppWidget.normaltextstyle(20.0),
                                ),
                              ],
                            ),
                            SizedBox(height: 5.0),
                            Text(
                              "Check-out Date",
                              style: AppWidget.normaltextstyle(20.0),
                            ),
                            Divider(),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    _selectEndDate(context);
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Icon(
                                      Icons.calendar_month,
                                      color: Colors.white,
                                      size: 30.0,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.0),
                                Text(
                                  _formatDate(endDate),
                                  style: AppWidget.normaltextstyle(20.0),
                                ),
                              ],
                            ),
                            SizedBox(height: 5.0),
                            Text(
                              "Number of Guests",
                              style: AppWidget.normaltextstyle(20.0),
                            ),
                            SizedBox(height: 5.0),
                            Container(
                              padding: EdgeInsets.only(left: 20.0),
                              decoration: BoxDecoration(
                                color: Color(0xFFececf8),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: TextField(
                                onChanged: (value) {
                                  _updateFinalAmount();
                                },
                                controller: guestscontroller,
                                keyboardType: TextInputType.number,
                                style: AppWidget.headlinetextstyle(20.0),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "1",
                                  hintStyle: TextStyle(
                                    color: Colors.black,
                                    fontSize: 20.0,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 20.0),
                            GestureDetector(
                              onTap: isBooking ? null : _handleBooking,
                              child: Container(
                                height: 50,
                                width: MediaQuery.of(context).size.width,
                                decoration: BoxDecoration(
                                  color: isBooking ? Colors.grey : Colors.blue,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: isBooking
                                      ? CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                      : Text(
                                    "Book Now",
                                    style: AppWidget.whitetextstyle(22.0),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 30.0),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}