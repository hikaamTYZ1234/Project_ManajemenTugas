import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'task.dart';
import 'package:intl/intl.dart';

class StatistikScreen extends StatefulWidget {
  const StatistikScreen({super.key});

  @override
  State<StatistikScreen> createState() => _StatistikScreenState();
}

class _StatistikScreenState extends State<StatistikScreen> {
  List<Task> tasks = [];
  int totalSelesai = 0;
  int highSelesai = 0;
  int mediumSelesai = 0;
  int lowSelesai = 0;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString('tasks');

    if (tasksString != null) {
      final List<dynamic> tasksJson = tasksString
          .split('||')
          .map((e) => e.split('::').map((item) => item.split(':')).toList())
          .toList();

      setState(() {
        tasks = tasksJson.map((taskData) {
          return Task(
            title: taskData[0][1],
            description: taskData[1][1],
            priority: taskData[2][1],
            deadline: DateTime.parse(taskData[3][1]),
            isDone: taskData[4][1] == 'true',
          );
        }).toList();

        _hitungStatistik();
      });
    }
  }

  void _hitungStatistik() {
    totalSelesai = tasks.where((task) => task.isDone).length;
    highSelesai = tasks
        .where((task) => task.isDone && task.priority == 'High')
        .length;
    mediumSelesai = tasks
        .where((task) => task.isDone && task.priority == 'Medium')
        .length;
    lowSelesai = tasks
        .where((task) => task.isDone && task.priority == 'Low')
        .length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Statistik Tugas',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ============ CARD TOTAL TUGAS SELESAI ============
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.blue.shade400, Colors.blue.shade600],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Total Tugas Selesai',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$totalSelesai',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ============ GRAFIK PIE CHART ============
            const Text(
              'Tugas Selesai Berdasarkan Prioritas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              height: 300,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade200,
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    if (highSelesai > 0)
                      PieChartSectionData(
                        value: highSelesai.toDouble(),
                        title: '$highSelesai',
                        color: Colors.red,
                        radius: 50,
                        titleStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    if (mediumSelesai > 0)
                      PieChartSectionData(
                        value: mediumSelesai.toDouble(),
                        title: '$mediumSelesai',
                        color: Colors.orange,
                        radius: 50,
                        titleStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    if (lowSelesai > 0)
                      PieChartSectionData(
                        value: lowSelesai.toDouble(),
                        title: '$lowSelesai',
                        color: Colors.green,
                        radius: 50,
                        titleStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    if (highSelesai == 0 &&
                        mediumSelesai == 0 &&
                        lowSelesai == 0)
                      PieChartSectionData(
                        value: 1,
                        title: '0',
                        color: Colors.grey.shade300,
                        radius: 50,
                        titleStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ============ LEGEND ============
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildLegendItem('High', Colors.red, highSelesai),
                  _buildLegendItem('Medium', Colors.orange, mediumSelesai),
                  _buildLegendItem('Low', Colors.green, lowSelesai),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ============ DAFTAR TUGAS SELESAI ============
            const Text(
              'Tugas yang Sudah Selesai',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (tasks.where((task) => task.isDone).isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada tugas selesai',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tasks.where((task) => task.isDone).length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final task = tasks
                      .where((task) => task.isDone)
                      .toList()[index];
                  return Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: task.priority == 'High'
                              ? Colors.red.shade50
                              : task.priority == 'Medium'
                              ? Colors.orange.shade50
                              : Colors.green.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          task.priority == 'High'
                              ? Icons.priority_high
                              : task.priority == 'Medium'
                              ? Icons.remove
                              : Icons.low_priority,
                          color: task.priority == 'High'
                              ? Colors.red
                              : task.priority == 'Medium'
                              ? Colors.orange
                              : Colors.green,
                        ),
                      ),
                      title: Text(task.title),
                      subtitle: Text(
                        DateFormat('dd MMM yyyy').format(task.deadline),
                      ),
                      trailing: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, int count) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text('$label: $count', style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}
