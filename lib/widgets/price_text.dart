import 'package:flutter/material.dart';
import '../utils/extensions.dart';

class PriceText extends StatelessWidget {
  final int value;
  const PriceText({super.key, required this.value});

  @override
  Widget build(BuildContext context) => Text(value.vnd, style: const TextStyle(fontWeight: FontWeight.bold));
}
