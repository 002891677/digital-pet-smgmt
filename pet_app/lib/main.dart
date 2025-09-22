// In-Class Activity #5 — Digital Pet with State Management
// Name(s): Murali Maddineni (add classmate you consulted with, if any)
// Repo: (paste your GitHub URL here)
// Note: Uses ColorFiltered for mood tint; StatefulWidget + setState for state mgmt.

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const PetApp());

class PetApp extends StatelessWidget {
  const PetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digital Pet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const DigitalPetApp(),
    );
  }
}

enum Activity { play, walk, train, nap }

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});
  @override
  State<DigitalPetApp> createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  // --- Core state (assignment spec) ---
  String petName = "";
  int happiness = 50; // 0..100
  int hunger = 50;    // 0..100

  // --- Part (2) extras ---
  int energy = 70; // 0..100
  Activity selected = Activity.play;

  // --- Timers / tracking ---
  Timer? hungerTimer;
  int winSeconds = 0; // need 180s with happiness>=80

  // --- Name entry UI ---
  final _nameCtrl = TextEditingController();
  bool nameLocked = false;

  @override
  void initState() {
    super.initState();
    // Hunger increases every 30s (assignment spec)
    hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _incHunger(5); // gentle tick
      _checkWinLoss();
    });
  }

  @override
  void dispose() {
    hungerTimer?.cancel();
    _nameCtrl.dispose();
    super.dispose();
  }

  // --- Mood color for ColorFiltered (happy/neutral/unhappy) ---
  Color _moodColor() {
    if (happiness > 70) return Colors.green;
    if (happiness >= 30) return Colors.yellow;
    return Colors.red;
  }

  String _moodText() {
    if (happiness > 70) return 'Happy 😊';
    if (happiness >= 30) return 'Neutral 😐';
    return 'Unhappy ☹️';
  }

  // --- Utility: clamp to 0..100 ---
  int _clamp(int v) => max(0, min(100, v));

  void _incHappiness(int delta) => setState(() => happiness = _clamp(happiness + delta));
  void _incHunger(int delta)    => setState(() => hunger    = _clamp(hunger + delta));
  void _incEnergy(int delta)    => setState(() => energy    = _clamp(energy + delta));

  // --- Provided actions from brief (play / feed), adapted ---
  void _playWithPet() {
    _incHappiness(10);
    _incHunger(5);
    _incEnergy(-10);
    _checkWinLoss();
  }

  void _feedPet() {
    _incHunger(-15);
    // Well-fed pets are happier
    _incHappiness(hunger < 30 ? -5 : 5);
    _incEnergy(5);
    _checkWinLoss();
  }

  // --- Activity selector effects (Part 2) ---
  void _doActivity() {
    switch (selected) {
      case Activity.play:
        _incHappiness(12);
        _incEnergy(-12);
        _incHunger(6);
        break;
      case Activity.walk:
        _incHappiness(8);
        _incEnergy(-8);
        _incHunger(4);
        break;
      case Activity.train:
        _incHappiness(6);
        _incEnergy(-14);
        _incHunger(6);
        break;
      case Activity.nap:
        _incEnergy(16);
        _incHappiness(2);
        // Napping doesn’t increase hunger much
        _incHunger(2);
        break;
    }
    _checkWinLoss();
  }

  // --- Win / Loss rules ---
  void _checkWinLoss() {
    // Win: happiness >= 80 for 3 minutes (180s)
    if (happiness >= 80) {
      winSeconds += 30; // called every action or 30s tick
    } else {
      winSeconds = 0;
    }
    if (winSeconds >= 180) {
      _showDialog('🎉 You Win!', 'Your pet stayed very happy for 3 minutes!');
      winSeconds = 0;
    }
    // Loss: hunger==100 AND happiness<=10
    if (hunger >= 100 && happiness <= 10) {
      _showDialog('Game Over 💀', 'Your pet is starving and sad. Feed & cheer them up!');
    }
  }

  void _showDialog(String title, String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  // --- Reset everything ---
  void _reset() {
    setState(() {
      petName = "";
      _nameCtrl.clear();
      nameLocked = false;
      happiness = 50;
      hunger = 50;
      energy = 70;
      winSeconds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final moodColor = _moodColor();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Pet'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reset),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // ---- Name entry / lock-in ----
            if (!nameLocked) ...[
              const Text('Name your pet:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        hintText: 'e.g., Pixel',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        petName = _nameCtrl.text.trim().isEmpty ? 'Your Pet' : _nameCtrl.text.trim();
                        nameLocked = true;
                      });
                    },
                    child: const Text('Set'),
                  ),
                ],
              ),
              const Divider(height: 28),
            ] else ...[
              Text('Name: $petName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
            ],

            // ---- Pet image with mood tint (ColorFiltered) ----
            Center(
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(moodColor, BlendMode.modulate),
                child: Image.asset(
                  'assets/pet.png',
                  width: 160,
                  height: 160,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(child: Text('Mood: ${_moodText()}', style: const TextStyle(fontSize: 16))),

            const SizedBox(height: 16),

            // ---- Bars ----
            _StatBar(label: 'Happiness', value: happiness, color: Colors.green),
            const SizedBox(height: 8),
            _StatBar(label: 'Hunger', value: hunger, color: Colors.orange),
            const SizedBox(height: 8),
            _StatBar(label: 'Energy', value: energy, color: Colors.blue),

            const SizedBox(height: 16),

            // ---- Actions: play/feed (spec) ----
            Row(
              children: [
                Expanded(child: FilledButton(onPressed: _playWithPet, child: const Text('Play'))),
                const SizedBox(width: 12),
                Expanded(child: OutlinedButton(onPressed: _feedPet, child: const Text('Feed'))),
              ],
            ),

            const SizedBox(height: 16),

            // ---- Activity selector (Part 2) ----
            Row(
              children: [
                const Text('Choose activity: '),
                const SizedBox(width: 8),
                DropdownButton<Activity>(
                  value: selected,
                  onChanged: (v) => setState(() => selected = v!),
                  items: Activity.values.map((a) {
                    final label = switch (a) {
                      Activity.play => 'Play',
                      Activity.walk => 'Walk',
                      Activity.train => 'Train',
                      Activity.nap => 'Nap',
                    };
                    return DropdownMenuItem(value: a, child: Text(label));
                  }).toList(),
                ),
                const Spacer(),
                FilledButton.tonal(onPressed: _doActivity, child: const Text('Do Activity')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(label)),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 12,
              backgroundColor: color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('$value'),
      ],
    );
  }
}
