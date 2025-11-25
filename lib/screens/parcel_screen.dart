import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

class ParcelScreen extends StatefulWidget {
  const ParcelScreen({Key? key}) : super(key: key);

  @override
  State<ParcelScreen> createState() => _ParcelScreenState();
}

class _ParcelScreenState extends State<ParcelScreen> {
  final _formKey = GlobalKey<FormState>();

  final senderController = TextEditingController();
  final receiverController = TextEditingController();
  final senderPhoneController = TextEditingController();
  final receiverPhoneController = TextEditingController();
  final descriptionController = TextEditingController();

  bool isLoading = false;

  /// Generate tracking ID like TRK-AB12CD34EF56
  String generateTrackingId() {
    const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    Random random = Random();
    String randomString =
        List.generate(12, (index) => chars[random.nextInt(chars.length)])
            .join("");
    return "TRK-$randomString";
  }

  Future<void> uploadParcel() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      String trackingId = generateTrackingId();

      await FirebaseFirestore.instance
          .collection("parcels")
          .doc(trackingId)
          .set({
        "trackingId": trackingId,
        "sender": senderController.text.trim(),
        "receiver": receiverController.text.trim(),
        "senderPhone": senderPhoneController.text.trim(),
        "receiverPhone": receiverPhoneController.text.trim(),
        "description": descriptionController.text.trim(),
        "status": "Pending",
        "timestamp": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Parcel uploaded! Tracking ID: $trackingId")),
      );

      senderController.clear();
      receiverController.clear();
      senderPhoneController.clear();
      receiverPhoneController.clear();
      descriptionController.clear();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    senderController.dispose();
    receiverController.dispose();
    senderPhoneController.dispose();
    receiverPhoneController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload Parcel"),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: senderController,
                decoration: const InputDecoration(
                  labelText: "Sender Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter sender name" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: receiverController,
                decoration: const InputDecoration(
                  labelText: "Receiver Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter receiver name" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: senderPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Sender Phone",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter sender phone" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: receiverPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Receiver Phone",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter receiver phone" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Parcel Description",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : uploadParcel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Upload Parcel",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
