import 'package:flutter/material.dart';

class Device {
  final String id;
  final String name;
  final String type;
  final String status;
  final String lastSeen;
  final IconData icon;
  bool? power;
  double? brightness;
  double? temperature;
  double? speed;

  Device({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.lastSeen,
    required this.icon,
    this.power,
    this.brightness,
    this.temperature,
    this.speed,
  });
}

class CommandHistory {
  final String time;
  final String device;
  final String action;
  CommandHistory(this.time, this.device, this.action);
}

class ControlPage extends StatefulWidget {
  const ControlPage({super.key});

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  List<Device> devices = [
    Device(
      id: 'light-001',
      name: 'Main Lighting',
      type: 'Smart Light',
      status: 'online',
      lastSeen: 'Just now',
      icon: Icons.lightbulb,
      power: true,
      brightness: 75,
    ),
    Device(
      id: 'hvac-001',
      name: 'HVAC System',
      type: 'Climate Control',
      status: 'online',
      lastSeen: '2 min ago',
      icon: Icons.ac_unit,
      power: true,
      temperature: 22,
      speed: 60,
    ),
    Device(
      id: 'thermo-001',
      name: 'Temperature Sensor',
      type: 'Sensor',
      status: 'online',
      lastSeen: 'Just now',
      icon: Icons.thermostat,
    ),
    Device(
      id: 'light-002',
      name: 'Outdoor Lights',
      type: 'Smart Light',
      status: 'offline',
      lastSeen: '1 hour ago',
      icon: Icons.wb_sunny,
      power: false,
      brightness: 0,
    ),
  ];

  List<CommandHistory> commandHistory = [
    CommandHistory('10:45 AM', 'Main Lighting', 'Power ON'),
    CommandHistory('10:42 AM', 'HVAC System', 'Temperature set to 22°C'),
  ];

  void addCommand(String deviceName, String action) {
    final time = TimeOfDay.now().format(context);
    setState(() {
      commandHistory.insert(0, CommandHistory(time, deviceName, action));
      if (commandHistory.length > 10) commandHistory.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Device Control',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Manage and control your IoT devices',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: devices.length,
            itemBuilder: (context, index) {
              final device = devices[index];
              final isOnline = device.status == 'online';
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isOnline
                                    ? Colors.blue[50]
                                    : Colors.grey[200],
                                child: Icon(
                                  device.icon,
                                  color: isOnline ? Colors.blue : Colors.grey,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    device.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    device.type,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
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
                                color: isOnline ? Colors.green : Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isOnline ? 'Online' : 'Offline',
                                style: TextStyle(
                                  color: isOnline ? Colors.green : Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (device.power != null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Power',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Switch(
                              value: device.power!,
                              onChanged: isOnline
                                  ? (v) {
                                      setState(() => device.power = v);
                                      addCommand(
                                        device.name,
                                        'Power ${v ? 'ON' : 'OFF'}',
                                      );
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      if (device.brightness != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Brightness: ${device.brightness!.toInt()}%'),
                            Slider(
                              value: device.brightness!,
                              min: 0,
                              max: 100,
                              onChanged: (isOnline && device.power!)
                                  ? (v) {
                                      setState(() => device.brightness = v);
                                    }
                                  : null,
                              onChangeEnd: (v) => addCommand(
                                device.name,
                                'Brightness set to ${v.toInt()}%',
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
