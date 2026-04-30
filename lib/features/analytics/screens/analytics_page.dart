// lib\features\analytics\screens\analytics_page.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

// --- Data Models ---

class TelemetryData {
  final String id;
  final String time;
  final double power;
  final double voltage;
  final double current;
  final double temperature;

  TelemetryData({
    required this.id,
    required this.time,
    required this.power,
    required this.voltage,
    required this.current,
    required this.temperature,
  });
}

class Device {
  final String id;
  final String name;

  Device(this.id, this.name);
}

// --- Main Page Widget ---

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String _timeRange = '7';
  String _selectedDevice = 'device-001';
  late List<TelemetryData> _data;

  final List<Device> _devices = [
    Device('device-001', 'Main Power Meter'),
    Device('device-002', 'HVAC System'),
    Device('device-003', 'Lighting Control'),
  ];

  @override
  void initState() {
    super.initState();
    _generateData();
  }

  void _generateData() {
    final days = int.parse(_timeRange);
    final data = <TelemetryData>[];
    final now = DateTime.now();
    final random = Random();

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      data.add(
        TelemetryData(
          id: 'data-$i',
          time: DateFormat('MMM d').format(date),
          power: (random.nextDouble() * 500 + 1500).floorToDouble(),
          voltage: (random.nextDouble() * 10 + 220).floorToDouble(),
          current: (random.nextDouble() * 5 + 10).floorToDouble(),
          temperature: (random.nextDouble() * 10 + 20).floorToDouble(),
        ),
      );
    }
    setState(() {
      _data = data;
    });
  }

  void _updateTimeRange(String range) {
    setState(() {
      _timeRange = range;
    });
    _generateData();
  }

  @override
  Widget build(BuildContext context) {
    final currentMetrics = _data.isNotEmpty ? _data.last : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          _buildHeader(),
          const SizedBox(height: 24),

          // Metrics Cards
          if (currentMetrics != null) _buildMetricsGrid(currentMetrics),
          const SizedBox(height: 24),

          // Charts Section
          _buildChartsGrid(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    return Flex(
      direction: isDesktop ? Axis.horizontal : Axis.vertical,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: isDesktop
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analytics Dashboard',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Real-time IoT device monitoring',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
        SizedBox(height: isDesktop ? 0 : 16),
        Wrap(
          direction: isDesktop ? Axis.horizontal : Axis.vertical,
          spacing: 12,
          runSpacing: 12,
          children: [
            // Device Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedDevice,
                  isExpanded: !isDesktop,
                  items: _devices.map((device) {
                    return DropdownMenuItem(
                      value: device.id,
                      child: Text(device.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedDevice = val);
                  },
                ),
              ),
            ),
            // Time Range Toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: ['7', '30', '90'].map((range) {
                  final isSelected = _timeRange == range;
                  return GestureDetector(
                    onTap: () => _updateTimeRange(range),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        '${range}d',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.blue[600]
                              : Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricsGrid(TelemetryData current) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 900
            ? 4
            : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.5,
          children: [
            _buildMetricCard(
              title: 'Power Consumption',
              value: '${current.power.toInt()}W',
              icon: Icons.bolt,
              colors: [Colors.blue[500]!, Colors.blue[600]!],
            ),
            _buildMetricCard(
              title: 'Voltage',
              value: '${current.voltage.toInt()}V',
              icon: Icons.monitor_heart,
              colors: [Colors.green[500]!, Colors.green[600]!],
            ),
            _buildMetricCard(
              title: 'Current',
              value: '${current.current.toInt()}A',
              icon: Icons.trending_up,
              colors: [Colors.purple[500]!, Colors.purple[600]!],
            ),
            _buildMetricCard(
              title: 'Temperature',
              value: '${current.temperature.toInt()}°C',
              icon:
                  Icons.calendar_today, // closest default to lucide's Calendar
              colors: [Colors.orange[500]!, Colors.orange[600]!],
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required List<Color> colors,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: Colors.white.withOpacity(0.8), size: 32),
              Text(
                'Live',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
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
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 900 ? 2 : 1;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.5,
          children: [
            _buildChartContainer('Power Consumption', _buildPowerAreaChart()),
            _buildChartContainer(
              'Voltage & Current',
              _buildVoltageCurrentLineChart(),
            ),
            _buildChartContainer(
              'Temperature Trend',
              _buildTemperatureBarChart(),
            ),
            _buildChartContainer('Statistics', _buildStatistics()),
          ],
        );
      },
    );
  }

  Widget _buildChartContainer(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(child: child),
        ],
      ),
    );
  }

  // --- Recharts Equivalents using fl_chart ---

  Widget _buildPowerAreaChart() {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey[200]!,
            strokeWidth: 1,
            dashArray: [3, 3],
          ),
          getDrawingVerticalLine: (value) => FlLine(
            color: Colors.grey[200]!,
            strokeWidth: 1,
            dashArray: [3, 3],
          ),
        ),
        titlesData: _buildTitles(),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: _data
                .asMap()
                .entries
                .map((e) => FlSpot(e.key.toDouble(), e.value.power))
                .toList(),
            isCurved: false,
            color: Colors.blue[500],
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  Colors.blue[500]!.withOpacity(0.3),
                  Colors.blue[500]!.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoltageCurrentLineChart() {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey[200]!,
            strokeWidth: 1,
            dashArray: [3, 3],
          ),
        ),
        titlesData: _buildTitles(),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: _data
                .asMap()
                .entries
                .map((e) => FlSpot(e.key.toDouble(), e.value.voltage))
                .toList(),
            isCurved: false,
            color: Colors.green[500],
            barWidth: 2,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: _data
                .asMap()
                .entries
                .map((e) => FlSpot(e.key.toDouble(), e.value.current * 10))
                .toList(), // Scaled for visibility
            isCurved: false,
            color: Colors.purple[500],
            barWidth: 2,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  Widget _buildTemperatureBarChart() {
    return BarChart(
      BarChartData(
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey[200]!,
            strokeWidth: 1,
            dashArray: [3, 3],
          ),
        ),
        titlesData: _buildTitles(),
        borderData: FlBorderData(show: false),
        barGroups: _data.asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: e.value.temperature,
                color: Colors.orange[500],
                width: 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  FlTitlesData _buildTitles() {
    return FlTitlesData(
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          getTitlesWidget: (value, meta) => Text(
            value.toInt().toString(),
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) {
            if (value.toInt() >= 0 && value.toInt() < _data.length) {
              // Only show every Nth title to avoid overlap
              if (value.toInt() %
                      (_data.length ~/ 5 == 0 ? 1 : _data.length ~/ 5) ==
                  0) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    _data[value.toInt()].time,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                );
              }
            }
            return const SizedBox.shrink();
          },
        ),
      ),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    );
  }

  // --- Statistics Section ---

  Widget _buildStatistics() {
    if (_data.isEmpty) return const SizedBox.shrink();

    final avgPower =
        _data.map((d) => d.power).reduce((a, b) => a + b) / _data.length;
    final peakPower = _data.map((d) => d.power).reduce(max);
    final avgVoltage =
        _data.map((d) => d.voltage).reduce((a, b) => a + b) / _data.length;
    final avgTemp =
        _data.map((d) => d.temperature).reduce((a, b) => a + b) / _data.length;
    final totalKwh = (avgPower / 1000) * 24;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatRow('Average Power', '${avgPower.toInt()}W'),
        _buildStatRow('Peak Power', '${peakPower.toInt()}W'),
        _buildStatRow('Average Voltage', '${avgVoltage.toInt()}V'),
        _buildStatRow('Avg Temperature', '${avgTemp.toInt()}°C'),
        _buildStatRow(
          'Total kWh/day',
          totalKwh.toStringAsFixed(2),
          showDivider: false,
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, String value, {bool showDivider = true}) {
    return Container(
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: Colors.grey[200]!))
            : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 15)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
