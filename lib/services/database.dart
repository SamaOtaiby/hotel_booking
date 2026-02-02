import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods {
  Future addUserInfo(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .set(userInfoMap);
  }

  Future addHotel(Map<String, dynamic> hotelinfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("Hotel")
        .doc(id)
        .set(hotelinfoMap);
  }

  Future<Stream<QuerySnapshot>> getallHotels() async {
    return await FirebaseFirestore.instance.collection("Hotel").snapshots();
  }

  Future addUserBooking(
      Map<String, dynamic> userInfoMap,
      String id,
      String bookid,
      ) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .collection("Booking")
        .doc(bookid)
        .set(userInfoMap);
  }

  Future addHotelOwnerBooking(
      Map<String, dynamic> userInfoMap,
      String id,
      String bookid,
      ) async {
    return await FirebaseFirestore.instance
        .collection("Hotel")
        .doc(id)
        .collection("Booking")
        .doc(bookid)
        .set(userInfoMap);
  }

  Future addUserTransaction(
      Map<String, dynamic> userInfoMap,
      String id,
      ) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .collection("Transaction")
        .add(userInfoMap);
  }

  Future<Stream<QuerySnapshot>> getUserbookings(String id) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .collection("Booking")
        .snapshots();
  }

  Future<Stream<QuerySnapshot>> getUserTransactions(String id) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .collection("Transaction")
        .snapshots();
  }

  Future<Stream<QuerySnapshot>> getUserCityHotel(String city) async {
    return await FirebaseFirestore.instance
        .collection("Hotel")
        .where("HotelCity", isEqualTo: city.toLowerCase())
        .snapshots();
  }

  Future<QuerySnapshot> search(String updatedname) async {
    return await FirebaseFirestore.instance
        .collection("Hotel")
        .where("SearchKey",
        isEqualTo: updatedname.substring(0, 1).toUpperCase())
        .get();
  }

  // FIXED: Get all bookings from all hotels owned by this admin
  Future<List<Map<String, dynamic>>> getAdminbookings(String ownerId) async {
    try {
      // Step 1: Get all hotels owned by this owner
      QuerySnapshot hotelSnapshot = await FirebaseFirestore.instance
          .collection("Hotel")
          .where("Id", isEqualTo: ownerId)
          .get();

      List<Map<String, dynamic>> allBookings = [];

      // Step 2: For each hotel, get all bookings
      for (var hotelDoc in hotelSnapshot.docs) {
        QuerySnapshot bookingSnapshot = await FirebaseFirestore.instance
            .collection("Hotel")
            .doc(hotelDoc.id)
            .collection("Booking")
            .get();

        // Step 3: Add each booking to the list with hotel info
        for (var bookingDoc in bookingSnapshot.docs) {
          Map<String, dynamic> bookingData = bookingDoc.data() as Map<String, dynamic>;
          bookingData['HotelId'] = hotelDoc.id;
          bookingData['BookingId'] = bookingDoc.id;
          allBookings.add(bookingData);
        }
      }

      return allBookings;
    } catch (e) {
      print("Error getting admin bookings: $e");
      return [];
    }
  }

  // Alternative: Get bookings for a specific hotel
  Future<Stream<QuerySnapshot>> getHotelBookings(String hotelId) async {
    return await FirebaseFirestore.instance
        .collection("Hotel")
        .doc(hotelId)
        .collection("Booking")
        .snapshots();
  }

  // Get all hotels owned by a specific owner
  Future<Stream<QuerySnapshot>> getOwnerHotels(String ownerId) async {
    return await FirebaseFirestore.instance
        .collection("Hotel")
        .where("Id", isEqualTo: ownerId)
        .snapshots();
  }

  Future<QuerySnapshot> getUserbyemail(String email) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .where("Email", isEqualTo: email)
        .get();
  }

  Future updateWallet(String id, String walletamount) async {
    return await FirebaseFirestore.instance.collection("users").doc(id).update({
      "Wallet": walletamount,
    });
  }
}