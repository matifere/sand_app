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

  RangeValues grainSpawnRange = const RangeValues(
    0.4,
    0.6,
  ); // entre 40% y 60% del ancho

  @override
  void initState() {
    super.initState();

    grid = List.generate(rows, (_) => List.filled(cols, false));

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _controller.addListener(() {
      setState(() {
        addGrain();
        updateGrains();
      });
    });

    _controller.repeat(period: const Duration(milliseconds: 100));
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
      grains.add(Grain(Offset(col * cellSize, 0)));
    }
  }
}
