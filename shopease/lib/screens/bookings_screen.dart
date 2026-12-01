import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_image.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.black),
        title: Text("My Orders",
            style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
      ),
      body: Consumer<CartProvider>(builder: (c, prov, _) {
        if (prov.bookings.isEmpty) {
          return Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                Icon(Icons.receipt_long, size: 60, color: Colors.grey[300]),
                SizedBox(height: 10),
                Text("No bookings yet", style: TextStyle(color: Colors.grey)),
                SizedBox(height: 10),
                Text("Your orders will appear here",
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
              ]));
        }
        return ListView.builder(
          padding: EdgeInsets.all(12),
          itemCount: prov.bookings.length,
          itemBuilder: (c, i) {
            final b = prov.bookings[i];
            return Container(
              margin: EdgeInsets.only(bottom: 12),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[200]!)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(b.id,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                  color: b.status == 'Cancelled'
                                      ? Colors.red[100]
                                      : Colors.green[100],
                                  borderRadius: BorderRadius.circular(20)),
                              child: Text(b.status,
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: b.status == 'Cancelled'
                                          ? Colors.red
                                          : Colors.green,
                                      fontWeight: FontWeight.bold))),
                        ]),
                    SizedBox(height: 6),
                    Text(
                        "Date: ${b.date} | Total: ₹${b.total.toStringAsFixed(2)} | ${b.customer['name']}",
                        style:
                            TextStyle(fontSize: 11, color: Colors.grey[700])),
                    Divider(),
                    ...b.items.map((it) => Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Row(children: [
                          ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: ProductImage(
                                  product: it.product,
                                  width: 35,
                                  height: 35,
                                  fit: BoxFit.cover)),
                          SizedBox(width: 8),
                          Expanded(
                              child: Text(
                                  "${it.product.title}${it.variant == null ? '' : ' (${it.variant})'} x ${it.qty}",
                                  style: TextStyle(fontSize: 11))),
                          Text("₹${(it.product.price * it.qty).toStringAsFixed(2)}",
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.bold)),
                        ]))),
                    SizedBox(height: 8),
                    Row(children: [
                      Expanded(
                          child: OutlinedButton(
                              onPressed: () {
                                showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                          title: Text("Booking Details",
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold)),
                                          content: SingleChildScrollView(
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                Text("ID: ${b.id}"),
                                                Text(
                                                    "Name: ${b.customer['name']}"),
                                                Text(
                                                    "Phone: ${b.customer['phone']}"),
                                                Text(
                                                    "Address: ${b.customer['address']}, ${b.customer['city']}, ${b.customer['state']}"),
                                                Text(
                                                    "PIN: ${b.customer['pin']}"),
                                                Text(
                                                    "Payment: ${b.paymentMethod}"),
                                                if (b.couponCode != null)
                                                  Text(
                                                      "Coupon: ${b.couponCode}"),
                                                Divider(),
                                                Text(
                                                    "Subtotal: ₹${b.subtotal.toStringAsFixed(2)}"),
                                                Text(
                                                    "Discount: ₹${b.discount.toStringAsFixed(2)}"),
                                                Text(
                                                    "Delivery: ₹${b.delivery.toStringAsFixed(2)}"),
                                                Text(
                                                    "Total: ₹${b.total.toStringAsFixed(2)}",
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ])),
                                          actions: [
                                            TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: Text("Close"))
                                          ],
                                        ));
                              },
                              child: Text("View Details",
                                  style: TextStyle(fontSize: 11)))),
                      SizedBox(width: 8),
                      if (b.status != 'Cancelled')
                        Expanded(
                            child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red),
                                onPressed: () => prov.cancelBooking(i),
                                child: Text("Cancel",
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 11)))),
                    ]),
                  ]),
            );
          },
        );
      }),
    );
  }
}
