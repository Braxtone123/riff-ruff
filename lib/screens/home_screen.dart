import 'package:flutter/material.dart';
import 'parcel_screen.dart';
import 'tracking_screen.dart';
import 'settings_screen.dart';
import 'parcel_list_screen.dart';
import 'help_center_screen.dart'; // <-- NEW support page

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool)? onToggleTheme;

  const HomeScreen({
    Key? key,
    this.isDarkMode = false,
    this.onToggleTheme,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late bool isDarkMode;
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    isDarkMode = widget.isDarkMode;

    _pages = [
      const _HomeDashboard(),
      const TrackingScreen(),
      const ParcelScreen(),
      SettingsScreen(
        isDarkMode: isDarkMode,
        onToggleTheme: (val) {
          setState(() {
            isDarkMode = val;
          });
          widget.onToggleTheme?.call(val);
        },
      ),
    ];
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bus & Parcel Tracker"),
        elevation: 3,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blueAccent),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.local_shipping, color: Colors.white, size: 50),
                  SizedBox(height: 10),
                  Text(
                    'Bus & Parcel Tracker',
                    style: TextStyle(color: Colors.white, fontSize: 22),
                  ),
                  Text(
                    'Your reliable tracking partner',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(0);
              },
            ),

            ListTile(
              leading: const Icon(Icons.directions_bus),
              title: const Text("Tracking"),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(1);
              },
            ),

            ListTile(
              leading: const Icon(Icons.local_shipping),
              title: const Text("Parcel"),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(2);
              },
            ),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(3);
              },
            ),

            // Optional Support in drawer:
            // ListTile(
            //   leading: const Icon(Icons.support_agent),
            //   title: const Text("Support"),
            //   onTap: () {
            //     Navigator.pop(context);
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (_) => const SupportScreen()),
            //     );
            //   },
            // ),
          ],
        ),
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.directions_bus), label: "Track"),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: "Parcel"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }
}

/// ------------------------------
/// HOME DASHBOARD
/// ------------------------------
class _HomeDashboard extends StatelessWidget {
  const _HomeDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.blue.shade100,
                child: const Icon(Icons.person, size: 35, color: Colors.blue),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome Back!",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    "Track and send your parcels easily",
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 30),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            children: [

              _buildFeatureCard(
                context,
                icon: Icons.local_shipping_outlined,
                title: "Send Parcel",
                color: Colors.orange,
                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ParcelScreen()),
                  );
                },
              ),

              _buildFeatureCard(
                context,
                icon: Icons.directions_bus_filled,
                title: "Track Parcel",
                color: Colors.green,
                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const TrackingScreen()),
                  );
                },
              ),

              _buildFeatureCard(
                context,
                icon: Icons.list_alt,
                title: "Parcel List",
                color: Colors.purple,
                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ParcelListScreen()),
                  );
                },
              ),

              _buildFeatureCard(
                context,
                icon: Icons.support_agent,
                title: "Support",
                color: Colors.redAccent,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const  HelpCenterScreen()),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 40),

          Center(
            child: Text(
              "Powered by Bus & Parcel Tracker",
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              radius: 30,
              child: Icon(icon, color: color, size: 35),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            )
          ],
        ),
      ),
    );
  }
}
