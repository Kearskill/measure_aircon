import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Import your other feature screens
import '../../analytics/screens/analytics_page.dart';
import '../../booking/screens/booking_page.dart';
import '../../device_control/screens/control_page.dart';
import '../../energy_savings/screens/saving_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // This replaces const [currentPage, setCurrentPage] = useState('analytics');
  int _currentIndex = 0;

  // The screens that map to your navigation items
  final List<Widget> _pages = const [
    AnalyticsPage(),
    ControlPage(),
    SavingsPage(),
    BookingPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      // --- Header ---
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1, // Creates the bottom border effect
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.blue, Colors.purple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'IoT Energy Dashboard',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),

      // --- Main Content & Footer ---
      body: Column(
        children: [
          // Dynamic Page Content (IndexedStack keeps states alive when switching tabs)
          Expanded(
            child: IndexedStack(index: _currentIndex, children: _pages),
          ),

          // Footer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.black12)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              children: [
                const Text(
                  'Connected to ThingsBoard • Real-time monitoring active',
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
                Text(
                  'Last updated: ${DateFormat('hh:mm:ss a').format(DateTime.now())}',
                  style: const TextStyle(fontSize: 12, color: Colors.black38),
                ),
              ],
            ),
          ),
        ],
      ),

      // --- Navigation ---
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.blue[600],
        unselectedItemColor: Colors.grey[600],
        backgroundColor: Colors.white,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.tune), label: 'Control'),
          BottomNavigationBarItem(icon: Icon(Icons.savings), label: 'Savings'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month), label: 'Bookings'),
        ],
      ),
    );
  }
}
