import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/database.dart';
import '../services/shared_prefrence.dart';
import '../services/widgetsupport.dart';
import 'hotel_detail.dart';

class OwnerHome extends StatefulWidget {
  const OwnerHome({super.key});

  @override
  State<OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends State<OwnerHome> {
  String? id, name;
  bool isLoading = true;
  List<Map<String, dynamic>> bookings = [];

  getonthesharedpref() async {
    try {
      id = await SharedpreferenceHelper().getUserId();
      name = await SharedpreferenceHelper().getUserName();

      if (id != null && id!.isNotEmpty) {
        // Get all bookings for this owner's hotels
        bookings = await DatabaseMethods().getAdminbookings(id!);
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print("Error loading admin data: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getonthesharedpref();
  }

  Widget allAdminBookings() {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hotel_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 20),
            Text(
              "No bookings yet",
              style: AppWidget.headlinetextstyle(22.0),
            ),
            SizedBox(height: 10),
            Text(
              "Guest bookings will appear here",
              style: AppWidget.normaltextstyle(16.0),
            ),
          ],
        ),
      );
    }

    // Show ALL bookings for debugging (remove date filter temporarily)
    return ListView.builder(
      padding: EdgeInsets.only(top: 10.0),
      shrinkWrap: true,
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        var booking = bookings[index];

        // Debug: Print booking data
        print("Booking $index: ${booking.toString()}");

        return Container(
          margin: EdgeInsets.only(left: 20.0, right: 20.0, bottom: 15.0),
          child: Material(
            elevation: 3.0,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: EdgeInsets.all(15.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      "images/user.png",
                      height: 100,
                      width: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 15.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.hotel, color: Colors.blue, size: 20),
                            SizedBox(width: 8.0),
                            Expanded(
                              child: Text(
                                booking["HotelName"] ?? "Hotel",
                                style: AppWidget.headlinetextstyle(16.0),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5.0),
                        Row(
                          children: [
                            Icon(Icons.person, color: Colors.blue, size: 20),
                            SizedBox(width: 8.0),
                            Expanded(
                              child: Text(
                                booking["Username"] ?? "Guest",
                                style: AppWidget.normaltextstyle(16.0),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.0),
                        Row(
                          children: [
                            Icon(Icons.calendar_month, color: Colors.blue, size: 18),
                            SizedBox(width: 8.0),
                            Expanded(
                              child: Text(
                                "${booking["CheckIn"]} to ${booking["CheckOut"]}",
                                style: AppWidget.normaltextstyle(13.0),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.0),
                        Row(
                          children: [
                            Icon(Icons.group, color: Colors.blue, size: 18),
                            SizedBox(width: 8.0),
                            Text(
                              "${booking["Guests"]} guests",
                              style: AppWidget.normaltextstyle(14.0),
                            ),
                            SizedBox(width: 15.0),
                            Icon(Icons.monetization_on, color: Colors.green, size: 18),
                            SizedBox(width: 8.0),
                            Text(
                              "\$${booking["Total"]}",
                              style: AppWidget.headlinetextstyle(16.0),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HotelDetail()),
          );
          // Refresh bookings after adding a hotel
          getonthesharedpref();
        },
        icon: Icon(Icons.add, color: Colors.white),
        label: Text(
          "Add Hotel",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Container(
        child: Stack(
          children: [
            Container(
              child: Image.asset(
                "images/home.jpg",
                width: MediaQuery.of(context).size.width,
                height: 280,
                fit: BoxFit.cover,
              ),
            ),
            Container(
              width: MediaQuery.of(context).size.width,
              height: 280,
              decoration: BoxDecoration(
                color: const Color.fromARGB(83, 0, 0, 0),
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 40.0, left: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        "images/wave.png",
                        height: 40,
                        width: 40,
                        fit: BoxFit.cover,
                      ),
                      SizedBox(width: 10.0),
                      Text(
                        "Hello, ${name ?? 'Owner'}!",
                        style: AppWidget.boldwhitetextstyle(22.0),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.0),
                  Text(
                    "Ready to welcome\nyour next guest?",
                    style: AppWidget.whitetextstyle(24.0),
                  ),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                top: MediaQuery.of(context).size.height / 4.5,
              ),
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: Color(0xFFececf8),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: 20.0),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Upcoming Bookings (${bookings.length})",
                          style: AppWidget.headlinetextstyle(20.0),
                        ),
                        GestureDetector(
                          onTap: () {
                            // Refresh bookings
                            setState(() {
                              isLoading = true;
                            });
                            getonthesharedpref();
                          },
                          child: Icon(Icons.refresh, color: Colors.blue),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.0),
                  Expanded(child: allAdminBookings()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}