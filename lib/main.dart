import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // 🔹 VARIABLES (Data Handling)
  double score = 0;
  int productiveMinutes = 0;
  int distractingMinutes = 0;
  String result = "No data yet";
  List<Map<String, dynamic>> tasks = [];

  // load data when app start
  @override
  void initState() {
    super.initState();
    loadData();
  }

  // save data
  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    String taskData = jsonEncode(tasks);

    await prefs.setString('tasks', taskData);
    await prefs.setInt('productiveMinutes', productiveMinutes);
    await prefs.setInt('distractingMinutes', distractingMinutes);
  }

  // load data
  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    String? taskData = prefs.getString('tasks');

    if (taskData != null) {
      List decoded = jsonDecode(taskData);
      tasks = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    productiveMinutes = prefs.getInt('productiveMinutes') ?? 0;
    distractingMinutes = prefs.getInt('distractingMinutes') ?? 0;

    int total = productiveMinutes + distractingMinutes;
    score = total == 0 ? 0 : (productiveMinutes / total) * 100;
    result = total == 0 ? "No data yet" : (score >= 70 ? "Doing Great! 🚀" : "Keep Focusing! 🎯");

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // 🔹 DYNAMIC STATUS (Color & Icon)
    Color statusColor = score >= 70
        ? Colors.green
        : (score >= 40 ? Colors.orange : Colors.red);

    IconData statusIcon = score >= 70
        ? Icons.rocket_launch
        : (score >= 40 ? Icons.bolt : Icons.trending_down);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Productivity Analyzer", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔹 MODERN SUMMARY CARD
            Card(
              elevation: 8,
              shadowColor: statusColor.withOpacity(0.3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(statusIcon, color: statusColor, size: 32),
                        const SizedBox(width: 12),
                        Text(
                          "${score.toStringAsFixed(1)}%",
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                    const Text("Productivity Score", style: TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 20),
                    // 🔹 PROGRESS BAR
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: score / 100,
                        minHeight: 8,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatTile("Productive", productiveMinutes, Colors.green),
                        Container(width: 1, height: 40, color: Colors.grey[300]),
                        _buildStatTile("Distracting", distractingMinutes, Colors.red),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        result,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 DYNAMIC ADD BUTTON
            ElevatedButton.icon(
              onPressed: openTaskDialog,
              icon: const Icon(Icons.add_rounded, size: 28),
              label: const Text("ADD TASK", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              style: ElevatedButton.styleFrom(
                backgroundColor: statusColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 4,
              ),
            ),

            const SizedBox(height: 25),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Recent Activities",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
            ),
            const SizedBox(height: 10),

            // 🔹 IMPROVED TASK LIST
            Expanded(
              child: tasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text("No activities recorded yet", style: TextStyle(color: Colors.grey[400], fontSize: 16)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: tasks.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        var task = tasks[index];
                        bool isProd = task["isProductive"];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: (isProd ? Colors.green : Colors.red).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isProd ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                color: isProd ? Colors.green : Colors.red,
                              ),
                            ),
                            title: Text(
                              task["title"],
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Text(
                              "${task["minutes"]} minutes spent",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                              onPressed: () => deleteTask(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 STAT TILE HELPER
  Widget _buildStatTile(String label, int value, Color color) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text("$value m", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  // 🔹 DIALOG FUNCTION
  void openTaskDialog() {
    TextEditingController titleController = TextEditingController();
    TextEditingController minutesController = TextEditingController();
    bool isProductive = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text("New Activity", style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: "What did you do?",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.edit_note),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: minutesController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Minutes spent",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.timer_outlined),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: Text(isProductive ? "Productive" : "Distracting",
                        style: TextStyle(
                            color: isProductive ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold)),
                    value: isProductive,
                    activeColor: Colors.green,
                    inactiveThumbColor: Colors.red,
                    onChanged: (value) => setStateDialog(() => isProductive = value),
                  ),
                ],
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("CANCEL", style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  onPressed: () {
                    int minutes = int.tryParse(minutesController.text) ?? 0;
                    if (minutes <= 0) return;

                    setState(() {
                      tasks.insert(0, {
                        "title": titleController.text.isEmpty
                            ? "Untitled Activity"
                            : titleController.text,
                        "minutes": minutes,
                        "isProductive": isProductive,
                      });

                      if (isProductive) {
                        productiveMinutes += minutes;
                      } else {
                        distractingMinutes += minutes;
                      }

                      int total = productiveMinutes + distractingMinutes;
                      score = total == 0 ? 0 : (productiveMinutes / total) * 100;
                      result = score >= 70 ? "Doing Great! 🚀" : "Keep Focusing! 🎯";
                    });

                    saveData();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("SAVE"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 🔹 DELETE TASK
  void deleteTask(int index) {
    setState(() {
      var task = tasks[index];
      if (task["isProductive"]) {
        productiveMinutes -= task["minutes"] as int;
      } else {
        distractingMinutes -= task["minutes"] as int;
      }
      tasks.removeAt(index);

      int total = productiveMinutes + distractingMinutes;
      if (total == 0) {
        score = 0;
        result = "No data yet";
      } else {
        score = (productiveMinutes / total) * 100;
        result = score >= 70 ? "Doing Great! 🚀" : "Keep Focusing! 🎯";
      }
    });
    saveData();
  }
}
