import 'package:hotel_booking/services/database.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/database.dart';
import '../services/shared_prefrence.dart';
import '../services/widgetsupport.dart';

class Booking extends StatefulWidget {
  const Booking({super.key});

  @override
  State<Booking> createState() => _BookingState();
}

class _BookingState extends State<Booking> {
  String? id;
  Stream? bookingStream;
  bool incoming = true;
  bool past = false;
  bool isLoading = true;

  getontheload() async {
    try {
      id = await SharedpreferenceHelper().getUserId();
      if (id != null && id!.isNotEmpty) {
        bookingStream = await DatabaseMethods().getUserbookings(id!);
      }
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print("Error loading bookings: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getontheload();
  }

  Widget allUserBookings() {
    return StreamBuilder(
      stream: bookingStream,
      builder: (context, AsyncSnapshot snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error loading bookings",
              style: AppWidget.normaltextstyle(16.0),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data.docs.isEmpty) {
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
                  "Your hotel bookings will appear here",
                  style: AppWidget.normaltextstyle(16.0),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          itemCount: snapshot.data.docs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = snapshot.data.docs[index];

            try {
              final format = DateFormat('dd, MMM yyyy');
              final checkInDate = format.parse(ds["CheckIn"]);
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);
              final checkIn = DateTime(checkInDate.year, checkInDate.month, checkInDate.day);

              // Show past bookings when past tab is selected
              bool isPastBooking = checkIn.isBefore(today);

              // Only show if matches the selected tab
              if ((isPastBooking && past) || (!isPastBooking && incoming)) {
                return Container(
                  margin: EdgeInsets.only(bottom: 20.0),
                  child: Material(
                    elevation: 1.5,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: EdgeInsets.all(10),
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: Color(0xFFececf8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: Image.asset(
                              "images/hotel1.jpg",
                              height: 120,
                              width: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(width: 10.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.hotel,
                                      color: Colors.blue,
                                      size: 30.0,
                                    ),
                                    SizedBox(width: 8.0),
                                    Expanded(
                                      child: Text(
                                        ds["HotelName"] ?? "Hotel",
                                        style: AppWidget.normaltextstyle(19.0),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 5.0),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_month,
                                      color: Colors.blue,
                                      size: 30.0,
                                    ),
                                    SizedBox(width: 8.0),
                                    Expanded(
                                      child: Text(
                                        "${ds["CheckIn"]} to ${ds["CheckOut"]}",
                                        style: AppWidget.normaltextstyle(14.0),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 5.0),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.group,
                                      color: Colors.blue,
                                      size: 30.0,
                                    ),
                                    SizedBox(width: 8.0),
                                    Text(
                                      ds["Guests"] ?? "1",
                                      style: AppWidget.headlinetextstyle(20.0),
                                    ),
                                    SizedBox(width: 10.0),
                                    Icon(
                                      Icons.monetization_on,
                                      color: Colors.blue,
                                      size: 30.0,
                                    ),
                                    SizedBox(width: 8.0),
                                    Text(
                                      "\$${ds["Total"] ?? "0"}",
                                      style: AppWidget.headlinetextstyle(20.0),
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
              } else {
                return Container();
              }
            } catch (e) {
              print("Error parsing booking date: $e");
              return Container();
            }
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
        title: Text("BOOKING", style: AppWidget.headlinetextstyle(30.0)),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Container(
        margin: EdgeInsets.only(left: 20.0, right: 20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      incoming = true;
                      past = false;
                    });
                  },
                  child: Material(
                    elevation: incoming ? 5.0 : 0.0,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 160,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color(0xFFececf8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Image.asset(
                            "images/incoming.png",
                            height: 120,
                            width: 120,
                            fit: BoxFit.cover,
                          ),
                          SizedBox(height: 10.0),
                          Text(
                            "Incoming\nBookings",
                            textAlign: TextAlign.center,
                            style: incoming
                                ? AppWidget.headlinetextstyle(24.0)
                                : AppWidget.normaltextstyle(24.0),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 30.0),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      past = true;
                      incoming = false;
                    });
                  },
                  child: Material(
                    elevation: past ? 5.0 : 0.0,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 160,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color(0xFFececf8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Image.asset(
                            "images/past.png",
                            height: 120,
                            width: 120,
                            fit: BoxFit.cover,
                          ),
                          SizedBox(height: 10.0),
                          Text(
                            "Past\nBookings",
                            textAlign: TextAlign.center,
                            style: past
                                ? AppWidget.headlinetextstyle(24.0)
                                : AppWidget.normaltextstyle(24.0),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30.0),
            Expanded(
              child: allUserBookings(),
            ),
          ],
        ),
      ),
    );
  }
}