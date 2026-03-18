import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/travel_plan.dart';

class ResultScreen extends StatelessWidget {
  final Uint8List posterBytes;
  final Map<String, dynamic> recommendations;
  final TravelPlan plan;

  const ResultScreen({
    super.key,
    required this.posterBytes,
    required this.recommendations,
    required this.plan,
  });

  @override
  Widget build(BuildContext context) {
    final jsonText = const JsonEncoder.withIndent('  ').convert(recommendations);
    final activities = recommendations['topActivities'] as List? ?? [];
    final quickTips = recommendations['quickTips'] ?? 'No tips available';
    final estimated = recommendations['estimatedCost'] ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Trip Results')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.destination, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${plan.days} days · RM ${plan.budget} · ${plan.participants} people', style: const TextStyle(color: Colors.black54)),
                  ],
                ),
                const CircleAvatar(
                  backgroundColor: Color(0xFF1A2238),
                  child: Icon(Icons.travel_explore, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(posterBytes, fit: BoxFit.cover, width: double.infinity, height: 260),
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Recommended Activities', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    ...activities.take(5).map((a) => Row(
                          children: [
                            const Icon(Icons.check_circle_outline, size: 16, color: Color(0xFF1A2238)),
                            const SizedBox(width: 6),
                            Expanded(child: Text('$a', style: const TextStyle(fontSize: 14))),
                          ],
                        )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              height: 230,
              child: PageView(
                children: [
                  Card(
                    color: const Color(0xFF1A2238),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.lightbulb, color: Colors.amber),
                              SizedBox(width: 6),
                              Text('Quick Travel Tips', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Text(quickTips, style: const TextStyle(color: Colors.white, fontSize: 14)),
                            ),
                          ),
                          Text('Est. Cost: RM $estimated', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.code, color: Color(0xFF1A2238)),
                              SizedBox(width: 6),
                              Text('JSON Output', style: TextStyle(color: Color(0xFF1A2238), fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Text(jsonText, style: const TextStyle(fontSize: 12, color: Colors.black87)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text('Slide right to view JSON', style: TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}