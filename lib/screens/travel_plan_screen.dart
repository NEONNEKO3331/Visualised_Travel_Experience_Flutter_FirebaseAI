import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/travel_plan.dart';
import '../services/image_service.dart';
import '../services/ai_service.dart';
import 'result_screen.dart';

class TravelPlanScreen extends StatefulWidget {
  const TravelPlanScreen({super.key});

  @override
  State<TravelPlanScreen> createState() => _TravelPlanScreenState();
}

class _TravelPlanScreenState extends State<TravelPlanScreen> {
  int days = 5;
  int people = 2;
  double budget = 3000;
  String type = "Budget";
  final TextEditingController dest = TextEditingController();
  bool loading = false;

  String buildPosterPrompt() {
    return "A luxurious travel poster for ${dest.text} with $days days, RM ${budget.toInt()} budget, $people participants, $type travel style. Emphasize elegant scenery, warm lighting, vibrant colors, cinematic composition, highly detailed, 8k.";
  }

  Future<void> generate() async {
    if (dest.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a destination")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      // 1. Generate poster with Hugging Face
      final Uint8List posterBytes = await ImageService.generatePoster(buildPosterPrompt());

      // 2. Generate recommendation with Firebase AI (Gemini)
      final Map<String, dynamic> recommendations = await AIService.generateRecommendation(
        destination: dest.text.trim(),
        days: days,
        budget: budget,
        participants: people,
        travelType: type,
      );

      final TravelPlan plan = TravelPlan(
        days: days,
        participants: people,
        budget: budget.toInt(),
        destination: dest.text.trim(),
        travelType: type,
      );

      if (!mounted) return;

      setState(() => loading = false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            posterBytes: posterBytes,
            recommendations: recommendations,
            plan: plan,
          ),
        ),
      );
    } catch (e) {
      setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  Widget stepper(String label, int value, VoidCallback onAdd, VoidCallback onMinus) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
            IconButton(onPressed: onMinus, icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF1A2238))),
            Container(
              width: 56,
              alignment: Alignment.center,
              child: Text("$value", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            IconButton(onPressed: onAdd, icon: const Icon(Icons.add_circle_outline, color: Color(0xFF1A2238))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Planner'),
        leading: const Icon(Icons.flight_takeoff),
        actions: const [Icon(Icons.emoji_events)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.explore, color: Color(0xFF1A2238)),
                SizedBox(width: 8),
                Text('Define your trip', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A2238))),
              ],
            ),
            const SizedBox(height: 6),
            const Text('Set parameters, then generate an AI poster and personalised recommendation.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 14),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Color(0xFF1A2238)),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Trip Duration: $days days', style: const TextStyle(fontWeight: FontWeight.w600))),
                    IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => setState(() => days = (days > 1 ? days - 1 : days))),
                    IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => days = (days < 30 ? days + 1 : days))),
                  ],
                ),
              ),
            ),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.group, color: Color(0xFF1A2238)),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Participants: $people', style: const TextStyle(fontWeight: FontWeight.w600))),
                    IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => setState(() => people = (people > 1 ? people - 1 : people))),
                    IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => people = (people < 20 ? people + 1 : people))),
                  ],
                ),
              ),
            ),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.account_balance_wallet, color: Color(0xFF1A2238)),
                        SizedBox(width: 10),
                        Text('Travel Budget (RM)', style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Slider(
                      value: budget,
                      min: 500,
                      max: 30000,
                      divisions: 59,
                      label: 'RM ${budget.toInt()}',
                      onChanged: (value) => setState(() => budget = value),
                    ),
                    Align(alignment: Alignment.centerRight, child: Text('RM ${budget.toInt()}', style: const TextStyle(fontWeight: FontWeight.w600))),
                  ],
                ),
              ),
            ),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: dest,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.location_on),
                    labelText: 'Destination',
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                    hintText: 'e.g. Kyoto, Penang, Paris',
                  ),
                ),
              ),
            ),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.category, color: Color(0xFF1A2238)),
                    const SizedBox(width: 10),
                    const Text('Type of Travel', style: TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    DropdownButton<String>(
                      value: type,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(value: 'Budget', child: Text('Budget')),
                        DropdownMenuItem(value: 'Mid-Range', child: Text('Mid-Range')),
                        DropdownMenuItem(value: 'Luxury', child: Text('Luxury')),
                      ],
                      onChanged: (v) => setState(() => type = v ?? type),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.auto_awesome),
                label: loading
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Generate AI Poster & Recommendations', style: TextStyle(fontWeight: FontWeight.w600)),
                onPressed: loading ? null : generate,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}