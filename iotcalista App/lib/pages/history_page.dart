import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final String _dbUrl =
      "https://iotcalista-default-rtdb.asia-southeast1.firebasedatabase.app";
  late DatabaseReference historyRef;
  List<Map<String, dynamic>> historyData = [];
  bool isLoading = true;

  double avgPh = 0.0;

  @override
  void initState() {
    super.initState();
    historyRef = FirebaseDatabase.instanceFor(
            app: FirebaseDatabase.instance.app, databaseURL: _dbUrl)
        .ref()
        .child('history');
    loadHistory();
  }

  void loadHistory() {
    historyRef.onValue.listen((event) {
      if (event.snapshot.value != null && mounted) {
        List<Map<String, dynamic>> tempList = [];
        double totalPh = 0;

        if (event.snapshot.value is Map) {
          final data = event.snapshot.value as Map<dynamic, dynamic>;
          data.forEach((key, value) {
            if (value is Map) {
              double phVal = double.tryParse(value['ph'].toString()) ?? 0.0;

              totalPh += phVal;

              tempList.add({
                'id': key,
                'time': value['time'] ?? '--:--',
                'duration': value['duration'] ?? '-- min',
                'ph': phVal,
                'tank': value['tank']?.toString() ?? '--',
                'pump': value['pump'] ?? 'Pump',
                'timestamp': value['timestamp'] ?? '',
              });
            }
          });
        }

        tempList.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

        setState(() {
          historyData = tempList;
          avgPh = tempList.isEmpty ? 0.0 : totalPh / tempList.length;
          isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            historyData = [];
            avgPh = 0.0;
            isLoading = false;
          });
        }
      }
    }, onError: (error) {
      if (mounted) setState(() => isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0077BE),
        elevation: 0,
        title: const Text("History", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF0077BE)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                            "Avg pH",
                            avgPh == 0.0 ? "--" : avgPh.toStringAsFixed(2),
                            Icons.water_drop,
                            const Color(0xFF48C9B0)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildSummaryCard(
                            "Readings",
                            historyData.length.toString(),
                            Icons.history,
                            const Color(0xFF3498DB)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Detailed Readings History",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF003B5C)),
                        ),
                        const SizedBox(height: 15),
                        historyData.isEmpty
                            ? const Center(
                                child: Text("No readings recorded yet.",
                                    style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: historyData.length,
                                itemBuilder: (context, index) {
                                  final data = historyData[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F4F8),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 4,
                                          height: 45,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF0077BE),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(data['time'],
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14)),
                                            Text("Ran for: ${data['duration']}",
                                                style: const TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 11)),
                                            Text(data['pump'],
                                                style: const TextStyle(
                                                    color: Color(0xFF0077BE),
                                                    fontSize: 11,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ],
                                        ),
                                        const Spacer(),
                                        Column(
                                          children: [
                                            const Text("pH",
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.grey)),
                                            Text(
                                                data['ph'] == 0.0
                                                    ? "--"
                                                    : data['ph'].toString(),
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13)),
                                          ],
                                        ),
                                        const SizedBox(width: 25),
                                        Column(
                                          children: [
                                            const Text("Tank",
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.grey)),
                                            Text(
                                                data['tank'] == '--'
                                                    ? "--"
                                                    : "${data['tank']}%",
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                    color: Color(0xFF0077BE))),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 5),
          Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          Text(value,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
