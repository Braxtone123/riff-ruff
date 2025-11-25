import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ParcelListScreen extends StatefulWidget {
  const ParcelListScreen({Key? key}) : super(key: key);

  @override
  State<ParcelListScreen> createState() => _ParcelListScreenState();
}

class _ParcelListScreenState extends State<ParcelListScreen> {
  final CollectionReference parcelsRef =
      FirebaseFirestore.instance.collection("parcels");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Parcel List"),
        backgroundColor: Colors.blue,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: parcelsRef.orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No parcels found"));
          }

          final parcels = snapshot.data!.docs;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {}); // simple refresh
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: parcels.length,
              itemBuilder: (context, index) {
                final parcel = parcels[index];
                final data = parcel.data() as Map<String, dynamic>;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text(
                      "${data['sender']} → ${data['receiver']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Tracking ID: ${data['trackingId']}"),
                        Text("Status: ${data['status']}"),
                        if (data['description'] != null &&
                            data['description'] != "")
                          Text("Desc: ${data['description']}"),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
