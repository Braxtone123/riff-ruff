import 'package:flutter/material.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Help Center"),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          FAQItem(
            question: "How do I track my parcel?",
            answer:
                "Go to the Home Screen → Enter your Tracking ID → Tap TRACK. "
                "Your parcel location and status will be shown instantly.",
          ),
          FAQItem(
            question: "Why is my parcel not showing?",
            answer:
                "Ensure you entered the correct Tracking ID. If the problem "
                "persists, contact support.",
          ),
          FAQItem(
            question: "How long does delivery take?",
            answer:
                "Most parcels arrive within 24–72 hours depending on the route.",
          ),
          FAQItem(
            question: "How do I report a lost or damaged parcel?",
            answer:
                "Use the contact options in the Support section to report any issues.",
          ),
          FAQItem(
            question: "How do I add a new parcel?",
            answer:
                "Go to the Add Parcel screen and fill in sender, receiver, and parcel details.",
          ),
        ],
      ),
    );
  }
}

class FAQItem extends StatelessWidget {
  final String question;
  final String answer;

  const FAQItem({
    required this.question,
    required this.answer,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              answer,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}