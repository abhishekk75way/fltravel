import 'package:flutter/material.dart';

class TripScreen extends StatelessWidget {
  final String tripId;
  const TripScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trip")),
      body: const Center(child: Text("Calendar synced itinerary here")),
    );
  }
}
