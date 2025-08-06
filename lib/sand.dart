import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sand_app/grain.dart';
import 'package:sand_app/sand_paint.dart';

class Sand extends StatefulWidget {
  const Sand({super.key});

  @override
  State<Sand> createState() => _SandState();
}

class _SandState extends State<Sand> with SingleTickerProviderStateMixin {
  int cols = 250;
  int rows = 150;
  double cellSize = 4;

  late List<List<bool>> grid;

  List<Grain> grains = [];

  late AnimationController _controller;
  double y = 200;

  Color baseColor = Colors.yellow;

  final availableColors = {
    'Yellow': Colors.yellow,
    'Red': Colors.red,
    'Green': Colors.green,
    'Blue': Colors.blue,
    'Black': Colors.black,
    'white': Colors.white,
    'Brown': Colors.brown,
    'Orange': Colors.orange,
    'Purple': Colors.purple,
    'Pink': Colors.pink,
    'Teal': Colors.teal,
    'Grey': Colors.grey,
    'Cyan': Colors.cyan,
    'Indigo': Colors.indigo,
    'Amber': Colors.amber,
    'Lime': Colors.lime,
    'Deep Orange': Colors.deepOrange,
    'Light Blue': Colors.lightBlue,
    'Light Green': Colors.lightGreen,
    'Light Purple': Colors.deepPurple.shade100,
  };

  bool isPaused = true;

  RangeValues grainSpawnRange = const RangeValues(0.4, 0.6);

  @override
  void initState() {
    super.initState();

    grid = List.generate(rows, (_) => List.filled(cols, false));

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _controller.addListener(() {
      if (!isPaused) {
        setState(() {
          addGrain();
          updateGrains();
        });
      }
    });

    _controller.repeat(period: const Duration(milliseconds: 100));
  }

  void resetSimulation() {
    setState(() {
      isPaused = true;

      grains.clear();

      grid = List.generate(rows, (_) => List.filled(cols, false));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool initialized = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sand Simulation',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.orange,
      ),
      backgroundColor: Colors.orangeAccent,
      body: Column(
        children: [
          SizedBox(height: 50),
          Center(
            child: SizedBox(
              width: 300,
              child: DropdownButton<Color>(
                value: baseColor,
                isExpanded: true,
                dropdownColor: baseColor.withOpacity(0.8),
                underline: Container(height: 2, color: Colors.brown),
                borderRadius: BorderRadius.circular(10),
                items: availableColors.entries.map((entry) {
                  return DropdownMenuItem<Color>(
                    value: entry.value,
                    child: Text(
                      entry.key,
                      style: TextStyle(color: entry.value),
                    ),
                  );
                }).toList(),
                onChanged: (Color? newColor) {
                  if (newColor != null) {
                    setState(() {
                      baseColor = newColor;
                    });
                  }
                },
              ),
            ),
          ),
          Center(
            child: SizedBox(
              width: 330,
              child: RangeSlider(
                values: grainSpawnRange,
                onChanged: (RangeValues values) {
                  setState(() {
                    grainSpawnRange = values;
                  });
                },
                activeColor: Colors.brown,
                inactiveColor: Colors.brown.shade100,
              ),
            ),
          ),
          Stack(
            children: [
              Center(
                child: Container(
                  height: 307,
                  width: 307,
                  decoration: BoxDecoration(
                    color: Colors.yellow[200],
                    border: Border.all(color: Colors.brown, width: 5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final height = constraints.maxHeight;

                      if (!initialized) {
                        cellSize = 4;
                        cols = (width ~/ cellSize);
                        rows = (height ~/ cellSize);
                        grid = List.generate(
                          rows,
                          (_) => List.filled(cols, false),
                        );
                        initialized = true;
                      }

                      return Center(
                        child: SizedBox(
                          width: cols * cellSize,
                          height: rows * cellSize,
                          child: CustomPaint(painter: SandPaint(grains)),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Center(
                child: Container(
                  height: 305,
                  width: 302,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    border: Border.all(color: Colors.brown, width: 10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'reset',
            backgroundColor: Colors.red,
            onPressed: resetSimulation,
            child: const Icon(Icons.restart_alt),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'pause',
            backgroundColor: Colors.brown,
            onPressed: () {
              setState(() {
                isPaused = !isPaused;
              });
            },
            child: Icon(isPaused ? Icons.play_arrow : Icons.pause),
          ),
        ],
      ),
    );
  }

  void updateGrains() {
    List<Grain> newGrains = [];

    for (final grain in grains) {
      if (!grain.isActive) {
        newGrains.add(grain);
        continue;
      }

      int x = (grain.pos.dx ~/ cellSize).clamp(0, cols - 1);
      int y = (grain.pos.dy ~/ cellSize).clamp(0, rows - 2);

      bool moved = false;

      if (y + 1 < rows && !grid[y + 1][x]) {
        grid[y][x] = false;
        grid[y + 1][x] = true;
        grain.pos = Offset(x * cellSize, (y + 1) * cellSize);
        moved = true;
      } else if (x > 0 && !grid[y + 1][x - 1]) {
        grid[y][x] = false;
        grid[y + 1][x - 1] = true;
        grain.pos = Offset((x - 1) * cellSize, (y + 1) * cellSize);
        moved = true;
      } else if (x < cols - 1 && !grid[y + 1][x + 1]) {
        grid[y][x] = false;
        grid[y + 1][x + 1] = true;
        grain.pos = Offset((x + 1) * cellSize, (y + 1) * cellSize);
        moved = true;
      }

      if (!moved) {
        grain.isActive = false;
      }

      newGrains.add(grain);
    }

    grains = newGrains;
  }

  void addGrain() {
    int min = (grainSpawnRange.start * cols).toInt().clamp(0, cols - 1);
    int max = (grainSpawnRange.end * cols).toInt().clamp(0, cols - 1);

    int col = Random().nextInt(max - min + 1) + min;

    if (!grid[0][col]) {
      grid[0][col] = true;
      grains.add(Grain(Offset(col * cellSize, 0), baseColor));
    }
  }
}
