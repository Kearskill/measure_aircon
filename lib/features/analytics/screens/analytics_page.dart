import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class TelemetryData {
  final String time;
  final double power;
  final double voltage;
  final double current;
  final double temperature;

  TelemetryData(
    this.time,
    this.power,
    this.voltage,
    this.current,
    this.temperature,
  );
}

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String timeRange = '7';
  String selectedDevice = 'device-001';

  List<TelemetryData> generateMockData(
    int days,
    String device,
  ) {
    final data = <TelemetryData>[];
    final now = DateTime.now();
    final random = Random();

    double basePower;
    double baseCurrent;
    double baseTemp;

    switch (device) {
      case 'device-002': // HVAC
        basePower = 820;
        baseCurrent = 3.4;
        baseTemp = 24;
        break;

      case 'device-003': // Lighting
        basePower = 120;
        baseCurrent = 0.5;
        baseTemp = 28;
        break;

      case 'device-001': // Main Meter
      default:
        basePower = 1500;
        baseCurrent = 6.1;
        baseTemp = 30;
    }

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));

      data.add(
        TelemetryData(
          '${date.month}/${date.day}',

          basePower +
              random.nextDouble() * (basePower * 0.15),

          240 + random.nextDouble() * 5,

          baseCurrent +
              random.nextDouble(),

          baseTemp +
              random.nextDouble() * 2,
        ),
      );
    }

    return data;
  }

  Stream<DocumentSnapshot> getAnalyticsStream() {
    switch (selectedDevice) {
      case 'device-002':
        return FirebaseFirestore.instance
            .collection('devices')
            .doc('hvac')
            .snapshots();

      case 'device-003':
        return FirebaseFirestore.instance
            .collection('devices')
            .doc('lighting')
            .snapshots();

      case 'device-001':
      default:
        return FirebaseFirestore.instance
            .collection('live_metrics')
            .doc('current')
            .snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {


    return StreamBuilder<DocumentSnapshot>(
      stream: getAnalyticsStream(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final metrics =
            snapshot.data!.data() as Map<String, dynamic>;
            final power =
                metrics['powerUsage'] ??
                metrics['power'] ??
                0;

            final voltage =
                metrics['voltage'] ??
                0;

            final current =
                metrics['currentAmps'] ??
                metrics['current'] ??
                0;

            final temperature =
                metrics['temperature'] ??
                metrics['currentTemperature'] ??
                0;
            
            final occupancy = metrics['occupancy'] ?? 0; // sybau twin hahahah

        final data =
          generateMockData(
            int.parse(timeRange),
            selectedDevice,
          );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Analytics Dashboard',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Real-time IoT device monitoring',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
        
              // Filters
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true, // <--- ADD THIS LINE
                      value: selectedDevice,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'device-001',
                          child: Text(
                            'Main Power Meter',
                            overflow: TextOverflow.ellipsis,
                          ), // <-- ADD OVERFLOW
                        ),
                        DropdownMenuItem(
                          value: 'device-002',
                          child: Text(
                            'HVAC System',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'device-003',
                          child: Text(
                            'Lighting Control',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => selectedDevice = v!),
                    ),
                  ), // Expanded
                  const SizedBox(width: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: '7', label: Text('7d')),
                      ButtonSegment(value: '30', label: Text('30d')),
                      ButtonSegment(value: '90', label: Text('90d')),
                    ],
                    selected: {timeRange},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() => timeRange = newSelection.first);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
        
              // Metric Cards
              GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _buildMetricCard(
                    'Power',
                    '${power}W',
                    Icons.bolt,
                    Colors.blue,
                  ),
                  _buildMetricCard(
                    'Voltage',
                    '${voltage}V',
                    Icons.speed,
                    Colors.green,
                  ),
                  _buildMetricCard(
                    'Current',
                    '${current}A',
                    Icons.trending_up,
                    Colors.purple,
                  ),
                  _buildMetricCard(
                    'Temperature',
                    '${temperature.toStringAsFixed(1)}°C',
                    Icons.thermostat,
                    
                    Colors.orange,
                  ),
                  _buildMetricCard(
                    'YOLO AI',
                    occupancy > 0 ? '$occupancy Detected' : 'Room Empty',
                    Icons.person_search,
                    occupancy > 0 ? Colors.red : Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 24),
        
              // Charts Section
              // Charts Section
              SizedBox(
                height: 300,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Power Consumption Trend',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, 
                              fontSize: 16
                          ),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: LineChart(
                            LineChartData(
                              // 1. Setup Grid Lines
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                horizontalInterval: 500, // Draw a line every 500W
                                getDrawingHorizontalLine: (value) {
                                  return const FlLine(color: Colors.black12, strokeWidth: 1);
                                },
                              ),
                              // 2. Setup Axes (X & Y Labels)
                              titlesData: FlTitlesData(
                                show: true,
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 30,
                                    interval: 1,
                                    getTitlesWidget: (value, meta) {
                                      // Only show labels for valid data points
                                      if (value.toInt() >= 0 && value.toInt() < data.length) {
                                        // Space out labels dynamically based on time range (7d vs 90d)
                                        if (data.length > 10 && value.toInt() % (data.length ~/ 6) != 0) {
                                          return const SizedBox();
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 8.0),
                                          child: Text(
                                            data[value.toInt()].time,
                                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                                          ),
                                        );
                                      }
                                      return const SizedBox();
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 45,
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        '${value.toInt()}W',
                                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              // 3. Setup Chart Borders
                              borderData: FlBorderData(
                                show: true,
                                border: const Border(
                                  bottom: BorderSide(color: Colors.black12, width: 1),
                                  left: BorderSide(color: Colors.black12, width: 1),
                                ),
                              ),
                              // 4. Interactive Tooltips on touch
                              lineTouchData: LineTouchData(
                                touchTooltipData: LineTouchTooltipData(
                                  getTooltipItems: (touchedSpots) {
                                    return touchedSpots.map((LineBarSpot touchedSpot) {
                                      return LineTooltipItem(
                                        '${data[touchedSpot.x.toInt()].time}\n',
                                        const TextStyle(color: Colors.white70, fontSize: 12),
                                        children: [
                                          TextSpan(
                                            text: '${touchedSpot.y.toStringAsFixed(1)} W',
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                          ),
                                        ],
                                      );
                                    }).toList();
                                  },
                                ),
                              ),
                              // 5. Draw the Area Chart
                              lineBarsData: [
                                LineChartBarData(
                                  spots: data
                                      .asMap()
                                      .entries
                                      .map((e) => FlSpot(e.key.toDouble(), e.value.power))
                                      .toList(),
                                  isCurved: true,
                                  color: Colors.blue,
                                  barWidth: 3,
                                  isStrokeCapRound: true,
                                  dotData: const FlDotData(show: false),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: Colors.blue.withOpacity(0.2), // The colored area under the curve
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    MaterialColor color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color[400]!, color[600]!]),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: Colors.white70),
              const Text(
                'Live',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
