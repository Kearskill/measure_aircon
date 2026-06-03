import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../models/device.dart';

class DeviceCard extends StatelessWidget {
final Device device;

  const DeviceCard({
    super.key,
    required this.device,
  });

    Future<void> updateField(
      String field,
      dynamic value,
    ) async {
      await FirebaseFirestore.instance
      .collection('devices')
      .doc(device.id)
      .update({
        field: value,
      });   
    }

    @override
    Widget build(BuildContext context) {
      return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          device.type,
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: device.online
                          ? Colors.green.shade50
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 10,
                          color: device.online
                              ? Colors.green
                              : Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          device.online ? 'Online' : 'Offline',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: device.online
                                ? Colors.green
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (device.hasPower)
                SwitchListTile(
                  title: const Text('Power'),
                  value: device.power ?? false,
                  onChanged: device.online
                      ? (v) => updateField(
                          'power',
                          v,
                        )
                      : null,
                ),

              if (device.hasBrightness)
                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Brightness ${device.brightness?.toInt() ?? 0}%',
                    ),
                    Slider(
                      value:
                          device.brightness ?? 0,
                      min: 0,
                      max: 100,
                      onChanged: device.online
                          ? (v) => updateField(
                              'brightness',
                              v,
                            )
                          : null,
                    ),
                  ],
                ),

              if (device.hasTemperature)
                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Target ${device.temperature?.toInt() ?? 24}°C',
                    ),
                    Slider(
                      value:
                          device.temperature ?? 24,
                      min: 16,
                      max: 30,
                      onChanged: device.online
                          ? (v) => updateField(
                              'temperature',
                              v,
                            )
                          : null,
                    ),
                  ],
                ),

              if (device.currentTemperature != null)
                Text(
                  'Current Room Temp: ${device.currentTemperature}°C',
                ),

              if (device.mode != null)
                Text(
                  'Mode: ${device.mode}',
                ),
            ],
          ),
        ),
      );
  }
}
