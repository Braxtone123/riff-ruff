import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({Key? key}) : super(key: key);

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final TextEditingController trackingController = TextEditingController();
  Map<String, dynamic>? parcelData;
  GoogleMapController? mapController;
  Marker? parcelMarker;

  Stream<QuerySnapshot> pendingParcelsStream = FirebaseFirestore.instance
      .collection('parcels')
      .where('status', isEqualTo: 'Pending')
      .snapshots();

  void trackParcel([String? trackingId]) {
    final id = trackingId ?? trackingController.text.trim();
    if (id.isEmpty) return;

    FirebaseFirestore.instance.collection("parcels").doc(id).snapshots().listen(
      (doc) {
        if (!mounted) return;

        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>?;

          if (data == null) return;

          setState(() {
            parcelData = data;
          });

          // Validate location field before using it
          final loc = data['location'];

          if (loc == null ||
              loc['latitude'] == null ||
              loc['longitude'] == null) {
            // No location yet
            setState(() {
              parcelMarker = null;
            });
            return;
          }

          // Convert safely
          final double? lat = (loc['latitude'] as num?)?.toDouble();
          final double? lng = (loc['longitude'] as num?)?.toDouble();

          if (lat == null || lng == null) {
            setState(() {
              parcelMarker = null;
            });
            return;
          }

          final LatLng latLng = LatLng(lat, lng);

          setState(() {
            parcelMarker = Marker(
              markerId: const MarkerId('parcel'),
              position: latLng,
              infoWindow: const InfoWindow(title: 'Parcel Location'),
            );
          });

          mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(latLng, 15),
          );
        } else {
          setState(() {
            parcelData = null;
            parcelMarker = null;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Parcel not found')),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    trackingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Tracking")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            StreamBuilder<QuerySnapshot>(
              stream: pendingParcelsStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const SizedBox();
                }

                final docs = snapshot.data!.docs;

                return SizedBox(
                  height: 50,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final data =
                          docs[index].data() as Map<String, dynamic>? ?? {};
                      final id = data['trackingId'] ?? docs[index].id;

                      return ActionChip(
                        label: Text(id),
                        onPressed: () {
                          trackingController.text = id;
                          trackParcel(id);
                        },
                        backgroundColor: Colors.blue.shade100,
                        labelStyle: const TextStyle(color: Colors.blue),
                      );
                    },
                  ),
                );
              },
            ),

            const SizedBox(height: 10),

            TextField(
              controller: trackingController,
              decoration: InputDecoration(
                hintText: "Enter Tracking ID",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => trackParcel(),
                ),
              ),
            ),

            const SizedBox(height: 20),

            parcelData == null
                ? const Expanded(
                        child: Center(
                          child: Text("Enter a tracking ID to start tracking"),
                        ),
                      )
                : Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Sender: ${parcelData!['sender'] ?? 'N/A'}"),
                            Text("Receiver: ${parcelData!['receiver'] ?? 'N/A'}"),
                            Text("Status: ${parcelData!['status'] ?? 'N/A'}"),
                            const SizedBox(height: 10),

                            Expanded(
                              child: GoogleMap(
                                initialCameraPosition:
                                    const CameraPosition(
                                  target: LatLng(0, 0),
                                  zoom: 2,
                                ),
                                markers: parcelMarker != null
                                    ? {parcelMarker!}
                                    : {},
                                onMapCreated: (controller) {
                                  mapController = controller;
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
          ],
        ),
      ),
    );
  }
}
