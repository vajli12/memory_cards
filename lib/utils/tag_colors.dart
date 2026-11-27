import 'package:flutter/material.dart';

Color tagColor(String tag) {
  const colors = {
    'Travel': Colors.blue,
    'Food': Colors.orange,
    'Erasmus': Colors.purple,
    'Ideas': Colors.green,
    'Culture': Colors.red,
    'Other': Colors.grey,
  };
  return colors[tag] ?? Colors.grey;
}