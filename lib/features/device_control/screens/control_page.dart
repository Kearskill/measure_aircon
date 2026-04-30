// lib\features\device_control\screens\control_page.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// --- Models ---

class DeviceControls {
  bool? power;
  double? brightness;
  double? temperature;
  double? speed;

  DeviceControls({this.power, this.brightness, this.temperature, this.speed});

  DeviceControls copyWith({
    bool? power,
    double? brightness,
    double? temperature,
    double? speed,
  }) {
    return DeviceControls(
      power: power ?? this.power,
      brightness: brightness ?? this.brightness,
      temperature: temperature ?? this.temperature,
      speed: speed ?? this.speed,
    );
  }
}

class Device {
  final String id;
  final String name;
  final String type;
  final String status;
  final String lastSeen;
  final IconData icon;
  final DeviceControls controls;

  Device({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.lastSeen,
    required this.icon,
    required this.controls,
  });

  Device copyWith({DeviceControls? controls}) {
    return Device(
      id: id,
      name: name,
      type: type,
      status: status,
      lastSeen: lastSeen,
      icon: icon,
      controls: controls ?? this.controls,
    );
  }
}

class CommandLog {
  final String time;
  final String device;
  final String action;

  CommandLog({required this.time, required this.device, required this.action});
}

// --- Main Page Widget ---

class ControlPage extends StatefulWidget {
  const ControlPage({super.key});

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  // Initial State Data
  late List<Device> devices;
  late List<CommandLog> commandHistory;

  @override
  void initState() {
    super.initState();
    devices = [
      Device(
        id: 'light-001',
        name: 'Main Lighting',
        type: 'Smart Light',
        status: 'online',
        lastSeen: 'Just now',
        icon: Icons.lightbulb_outline,
        controls: DeviceControls(power: true, brightness: 75),
      ),
      Device(
        id: 'hvac-001',
        name: 'HVAC System',
        type: 'Climate Control',
        status: 'online',
        lastSeen: '2 min ago',
        icon: Icons.air, // Closest to Fan
        controls: DeviceControls(power: true, temperature: 22, speed: 60),
      ),
      Device(
        id: 'thermo-001',
        name: 'Temperature Sensor',
        type: 'Sensor',
        status: 'online',
        lastSeen: 'Just now',
        icon: Icons.thermostat,
        controls: DeviceControls(), // No controls
      ),
      Device(
        id: 'light-002',
        name: 'Outdoor Lights',
        type: 'Smart Light',
        status: 'offline',
        lastSeen: '1 hour ago',
        icon: Icons.wb_sunny_outlined, // Closest to Sun
        controls: DeviceControls(power: false, brightness: 0),
      ),
    ];

    commandHistory = [
      CommandLog(time: '10:45 AM', device: 'Main Lighting', action: 'Power ON'),
      CommandLog(
        time: '10:42 AM',
        device: 'HVAC System',
        action: 'Temperature set to 22°C',
      ),
      CommandLog(
        time: '10:38 AM',
        device: 'Main Lighting',
        action: 'Brightness set to 75%',
      ),
    ];
  }

  // --- Logic Methods ---

  void _addCommand(String deviceName, String action) {
    final time = DateFormat('hh:mm a').format(DateTime.now());
    setState(() {
      commandHistory.insert(
        0,
        CommandLog(time: time, device: deviceName, action: action),
      );
      if (commandHistory.length > 10) {
        commandHistory = commandHistory.sublist(0, 10);
      }
    });
  }

  void _togglePower(String deviceId) {
    setState(() {
      final index = devices.indexWhere((d) => d.id == deviceId);
      if (index != -1) {
        final device = devices[index];
        final newPower = !(device.controls.power ?? false);

        _addCommand(device.name, 'Power ${newPower ? 'ON' : 'OFF'}');

        devices[index] = device.copyWith(
          controls: device.controls.copyWith(power: newPower),
        );
      }
    });
  }

  void _updateControl(String deviceId, String type, double value) {
    setState(() {
      final index = devices.indexWhere((d) => d.id == deviceId);
      if (index != -1) {
        final device = devices[index];
        final isTemp = type == 'temperature';

        // Update device state
        if (type == 'brightness') device.controls.brightness = value;
        if (type == 'temperature') device.controls.temperature = value;
        if (type == 'speed') device.controls.speed = value;

        // Log to history
        _addCommand(
          device.name,
          '${type[0].toUpperCase()}${type.substring(1)} set to ${value.toInt()}${isTemp ? '°C' : '%'}',
        );
      }
    });
  }

  // --- Build Methods ---

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Device Control',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage and control your IoT devices',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),

          // Main Layout (Responsive)
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth > 900;

              if (isDesktop) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: devices
                            .map((d) => _buildDeviceCard(d))
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(flex: 1, child: _buildCommandHistory()),
                  ],
                );
              }

              // Mobile / Tablet layout
              return Column(
                children: [
                  ...devices.map((d) => _buildDeviceCard(d)),
                  const SizedBox(height: 24),
                  _buildCommandHistory(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(Device device) {
    final isOnline = device.status == 'online';
    final hasControls =
        device.controls.power != null ||
        device.controls.brightness != null ||
        device.controls.temperature != null ||
        device.controls.speed != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isOnline ? Colors.blue[50] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      device.icon,
                      color: isOnline ? Colors.blue[600] : Colors.grey[400],
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        device.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        device.type,
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    isOnline ? Icons.wifi : Icons.wifi_off,
                    size: 16,
                    color: isOnline ? Colors.green[500] : Colors.grey[400],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isOnline ? 'Online' : 'Offline',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isOnline ? Colors.green[600] : Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Last seen: ${device.lastSeen}',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          const SizedBox(height: 16),

          // Controls Area
          if (hasControls) ...[
            if (device.controls.power != null)
              Container(
                padding: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.power_settings_new,
                          color: Colors.grey[600],
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Power',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: device.controls.power!,
                      onChanged: !isOnline
                          ? null
                          : (val) => _togglePower(device.id),
                      activeColor: Colors.blue[600],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            if (device.controls.brightness != null)
              _buildSliderControl(
                label: 'Brightness',
                value: device.controls.brightness!,
                unit: '%',
                max: 100,
                activeColor: Colors.blue[600]!,
                isDisabled: !isOnline || !(device.controls.power ?? false),
                onChanged: (val) {
                  // Only update state visually while dragging
                  setState(() => device.controls.brightness = val);
                },
                onChangeEnd: (val) =>
                    _updateControl(device.id, 'brightness', val),
              ),

            if (device.controls.temperature != null)
              _buildSliderControl(
                label: 'Temperature',
                value: device.controls.temperature!,
                unit: '°C',
                min: 16,
                max: 30,
                activeColor: Colors.orange[500]!,
                isDisabled: !isOnline || !(device.controls.power ?? false),
                onChanged: (val) {
                  setState(() => device.controls.temperature = val);
                },
                onChangeEnd: (val) =>
                    _updateControl(device.id, 'temperature', val),
              ),

            if (device.controls.speed != null)
              _buildSliderControl(
                label: 'Fan Speed',
                value: device.controls.speed!,
                unit: '%',
                max: 100,
                activeColor: Colors.purple[600]!,
                isDisabled: !isOnline || !(device.controls.power ?? false),
                onChanged: (val) {
                  setState(() => device.controls.speed = val);
                },
                onChangeEnd: (val) => _updateControl(device.id, 'speed', val),
              ),
          ] else
            // No Controls Fallback
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.settings, size: 32, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'No controls available for this device',
                      style: TextStyle(color: Colors.grey[500], fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSliderControl({
    required String label,
    required double value,
    required String unit,
    double min = 0,
    required double max,
    required Color activeColor,
    required bool isDisabled,
    required Function(double) onChanged,
    required Function(double) onChangeEnd,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              Text(
                '${value.toInt()}$unit',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: (max - min).toInt(),
              activeColor: activeColor,
              inactiveColor: Colors.grey[200],
              onChanged: isDisabled ? null : onChanged,
              onChangeEnd: isDisabled ? null : onChangeEnd,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommandHistory() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Command History',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              Icon(Icons.refresh, size: 20, color: Colors.grey[400]),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: commandHistory.map((cmd) {
              return Container(
                padding: const EdgeInsets.only(bottom: 12, top: 4),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey[100]!)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          cmd.device,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          cmd.time,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cmd.action,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
