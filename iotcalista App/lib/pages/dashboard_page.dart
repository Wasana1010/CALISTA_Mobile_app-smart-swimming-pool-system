import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'schedule_page.dart';
import 'history_page.dart';
import 'profile_page.dart';
import 'login_page.dart';

class DashboardPage extends StatefulWidget {
  final String email;
  final String firstName;
  final String lastName;
  final String phoneNumber;

  const DashboardPage({
    super.key,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  dynamic _readValue(Map<dynamic, dynamic> data, List<String> path,
      {dynamic fallback}) {
    dynamic current = data;
    for (final key in path) {
      if (current is Map) {
        current = current[key];
      } else {
        return fallback;
      }
    }
    return current ?? fallback;
  }

  String _readStringValue(
      Map<dynamic, dynamic> data, List<String> path, String fallback) {
    final value = _readValue(data, path, fallback: fallback);
    if (value == null) return fallback;
    return value.toString();
  }

  double _readDoubleValue(
      Map<dynamic, dynamic> data, List<String> path, double fallback) {
    final value = _readValue(data, path, fallback: fallback);
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  bool _readBoolValue(
      Map<dynamic, dynamic> data, List<String> path, bool fallback) {
    final value = _readValue(data, path, fallback: fallback);
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.toLowerCase();
      if (normalized == 'on' ||
          normalized == 'true' ||
          normalized == 'running') {
        return true;
      }
      if (normalized == 'off' ||
          normalized == 'false' ||
          normalized == 'stopped') {
        return false;
      }
    }
    return fallback;
  }

  String _readPumpState(Map<dynamic, dynamic> data, List<String> preferred,
      List<String> fallback) {
    final preferredValue = _readValue(data, preferred, fallback: null);
    if (preferredValue != null) return preferredValue.toString();
    final fallbackValue = _readValue(data, fallback, fallback: 'OFF');
    return fallbackValue?.toString() ?? 'OFF';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4F8),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {},
        ),
        title: const Row(
          children: [
            Icon(Icons.pool, color: Colors.white),
            SizedBox(width: 10),
            Text("CALISTA",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: const Color(0xFF0077BE),
        actions: [
          IconButton(
              icon: const Icon(Icons.badge, color: Colors.white),
              onPressed: () {}),
          IconButton(
              icon: const Icon(Icons.person, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(
                      email: widget.email,
                      firstName: widget.firstName,
                      lastName: widget.lastName,
                      phoneNumber: widget.phoneNumber,
                    ),
                  ),
                );
              }),
          IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginPage(),
                    ),
                  );
                }
              }),
        ],
      ),
      body: StreamBuilder(
        stream: _dbRef.onValue,
        builder: (context, snapshot) {
          Map<dynamic, dynamic> data = {};
          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            final value = snapshot.data!.snapshot.value;
            if (value is Map) {
              data = Map<dynamic, dynamic>.from(value);
            }
          }

          final phData = data['phData'] is Map
              ? Map<dynamic, dynamic>.from(data['phData'] as Map)
              : <dynamic, dynamic>{};
          final statusData = data['status'] is Map
              ? Map<dynamic, dynamic>.from(data['status'] as Map)
              : <dynamic, dynamic>{};
          final chemicalControl = data['chemicalControl'] is Map
              ? Map<dynamic, dynamic>.from(data['chemicalControl'] as Map)
              : <dynamic, dynamic>{};
          final chemicalTank = data['chemicalTank'] is Map
              ? Map<dynamic, dynamic>.from(data['chemicalTank'] as Map)
              : <dynamic, dynamic>{};

          final ph = _readStringValue(phData, ['currentPH'], '7.2');
          final online = _readBoolValue(statusData, ['online'], true);
          final acidTankLevel =
              _readDoubleValue(chemicalTank, ['acid'], 80.0).clamp(0.0, 100.0);
          final baseTankLevel =
              _readDoubleValue(chemicalTank, ['base'], 75.0).clamp(0.0, 100.0);
          final acidPumpState = _readPumpState(
            chemicalControl,
            ['acidPump'],
            ['pump1'],
          ).toUpperCase();
          final basePumpState = _readPumpState(
            chemicalControl,
            ['basePump'],
            ['pump2'],
          ).toUpperCase();

          final bool acidPumpOn = acidPumpState == 'ON' ||
              acidPumpState == 'RUNNING' ||
              acidPumpState == 'TRUE';
          final bool basePumpOn = basePumpState == 'ON' ||
              basePumpState == 'RUNNING' ||
              basePumpState == 'TRUE';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        backgroundColor: Color(0xFFE8F4F8),
                        child: Icon(Icons.person,
                            color: Color(0xFF0077BE), size: 30),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Welcome back,",
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                            Text(
                              "${widget.firstName} ${widget.lastName}",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: online
                              ? Colors.green.withOpacity(0.12)
                              : Colors.red.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: online ? Colors.green : Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              online ? 'Online' : 'Offline',
                              style: TextStyle(
                                color: online ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0077BE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.opacity, color: Colors.white, size: 40),
                      const SizedBox(height: 5),
                      const Text("pH Level",
                          style:
                              TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 5),
                      Text(
                        ph,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Text("Optimal",
                            style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Column(
                  children: [
                    _tankCard(
                      title: 'Acid Tank',
                      value: acidTankLevel,
                      color: const Color(0xFF1E88E5),
                      icon: Icons.science,
                    ),
                    const SizedBox(height: 12),
                    _tankCard(
                      title: 'Base Tank',
                      value: baseTankLevel,
                      color: const Color(0xFF43A047),
                      icon: Icons.water_drop,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: acidPumpOn
                              ? const Color(0xFFD6EAF8)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: acidPumpOn
                              ? Border.all(color: const Color(0xFF0077BE))
                              : null,
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.bolt,
                                color: Color(0xFF0077BE), size: 30),
                            const SizedBox(height: 6),
                            const Text("Pump 1",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const Text("Acid Pump",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 10),
                            Switch.adaptive(
                              value: acidPumpOn,
                              activeColor: const Color(0xFF0077BE),
                              onChanged: (value) async {
                                await _dbRef
                                    .child('chemicalControl')
                                    .update({'acidPump': value});
                              },
                            ),
                            Text(
                              acidPumpOn ? 'ON' : 'OFF',
                              style: TextStyle(
                                color: acidPumpOn ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: basePumpOn
                              ? const Color(0xFFE6F5EA)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: basePumpOn
                              ? Border.all(color: Colors.green)
                              : null,
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.science,
                                color: Colors.green, size: 30),
                            const SizedBox(height: 6),
                            const Text("Pump 2",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const Text("Base Pump",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 10),
                            Switch.adaptive(
                              value: basePumpOn,
                              activeColor: Colors.green,
                              onChanged: (value) async {
                                await _dbRef
                                    .child('chemicalControl')
                                    .update({'basePump': value});
                              },
                            ),
                            Text(
                              basePumpOn ? 'ON' : 'OFF',
                              style: TextStyle(
                                color: basePumpOn ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SchedulePage(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.access_time,
                                  color: Color(0xFF0077BE), size: 30),
                              SizedBox(height: 5),
                              Text("Schedule",
                                  style: TextStyle(color: Color(0xFF0077BE))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HistoryPage(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.history,
                                  color: Color(0xFF0077BE), size: 30),
                              SizedBox(height: 5),
                              Text("History",
                                  style: TextStyle(color: Color(0xFF0077BE))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _tankCard({
    required String title,
    required double value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (value / 100).clamp(0.0, 1.0),
            minHeight: 12,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 8),
          Text(
            '${value.toStringAsFixed(0)}%',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
