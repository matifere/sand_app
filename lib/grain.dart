import 'dart:math';
import 'package:flutter/material.dart';

class Grain {
  Offset pos;
  bool isActive;
  final Color color;

  Grain(this.pos, {this.isActive = true})
      : color = Color.fromARGB(
          255,
          193 + Random().nextInt(30),
          186 + Random().nextInt(30),
          100 + Random().nextInt(50),
        );
}

