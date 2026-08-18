import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final String _dbUrl =
      "https://iotcalista-default-rtdb.asia-southeast1.firebasedatabase.app";
  late DatabaseReference scheduleRef;
  late DatabaseReference poolRef;
  late DatabaseReference historyRef;

  List<Map<String, dynamic>> schedules = [];
  bool isLoading = true;
  Timer? _bgTimer;

  @override
  void initState() {
    super.initState();
    scheduleRef = FirebaseDatabase.instanceFor(
            app: FirebaseDatabase.instance.app, databaseURL: _dbUrl)
        .ref()
        .child('schedules');
    poolRef = FirebaseDatabase.instanceFor(
            app: FirebaseDatabase.instance.app, databaseURL: _dbUrl)
        .ref()
        .child('pHData');
    historyRef = FirebaseDatabase.instanceFor(
            app: FirebaseDatabase.instance.app, databaseURL: _dbUrl)
        .ref()
        .child('history');
    loadSchedules();
    startLiveTimer();
  }

  @override
  void dispose() {
    _bgTimer?.cancel();
    super.dispose();
  }

  void loadSchedules() {
    scheduleRef.onValue.listen((event) {
      if (event.snapshot.value != null && mounted) {
        List<Map<String, dynamic>> tempList = [];
        if (event.snapshot.value is Map) {
          final data = event.snapshot.value as Map<dynamic, dynamic>;
          data.forEach((key, value) {
            if (value is Map) {
              tempList.add({
                'id': key,
                'date': value['date'] ?? '',
                'time': value['time'] ?? '08:00',
                'duration': value['duration'] ?? '30 min',
                'durationMs': value['durationMs'] ?? 1800000,
              });
            }
          });
        }
        setState(() {
          schedules = tempList;
          isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            schedules = [];
            isLoading = false;
          });
        }
      }
    }, onError: (error) {
      if (mounted) setState(() => isLoading = false);
    });
  }

  void startLiveTimer() {
    _bgTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (schedules.isEmpty) return;

      final now = DateTime.now();
      final currentDateStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

      int currentHour = now.hour;
      int currentMinute = now.minute;
      String currentAmPm = currentHour >= 12 ? "PM" : "AM";
      if (currentHour > 12) currentHour -= 12;
      if (currentHour == 0) currentHour = 12;
      final currentTimeStr =
          "$currentHour:${currentMinute.toString().padLeft(2, '0')} $currentAmPm";

      for (var schedule in schedules) {
        if (schedule['date'] == currentDateStr &&
            schedule['time'] == currentTimeStr) {
          final snapshot = await poolRef.get();
          String phAtTime = "0.0";
          String tempAtTime = "0.0";
          String tankAtTime = "0";

          if (snapshot.exists && snapshot.value is Map) {
            final poolData = snapshot.value as Map<dynamic, dynamic>;
            phAtTime = poolData['currentPH']?.toString() ?? phAtTime;
            tempAtTime = poolData['temperature']?.toString() ?? tempAtTime;
            tankAtTime = poolData['tank_level']?.toString() ?? tankAtTime;
          }

          await poolRef.update({'pump1': 'RUNNING'});

          int durationMs = schedule['durationMs'] ?? 1800000;
          String schedTime = schedule['time'];
          String schedDuration = schedule['duration'];

          Timer(Duration(milliseconds: durationMs), () async {
            await poolRef.update({'pump1': 'OFF'});

            await historyRef.push().set({
              'time': schedTime,
              'duration': schedDuration,
              'ph': phAtTime,
              'temp': tempAtTime,
              'tank': tankAtTime,
              'pump': 'Pump 1',
              'timestamp': DateTime.now().toIso8601String(),
            });
          });

          await deleteSchedule(schedule['id']);
          break;
        }
      }
    });
  }

  void addSchedule() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (pickedDate == null) return;

    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime == null) return;

    int selectedHours = 0;
    int selectedMinutes = 30;

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Select Duration"),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  DropdownButton<int>(
                    value: selectedHours,
                    items: List.generate(
                        24,
                        (i) =>
                            DropdownMenuItem(value: i, child: Text("$i hrs"))),
                    onChanged: (val) =>
                        setDialogState(() => selectedHours = val ?? 0),
                  ),
                  DropdownButton<int>(
                    value: selectedMinutes,
                    items: List.generate(
                        12,
                        (i) => DropdownMenuItem(
                            value: i * 5, child: Text("${i * 5} min"))),
                    onChanged: (val) =>
                        setDialogState(() => selectedMinutes = val ?? 0),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );

    String durationText = "";
    if (selectedHours > 0) durationText += "$selectedHours hrs ";
    durationText += "$selectedMinutes min";

    int totalMilliseconds =
        ((selectedHours * 60) + selectedMinutes) * 60 * 1000;

    final formattedDate =
        "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
    final formattedTime = pickedTime.format(context);

    await scheduleRef.push().set({
      'date': formattedDate,
      'time': formattedTime,
      'duration': durationText,
      'durationMs': totalMilliseconds,
      'status': 'Active',
    });
  }

  Future<void> deleteSchedule(String id) async {
    await scheduleRef.child(id).remove();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0077BE),
        elevation: 0,
        title: const Text("Schedule", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addSchedule,
        backgroundColor: const Color(0xFF0077BE),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : schedules.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.schedule, size: 80, color: Colors.grey),
                      SizedBox(height: 10),
                      Text("No schedules yet",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 5),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F4F8),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.access_time,
                                    color: Color(0xFF0077BE)),
                              ),
                              const SizedBox(width: 15),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${schedules[index]['date']} | ${schedules[index]['time']}",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    "Duration: ${schedules[index]['duration']}",
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () =>
                                deleteSchedule(schedules[index]['id']),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
