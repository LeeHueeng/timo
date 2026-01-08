import 'package:flutter/material.dart';

class Goal {
  Goal({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.isActive,
  });

  final String id;
  final String name;

  /// e.g. "#A8E6CF"
  final String colorHex;
  final bool isActive;

  Color get color {
    final hex = colorHex.replaceAll('#', '');
    final value = int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
    return Color(value);
  }

  Goal copyWith({String? name, String? colorHex, bool? isActive}) {
    return Goal(
      id: id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorHex': colorHex,
    'isActive': isActive,
  };

  static Goal fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'] as String,
      name: json['name'] as String,
      colorHex: json['colorHex'] as String,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }
}
