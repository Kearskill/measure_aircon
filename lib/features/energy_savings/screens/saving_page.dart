// lib\features\energy_savings\screens\saving_page.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// --- Data Models ---

class MonthlySavings {
  final String month;
  final double before;
  final double after;
  final double saved;

  MonthlySavings(this.month, this.before, this.after, this.saved);
}

class SavingsBreakdown {
  final String name;
  final double value;
  final Color color;

  SavingsBreakdown(this.name, this.value, this.color);
}

// --- Main Page Widget ---

class SavingsPage extends StatefulWidget {
  const SavingsPage({super.key});

  @override
  State<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<SavingsPage> {
  // --- Mock Data ---
  final List<MonthlySavings> monthlyData = [
    MonthlySavings('Jan', 850, 620, 230),
    MonthlySavings('Feb', 780, 580, 200),
    MonthlySavings('Mar', 920, 650, 270),
    MonthlySavings('Apr', 880, 610, 270),
    MonthlySavings('May', 950, 670, 280),
    MonthlySavings('Jun', 1020, 710, 310),
  ];

  final List<SavingsBreakdown> savingsBreakdown = [
    SavingsBreakdown('HVAC Optimization', 45, Colors.blue[500]!),
    SavingsBreakdown('Lighting Control', 30, Colors.green[500]!),
    SavingsBreakdown('Peak Shaving', 15, Colors.amber[500]!),
    SavingsBreakdown('Schedule Optimization', 10, Colors.purple[500]!),
  ];

  @override
  Widget build(BuildContext context) {
    // Metrics Calculations
    final totalSavedKwh = monthlyData.fold(0.0, (sum, d) => sum + d.saved);
    final totalBeforeKwh = monthlyData.fold(0.0, (sum, d) => sum + d.before);
    final avgMonthlyKwh = totalSavedKwh / monthlyData.length;

    const costPerKwh = 0.12;
    final totalSavedCost = totalSavedKwh * costPerKwh;
    final co2Reduction = (totalSavedKwh * 0.5).toStringAsFixed(0);
    final savingsPercentage = ((totalSavedKwh / totalBeforeKwh) * 100)
        .toStringAsFixed(1);
    final monthlyGoalPercent = min((avgMonthlyKwh / 300) * 100, 100.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(),
          const SizedBox(height: 24),

          // Summary Cards
          _buildSummaryCards(
            totalSavedKwh: totalSavedKwh,
            savingsPercentage: savingsPercentage,
            totalSavedCost: totalSavedCost,
            co2Reduction: co2Reduction,
            monthlyGoalPercent: monthlyGoalPercent,
          ),
          const SizedBox(height: 24),

          // Charts Grid
          _buildChartsGrid(),
        ],
      ),
    );
  }

  // --- Widget Builders ---

  Widget _buildHeader() {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    return Flex(
      direction: isDesktop ? Axis.horizontal : Axis.vertical,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: isDesktop
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Energy Savings',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Track your electricity savings and environmental impact',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
        SizedBox(height: isDesktop ? 0 : 16),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.download, size: 18),
          label: const Text('Export Report'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards({
    required double totalSavedKwh,
    required String savingsPercentage,
    required double totalSavedCost,
    required String co2Reduction,
    required double monthlyGoalPercent,
  }) {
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
          childAspectRatio: constraints.maxWidth > 900 ? 1.4 : 2.0,
          children: [
            _buildCard(
              icon: Icons.trending_down,
              iconColor: Colors.green[600]!,
              iconBg: Colors.green[50]!,
              title: 'Total Saved',
              value: '${totalSavedKwh.toInt()}',
              subtitle: 'kWh in 6 months',
              footer: Row(
                children: [
                  Text(
                    '$savingsPercentage%',
                    style: TextStyle(
                      color: Colors.green[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    ' reduction',
                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                  ),
                ],
              ),
            ),
            _buildCard(
              icon: Icons.attach_money,
              iconColor: Colors.blue[600]!,
              iconBg: Colors.blue[50]!,
              title: 'Cost Saved',
              value: '\$${totalSavedCost.toStringAsFixed(2)}',
              subtitle: 'in 6 months',
              footer: Row(
                children: [
                  Text(
                    '\$${(totalSavedCost / 6).toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.blue[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    ' per month',
                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                  ),
                ],
              ),
            ),
            _buildCard(
              icon: Icons.eco,
              iconColor: Colors.teal[600]!,
              iconBg: Colors.teal[50]!,
              title: 'CO₂ Reduced',
              value: co2Reduction,
              subtitle: 'kg of CO₂',
              footer: Row(
                children: [
                  Text(
                    '≈ ${(int.parse(co2Reduction) / 21).floor()}',
                    style: TextStyle(
                      color: Colors.teal[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    ' trees planted',
                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                  ),
                ],
              ),
            ),
            _buildCard(
              icon: Icons.track_changes,
              iconColor: Colors.purple[600]!,
              iconBg: Colors.purple[50]!,
              title: 'Monthly Goal',
              value: '${monthlyGoalPercent.toInt()}%',
              subtitle: 'of 300 kWh target',
              footer: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: monthlyGoalPercent / 100,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.purple[600]!,
                  ),
                  minHeight: 8,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String value,
    required String subtitle,
    required Widget footer,
  }) {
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          const Spacer(),
          footer,
        ],
      ),
    );
  }

  Widget _buildChartsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;

        if (isDesktop) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildSectionContainer(
                      'Monthly Comparison',
                      _buildBarChart(),
                      height: 400,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 1,
                    child: _buildSectionContainer(
                      'Savings Breakdown',
                      _buildPieChart(),
                      height: 400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildSectionContainer(
                      'Cumulative Savings Trend',
                      _buildLineChart(),
                      height: 350,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 1,
                    child: _buildSectionContainer(
                      'Recommendations',
                      _buildRecommendations(),
                      height: 350,
                    ),
                  ),
                ],
              ),
            ],
          );
        }

        // Mobile Layout
        return Column(
          children: [
            _buildSectionContainer(
              'Monthly Comparison',
              _buildBarChart(),
              height: 400,
            ),
            const SizedBox(height: 24),
            _buildSectionContainer(
              'Savings Breakdown',
              _buildPieChart(),
              height: 400,
            ),
            const SizedBox(height: 24),
            _buildSectionContainer(
              'Cumulative Savings Trend',
              _buildLineChart(),
              height: 350,
            ),
            const SizedBox(height: 24),
            _buildSectionContainer('Recommendations', _buildRecommendations()),
          ],
        );
      },
    );
  }

  Widget _buildSectionContainer(String title, Widget child, {double? height}) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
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
          const SizedBox(height: 24),
          Expanded(child: child),
        ],
      ),
    );
  }

  // --- Charts ---

  Widget _buildBarChart() {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 1200,
        barTouchData: BarTouchData(enabled: true),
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
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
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
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey[200]!,
            strokeWidth: 1,
            dashArray: [3, 3],
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: monthlyData.asMap().entries.map((e) {
          final int index = e.key;
          final data = e.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: data.before,
                color: Colors.grey[400],
                width: 12,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
              BarChartRodData(
                toY: data.after,
                color: Colors.blue[500],
                width: 12,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
              BarChartRodData(
                toY: data.saved,
                color: Colors.green[500],
                width: 12,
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

  Widget _buildPieChart() {
    return Column(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 60,
              sections: savingsBreakdown.map((data) {
                return PieChartSectionData(
                  color: data.color,
                  value: data.value,
                  title: '',
                  radius: 30,
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...savingsBreakdown.map(
          (item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: item.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.name,
                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                    ),
                  ],
                ),
                Text(
                  '${item.value.toInt()}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLineChart() {
    // Calculate cumulative data
    List<FlSpot> cumulativeSpots = [];
    double currentSum = 0;
    for (int i = 0; i < monthlyData.length; i++) {
      currentSum += monthlyData[i].saved;
      cumulativeSpots.add(FlSpot(i.toDouble(), currentSum));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey[200]!,
            strokeWidth: 1,
            dashArray: [3, 3],
          ),
          drawVerticalLine: false,
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < monthlyData.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      monthlyData[value.toInt()].month,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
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
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: cumulativeSpots,
            isCurved: true,
            color: Colors.green[500],
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                    radius: 5,
                    color: Colors.green[500]!,
                    strokeWidth:
                        0, // Add this if you don't want a border around the dot
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildRecItem(
            'Schedule Adjustment',
            'Shift HVAC cooling to off-peak hours to save an additional \$15/month',
            Colors.blue,
          ),
          _buildRecItem(
            'Equipment Upgrade',
            'LED retrofit for outdoor lights could save 180 kWh annually',
            Colors.green,
          ),
          _buildRecItem(
            'Usage Pattern',
            'Peak usage detected 2-4 PM. Consider demand response program',
            Colors.purple,
          ),
          _buildRecItem(
            'Maintenance Alert',
            'HVAC efficiency dropped 5%. Schedule maintenance check',
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildRecItem(String title, String desc, MaterialColor color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color[50],
        border: Border.all(color: color[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: color[900],
            ),
          ),
          const SizedBox(height: 4),
          Text(desc, style: TextStyle(fontSize: 12, color: color[700])),
        ],
      ),
    );
  }
}

// Custom Dot Painter for LineChart
class CirclePainter extends FlDotPainter {
  final double radius;
  final Color color;

  CirclePainter({required this.radius, required this.color});

  // --- NEW: Required mainColor getter ---
  @override
  Color get mainColor => color;

  // --- NEW: Required lerp method for animations ---
  @override
  FlDotPainter lerp(FlDotPainter a, FlDotPainter b, double t) {
    if (a is CirclePainter && b is CirclePainter) {
      // Manual linear interpolation: start + (end - start) * t
      final double lerpedRadius = a.radius + (b.radius - a.radius) * t;

      return CirclePainter(
        radius: lerpedRadius,
        color: Color.lerp(a.color, b.color, t) ?? b.color,
      );
    }
    return b;
  }

  @override
  void draw(Canvas canvas, FlSpot spot, Offset offsetInCanvas) {
    canvas.drawCircle(offsetInCanvas, radius, Paint()..color = color);
  }

  @override
  Size getSize(FlSpot spot) => Size(radius * 2, radius * 2);

  @override
  List<Object?> get props => [radius, color];
}
