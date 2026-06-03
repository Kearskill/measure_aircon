import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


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
      stream: FirebaseFirestore.instance
          .collection('savings')
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        final monthlyData = 
          snapshot.data!.docs.map((doc) {
            final data =
                doc.data() as Map<String, dynamic>;

            return SavingsData(
              data['month'],
              (data['before'] as num).toDouble(),
              (data['after'] as num).toDouble(),
            );
          }).toList();

        final totalSavedKwh = monthlyData.fold( 0.0,(sum, item) => sum + item.saved,);
        final totalBefore = monthlyData.fold(0.0, (sum, item) => sum + item.before);
        final avgMonthlyKwh = totalSavedKwh / monthlyData.length;
        final totalSavedCost = totalSavedKwh * 0.12;
        final co2Reduction = (totalSavedKwh * 0.5).toStringAsFixed(0);
        final savingsPercentage = ((totalSavedKwh / totalBefore) * 100)
            .toStringAsFixed(1);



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
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('Export'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
        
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
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    "Monthly Comparison Bar Chart (Insert fl_chart BarChart here)",
                  ),
                ),
              ),
            ],
          ),
        );
      }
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
