import 'package:flutter/material.dart';

class Device {
  final String id;
  final String name;
  final String type;

  final bool online;

  final bool hasPower;
  final bool hasBrightness;
  final bool hasTemperature;

  final bool? power;
  final double? brightness;
  final double? temperature;

  final String? mode;
  final double? currentTemperature;

  Device({
    required this.id,
    required this.name,
    required this.type,
    required this.online,
    required this.hasPower,
    required this.hasBrightness,
    required this.hasTemperature,
    this.power,
    this.brightness,
    this.temperature,
    this.mode,
    this.currentTemperature,
  });

  factory Device.fromFirestore(
    String id,
    Map<String, dynamic> data,
    ) {
    return Device(
      id: id,
      name: data['name'] ?? '',
      type: data['type'] ?? '',
      online: data['online'] ?? false,


      hasPower: data['hasPower'] ?? false,
      hasBrightness: data['hasBrightness'] ?? false,
      hasTemperature: data['hasTemperature'] ?? false,

      power: data['power'],
      brightness: data['brightness']?.toDouble(),
      temperature: data['temperature']?.toDouble(),

      mode: data['mode'],
      currentTemperature:
      data['currentTemperature']?.toDouble(),
    );

  }
}
