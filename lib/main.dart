import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';  // Add this
import 'package:hotel_booking/pages/bottomnav.dart';
import 'package:hotel_booking/pages/home.dart';
import 'package:hotel_booking/hotelowner/owner_home.dart';
import 'package:hotel_booking/pages/detail_pages.dart';
import 'package:hotel_booking/pages/login.dart';
import 'package:hotel_booking/pages/signup.dart';
import 'hotelowner/hotel_detail.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Firebase App
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,

  );

  // Initialize Stripe
  Stripe.publishableKey = "pk_test_51Sn6mDRpSpPsUgrFv9ifEShETghFYMVTtiCfbMTgNK7pFV2qQnnIkbffJk35umFlEU1riWpKRcPn3MNIBJrAJtik00S8yYX4Cw";

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Booking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home:Bottomnav(),
    );
  }
}