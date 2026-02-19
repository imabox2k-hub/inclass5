import 'package:flutter/material.dart';
import 'dart:async'; // Needed for Timer

void main() {
  runApp(MaterialApp(home: DigitalPetApp()));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  // --- State Variables ---
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 100; // Part 2: Energy Bar

  // For Win condition: track how long happiness has been above 80
  int _happySeconds = 0;
  bool _gameOver = false;
  bool _gameWon = false;

  // For name input
  final TextEditingController _nameController = TextEditingController();

  // For Part 2: Activity dropdown
  String _selectedActivity = "Play";
  final List<String> _activities = ["Play", "Run", "Sleep"];

  // Timers
  Timer? _hungerTimer;
  Timer? _winCheckTimer;

  @override
  void initState() {
    super.initState();

    // Auto-increase hunger every 30 seconds (Part 1)
    _hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (!_gameOver && !_gameWon) {
        setState(() {
          _updateHunger();
        });
      }
    });

    // Check win condition every second
    _winCheckTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!_gameOver && !_gameWon) {
        setState(() {
          if (happinessLevel > 80) {
            _happySeconds++;
            // Win if happiness > 80 for 3 minutes (180 seconds)
            if (_happySeconds >= 180) {
              _gameWon = true;
            }
          } else {
            // Reset counter if happiness drops below 80
            _happySeconds = 0;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    // Cancel timers to avoid memory leaks when leaving the screen
    _hungerTimer?.cancel();
    _winCheckTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  // --- Part 1: Mood Color ---
  Color _moodColor() {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  // --- Part 1: Mood Text + Emoji ---
  String _moodText() {
    if (happinessLevel > 70) {
      return "Happy 😄";
    } else if (happinessLevel >= 30) {
      return "Neutral 😐";
    } else {
      return "Unhappy 😢";
    }
  }

  // --- Clamp helper: keeps a value between min and max ---
  int _clamp(int value, int min, int max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  // --- Game Over check ---
  void _checkLossCondition() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _gameOver = true;
    }
  }

  void _playWithPet() {
    setState(() {
      happinessLevel = _clamp(happinessLevel + 10, 0, 100);
      _updateHunger();
      _checkLossCondition();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel = _clamp(hungerLevel - 10, 0, 100);
      _updateHappiness();
      _checkLossCondition();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel = _clamp(happinessLevel - 20, 0, 100);
    } else {
      happinessLevel = _clamp(happinessLevel + 10, 0, 100);
    }
  }

  void _updateHunger() {
    hungerLevel = _clamp(hungerLevel + 5, 0, 100);
    if (hungerLevel >= 100) {
      happinessLevel = _clamp(happinessLevel - 20, 0, 100);
    }
  }

  // --- Part 2: Do Activity ---
  void _doActivity() {
    setState(() {
      if (_selectedActivity == "Play") {
        happinessLevel = _clamp(happinessLevel + 10, 0, 100);
        energyLevel = _clamp(energyLevel - 15, 0, 100);
        hungerLevel = _clamp(hungerLevel + 5, 0, 100);
      } else if (_selectedActivity == "Run") {
        happinessLevel = _clamp(happinessLevel + 5, 0, 100);
        energyLevel = _clamp(energyLevel - 25, 0, 100);
        hungerLevel = _clamp(hungerLevel + 10, 0, 100);
      } else if (_selectedActivity == "Sleep") {
        energyLevel = _clamp(energyLevel + 40, 0, 100);
        hungerLevel = _clamp(hungerLevel + 10, 0, 100);
      }
      _checkLossCondition();
    });
  }

  // --- Reset Game ---
  void _resetGame() {
    setState(() {
      petName = "Your Pet";
      happinessLevel = 50;
      hungerLevel = 50;
      energyLevel = 100;
      _happySeconds = 0;
      _gameOver = false;
      _gameWon = false;
      _nameController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet 🐾'),
        backgroundColor: _moodColor(),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- Win Screen ---
                if (_gameWon) ...[
                  Text(
                    '🏆 You Win! 🏆',
                    style: TextStyle(
                      fontSize: 30,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your pet is super happy!',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _resetGame,
                    child: Text('Play Again'),
                  ),
                ]
                // --- Game Over Screen ---
                else if (_gameOver) ...[
                  Text(
                    '💀 Game Over 💀',
                    style: TextStyle(
                      fontSize: 30,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your pet was too hungry and unhappy!',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _resetGame,
                    child: Text('Try Again'),
                  ),
                ]
                // --- Normal Game Screen ---
                else ...[
                  // --- Part 1: Name Customization ---
                  Text('Name Your Pet:', style: TextStyle(fontSize: 16)),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'Enter pet name...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          if (_nameController.text.isNotEmpty) {
                            setState(() {
                              petName = _nameController.text;
                            });
                          }
                        },
                        child: Text('Set Name'),
                      ),
                    ],
                  ),

                  SizedBox(height: 24),

                  // --- Pet Name Display ---
                  Text(
                    'Name: $petName',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 16),

                  // --- Part 1: Pet Image with ColorFiltered ---
                  ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      _moodColor(),
                      BlendMode.modulate,
                    ),
                    child: Image.asset(
                      'assets/pet_image.jpg',
                      width: 150,
                      height: 150,
                    ),
                  ),

                  SizedBox(height: 8),

                  // --- Part 1: Mood Indicator ---
                  Text(_moodText(), style: TextStyle(fontSize: 24)),

                  SizedBox(height: 16),

                  // --- Stats ---
                  Text(
                    'Happiness: $happinessLevel / 100',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: happinessLevel / 100,
                    color: Colors.pink,
                    backgroundColor: Colors.grey[300],
                    minHeight: 10,
                  ),

                  SizedBox(height: 12),

                  Text(
                    'Hunger: $hungerLevel / 100',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: hungerLevel / 100,
                    color: Colors.orange,
                    backgroundColor: Colors.grey[300],
                    minHeight: 10,
                  ),

                  SizedBox(height: 12),

                  // --- Part 2: Energy Bar ---
                  Text(
                    'Energy: $energyLevel / 100',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: energyLevel / 100,
                    color: Colors.blue,
                    backgroundColor: Colors.grey[300],
                    minHeight: 10,
                  ),

                  SizedBox(height: 8),
                  Text(
                    'Happy time: ${_happySeconds}s / 180s needed to win',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),

                  SizedBox(height: 24),

                  // --- Basic Buttons ---
                  ElevatedButton(
                    onPressed: _playWithPet,
                    child: Text('Play with Your Pet 🎾'),
                  ),
                  SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _feedPet,
                    child: Text('Feed Your Pet 🍖'),
                  ),

                  SizedBox(height: 24),

                  // --- Part 2: Activity Dropdown ---
                  Text('Choose an Activity:', style: TextStyle(fontSize: 16)),
                  SizedBox(height: 8),
                  DropdownButton<String>(
                    value: _selectedActivity,
                    items: _activities.map((activity) {
                      return DropdownMenuItem(
                        value: activity,
                        child: Text(activity),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedActivity = value!;
                      });
                    },
                  ),
                  SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _doActivity,
                    child: Text('Do Activity ⚡'),
                  ),
                ], // end normal game screen
              ],
            ),
          ),
        ),
      ),
    );
  }
}
