import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/database.dart';
import '../services/shared_prefrence.dart';
import '../services/widgetsupport.dart';
import 'city_hotel.dart';
import 'detail_pages.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Stream? hotelStream;
  Stream? topRatedHotelStream;
  String name = "Guest";



  bool search = false;
  var queryResultSet = [];
  var tempSearchStore = [];
  TextEditingController searchcontroller = TextEditingController();

  @override
  void initState() {
    super.initState();
    getontheload();
  }

  getontheload() async {
    name = await SharedpreferenceHelper().getUserName() ?? "Guest";
    hotelStream = await DatabaseMethods().getallHotels();
    topRatedHotelStream = await DatabaseMethods().getallHotels(); // You can create a separate query for top-rated
    setState(() {});
  }

  initiateSearch(value) {
    if (value.isEmpty) {
      setState(() {
        queryResultSet = [];
        tempSearchStore = [];
        search = false;
      });
      return;
    }

    setState(() {
      search = true;
    });

    var capitalizedValue = value[0].toUpperCase() + (value.length > 1 ? value.substring(1) : "");

    if (queryResultSet.isEmpty && value.length == 1) {
      DatabaseMethods().search(value).then((QuerySnapshot docs) {
        for (var doc in docs.docs) {
          queryResultSet.add(doc.data());
        }
        setState(() {});
      });
    } else {
      tempSearchStore = [];
      for (var element in queryResultSet) {
        if (element['UpdatedName'].startsWith(capitalizedValue)) {
          tempSearchStore.add(element);
        }
      }
      setState(() {});
    }
  }



  Widget allHotels() {
    return StreamBuilder(
      stream: hotelStream,
      builder: (context, AsyncSnapshot snapshot) {
        if (!snapshot.hasData) return Container();

        return ListView.builder(
          scrollDirection: Axis.horizontal,
          shrinkWrap: true,
          itemCount: snapshot.data.docs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = snapshot.data.docs[index];
            return buildHotelCard(ds);
          },
        );
      },
    );
  }

  Widget topRatedHotels() {
    return StreamBuilder(
      stream: topRatedHotelStream,
      builder: (context, AsyncSnapshot snapshot) {
        if (!snapshot.hasData) return Container();

        return ListView.builder(
          scrollDirection: Axis.horizontal,
          shrinkWrap: true,
          itemCount: snapshot.data.docs.length > 5 ? 5 : snapshot.data.docs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = snapshot.data.docs[index];
            return buildHotelCard(ds);
          },
        );
      },
    );
  }

  Widget buildHotelCard(DocumentSnapshot ds) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPage(
              bathroom: ds["Bathroom"],
              desc: ds["HotelDesc"],
              hdtv: ds["HDTV"],
              kitchen: ds["Kitchen"],
              name: ds["HotelName"],
              price: ds["HotelCharges"],
              wifi: ds["WiFi"],
              hotelid: ds.id,
            ),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(left: 20.0, bottom: 5.0),
        child: Material(
          elevation: 2.0,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Image.asset(
                    ds["Image"],
                    width: MediaQuery.of(context).size.width / 1.2,
                    fit: BoxFit.cover,
                    height: 230,
                  ),
                ),
                SizedBox(height: 10.0),
                Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: Row(
                    children: [
                      Text(
                        ds["HotelName"],
                        style: AppWidget.headlinetextstyle(22.0),
                      ),
                      SizedBox(width: MediaQuery.of(context).size.width / 3.5),
                      Text(
                        "\$${ds["HotelCharges"]}",
                        style: AppWidget.headlinetextstyle(25.0),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 5.0),
                Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.blue, size: 30.0),
                      SizedBox(width: 5.0),
                      Text(
                        ds["HotelAddress"],
                        style: AppWidget.normaltextstyle(18.0),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 244, 241, 241),
      body: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with search
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                    child: Image.asset(
                      "images/hotel1.jpg",
                      width: MediaQuery.of(context).size.width,
                      height: 280,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.only(top: 50.0, left: 20.0),
                    width: MediaQuery.of(context).size.width,
                    height: 280,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(97, 0, 0, 0),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 30.0),
                        Text(
                          "Hey, $name! Tell us where you want to go",
                          style: AppWidget.whitetextstyle(24.0),
                        ),
                        SizedBox(height: 20.0),
                        Container(
                          padding: EdgeInsets.only(bottom: 5.0, top: 5.0),
                          margin: EdgeInsets.only(right: 20.0),
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(103, 255, 255, 255),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: TextField(
                            controller: searchcontroller,
                            onChanged: (value) {
                              initiateSearch(value.toUpperCase());
                            },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              prefixIcon: search
                                  ? GestureDetector(
                                onTap: () {
                                  searchcontroller.text = "";
                                  search = false;
                                  setState(() {});
                                },
                                child: Icon(Icons.close, color: Colors.white),
                              )
                                  : Icon(Icons.search, color: Colors.white),
                              hintText: "Search Hotels..",
                              hintStyle: AppWidget.whitetextstyle(20.0),
                            ),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.0),


              search
                  ? ListView(
                padding: EdgeInsets.only(left: 10.0, right: 10.0),
                primary: false,
                shrinkWrap: true,
                children: tempSearchStore.map((element) {
                  return buildResultCard(element);
                }).toList(),
              )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Rated Hotels Section
                  Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 28.0),
                        SizedBox(width: 8.0),
                        Text(
                          "Top Rated Hotels",
                          style: AppWidget.headlinetextstyle(22.0),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.0),
                  Container(height: 330, child: topRatedHotels()),

                  SizedBox(height: 30.0),

                  // All Hotels Section
                  Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: Text(
                      "Explore All Hotels",
                      style: AppWidget.headlinetextstyle(22.0),
                    ),
                  ),
                  SizedBox(height: 20.0),
                  Container(height: 330, child: allHotels()),

                  SizedBox(height: 50.0),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget buildResultCard(data) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPage(
              bathroom: data["Bathroom"],
              desc: data["HotelDesc"],
              hdtv: data["HDTV"],
              kitchen: data["Kitchen"],
              name: data["HotelName"],
              price: data["HotelCharges"],
              wifi: data["WiFi"],
              hotelid: data["Id"],
            ),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 15.0, left: 10.0, right: 10.0),
        child: Material(
          elevation: 3.0,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: EdgeInsets.all(15.0),
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    "images/hotel2.jpg",
                    height: 80,
                    width: 80,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: 15.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data["HotelName"],
                        style: AppWidget.headlinetextstyle(20.0),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 5.0),
                      Text(
                        "\$${data["HotelCharges"]} per night",
                        style: AppWidget.normaltextstyle(18.0),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 25.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}