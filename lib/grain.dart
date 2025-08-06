import 'dart:math';
import 'package:flutter/material.dart';

class Grain {
  Offset pos;
  bool isActive;
  final Color color;

  Grain(this.pos, Color baseColor, {this.isActive = true})
      : color = _generateVariant(baseColor);

  static Color _generateVariant(Color base) {
    final rand = Random();
    int r = (base.red + rand.nextInt(30) - 15).clamp(0, 255);
    int g = (base.green + rand.nextInt(30) - 15).clamp(0, 255);
    int b = (base.blue + rand.nextInt(30) - 15).clamp(0, 255);
    return Color.fromARGB(255, r, g, b);
  }
}

