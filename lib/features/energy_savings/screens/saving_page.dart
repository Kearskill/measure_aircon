import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

// --- NEW IMPORTS FOR CSV EXPORT ---
import 'dart:convert';
import 'dart:typed_data';
import 'package:share_plus/share_plus.dart';

class SavingsData {
  final String month;
  final double before;
  final double after;

  SavingsData(
    this.month,
    this.before,
    this.after,
  );

  double get saved => before - after;
}

class SavingsPage extends StatelessWidget {
  const SavingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('savings').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        
        final monthlyData = snapshot.data!.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return SavingsData(
            data['month'],
            (data['before'] as num).toDouble(),
            (data['after'] as num).toDouble(),
          );
        }).toList();

        final totalSavedKwh = monthlyData.fold(0.0, (sum, item) => sum + item.saved);
        final totalBefore = monthlyData.fold(0.0, (sum, item) => sum + item.before);
        final avgMonthlyKwh = totalSavedKwh / monthlyData.length;
        final totalSavedCost = totalSavedKwh * 0.12;
        final co2Reduction = (totalSavedKwh * 0.5).toStringAsFixed(0);
        final savingsPercentage = ((totalSavedKwh / totalBefore) * 100).toStringAsFixed(1);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Energy Savings',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Track electricity savings & impact',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                  
                  // --- THE NEW EXPORT BUTTON LOGIC ---
                  ElevatedButton.icon(
                    onPressed: () async {
                      // 1. Construct the CSV String
                      String csvData = "Month,Before AI (kWh),After AI (kWh),Saved (kWh)\n";
                      for (var item in monthlyData) {
                        csvData += "${item.month},${item.before},${item.after},${item.saved.toStringAsFixed(1)}\n";
                      }
                      
                      // 2. Convert to Bytes
                      final bytes = utf8.encode(csvData);
                      
                      // 3. Create a virtual File
                      final file = XFile.fromData(
                        Uint8List.fromList(bytes), 
                        name: 'energy_savings.csv', 
                        mimeType: 'text/csv'
                      );
                      
                      // 4. Trigger the Share/Download Sheet
                      await Share.shareXFiles([file], subject: 'ThermaLearn Energy Savings Data');
                    },
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('Export CSV'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
        
              // --- METRIC CARDS ---
              GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  _buildSummaryCard(
                    'Total Saved',
                    '$totalSavedKwh',
                    'kWh in 6m',
                    '$savingsPercentage% reduction',
                    Icons.trending_down,
                    Colors.green,
                  ),
                  _buildSummaryCard(
                    'Cost Saved',
                    '\$${totalSavedCost.toStringAsFixed(2)}',
                    'in 6 months',
                    '\$${(totalSavedCost / 6).toStringAsFixed(2)}/mo',
                    Icons.attach_money,
                    Colors.blue,
                  ),
                  _buildSummaryCard(
                    'CO₂ Reduced',
                    co2Reduction,
                    'kg of CO₂',
                    '≈ ${int.parse(co2Reduction) ~/ 21} trees',
                    Icons.eco,
                    Colors.teal,
                  ),
                  _buildGoalCard(
                    'Monthly Goal',
                    '${((avgMonthlyKwh / 300) * 100).toInt()}%',
                    'of 300 kWh target',
                    (avgMonthlyKwh / 300).clamp(0.0, 1.0),
                  ),
                ],
              ),
        
              const SizedBox(height: 24),
              
              // --- MONTHLY COMPARISON BAR CHART ---
              SizedBox(
                height: 350,
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: Colors.grey[200]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Monthly Energy Consumption (Before vs After AI)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY: (monthlyData.map((e) => e.before).reduce((a, b) => a > b ? a : b)) * 1.2,
                              barTouchData: BarTouchData(
                                touchTooltipData: BarTouchTooltipData(
                                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                    final isBefore = rodIndex == 0;
                                    return BarTooltipItem(
                                      '${isBefore ? 'Before AI' : 'After AI'}\n',
                                      const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                      children: [
                                        TextSpan(
                                          text: '${rod.toY.toStringAsFixed(0)} kWh',
                                          style: TextStyle(
                                            color: isBefore ? Colors.grey[300] : Colors.greenAccent,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              titlesData: FlTitlesData(
                                show: true,
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (double value, TitleMeta meta) {
                                      if (value.toInt() >= 0 && value.toInt() < monthlyData.length) {
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 8.0),
                                          child: Text(
                                            monthlyData[value.toInt()].month,
                                            style: const TextStyle(color: Colors.black54, fontSize: 12),
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                    reservedSize: 32,
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      if (value == 0) return const SizedBox.shrink();
                                      return Text(
                                        '${value.toInt()}',
                                        style: const TextStyle(color: Colors.black54, fontSize: 10),
                                      );
                                    },
                                    reservedSize: 40,
                                  ),
                                ),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (value) => FlLine(
                                  color: Colors.grey[200],
                                  strokeWidth: 1,
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              barGroups: monthlyData.asMap().entries.map((entry) {
                                int index = entry.key;
                                SavingsData data = entry.value;
                                return BarChartGroupData(
                                  x: index,
                                  barRods: [
                                    BarChartRodData(
                                      toY: data.before,
                                      color: const Color(0xFFBDBDBD),
                                      width: 14,
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                    ),
                                    BarChartRodData(
                                      toY: data.after,
                                      color: Colors.green,
                                      width: 14,
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Custom Legend
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildLegendItem('Before AI', const Color(0xFFBDBDBD)),
                            const SizedBox(width: 24),
                            _buildLegendItem('After AI', Colors.green),
                          ],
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

  // --- HELPER WIDGETS ---
  
  Widget _buildLegendItem(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    String mainValue,
    String subText,
    String bottomText,
    IconData icon,
    MaterialColor color,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            Text(
              mainValue,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              subText,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              bottomText,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(
    String title,
    String mainValue,
    String subText,
    double progress,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.purple[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.track_changes,
                    color: Colors.purple,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            Text(
              mainValue,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              subText,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              color: Colors.purple,
            ),
          ],
        ),
      ),
    );
  }
}