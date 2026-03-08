import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'task.dart';
import 'add_edit_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> tasks = [];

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
      });
    } else {
      _addSampleTasks();
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> tasksString = tasks.map((task) {
      return 'title:${task.title}::description:${task.description}::priority:${task.priority}::deadline:${task.deadline.toIso8601String()}::isDone:${task.isDone}';
    }).toList();

    await prefs.setString('tasks', tasksString.join('||'));
  }

  void _addSampleTasks() {
    tasks.addAll([
      Task(
        title: 'Belajar Flutter',
        description: 'Membuat aplikasi Task Manager',
        priority: 'High',
        deadline: DateTime(2026, 3, 9),
        isDone: false,
      ),
      Task(
        title: 'Olahraga',
        description: 'Jogging pagi 30 menit',
        priority: 'Medium',
        deadline: DateTime(2026, 3, 8),
        isDone: true,
      ),
      Task(
        title: 'Meeting Proyek',
        description: 'Diskusi dengan tim tentang fitur baru',
        priority: 'Low',
        deadline: DateTime(2026, 3, 7),
        isDone: true,
      ),
      Task(
        title: 'Membaca Buku',
        description: 'Buku Flutter untuk pemula',
        priority: 'Low',
        deadline: DateTime(2026, 3, 10),
        isDone: false,
      ),
    ]);
    _saveTasks();
  }

  void _addTask(Task task) {
    setState(() {
      tasks.add(task);
    });
    _saveTasks();
  }

  void _updateTask(Task oldTask, Task newTask) {
    setState(() {
      final index = tasks.indexOf(oldTask);
      if (index != -1) {
        tasks[index] = newTask;
      }
    });
    _saveTasks();
  }

  void _deleteTask(Task task) {
    setState(() {
      tasks.remove(task);
    });
    _saveTasks();
  }

  void _toggleTaskStatus(Task task) {
    setState(() {
      final index = tasks.indexOf(task);
      if (index != -1) {
        tasks[index] = task.copyWith(isDone: !task.isDone);
      }
    });
    _saveTasks();
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red.shade100;
      case 'Medium':
        return Colors.orange.shade100;
      case 'Low':
        return Colors.green.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  IconData _getPriorityIcon(String priority) {
    switch (priority) {
      case 'High':
        return Icons.priority_high;
      case 'Medium':
        return Icons.remove;
      case 'Low':
        return Icons.low_priority;
      default:
        return Icons.task;
    }
  }

  // ============ FUNGSI BARU: ICON OTOMATIS BERDASARKAN JUDUL ============
  IconData _getIconByTitle(String title) {
    String lowerTitle = title.toLowerCase();

    if (lowerTitle.contains('olahraga') ||
        lowerTitle.contains('lari') ||
        lowerTitle.contains('gym') ||
        lowerTitle.contains('sport') ||
        lowerTitle.contains('jogging')) {
      return Icons.sports_soccer; // Icon olahraga
    } else if (lowerTitle.contains('flutter') ||
        lowerTitle.contains('belajar') ||
        lowerTitle.contains('buku') ||
        lowerTitle.contains('membaca') ||
        lowerTitle.contains('pemrograman')) {
      return Icons.menu_book; // Icon buku
    } else if (lowerTitle.contains('meeting') ||
        lowerTitle.contains('rapat') ||
        lowerTitle.contains('diskusi')) {
      return Icons.groups; // Icon meeting
    } else if (lowerTitle.contains('makan') ||
        lowerTitle.contains('sarapan') ||
        lowerTitle.contains('makanan')) {
      return Icons.restaurant; // Icon makanan
    } else if (lowerTitle.contains('tidur') ||
        lowerTitle.contains('istirahat')) {
      return Icons.bed; // Icon tidur
    } else if (lowerTitle.contains('kerja') ||
        lowerTitle.contains('kantor') ||
        lowerTitle.contains('proyek')) {
      return Icons.work; // Icon kerja
    } else {
      return Icons.task_alt; // Icon default
    }
  }

  void _showDeleteDialog(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Tugas'),
          content: Text('Yakin hapus "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                _deleteTask(task);
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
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
          'Daftar Tugas',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: false,
      ),

      body: tasks.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final task = tasks[index];
                return _buildTaskCard(task);
              },
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddEditDetailScreen(onSave: (task) => _addTask(task)),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
        backgroundColor: Colors.blue.shade600,
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditDetailScreen(
                task: task,
                isDetailMode: true,
                onDelete: () => _deleteTask(task),
                onToggleStatus: () => _toggleTaskStatus(task),
                onEdit: (updatedTask) => _updateTask(task, updatedTask),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getPriorityColor(task.priority),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  // GANTI: Pakai _getIconByTitle
                  _getIconByTitle(task.title),
                  color: task.priority == 'High'
                      ? Colors.red.shade900
                      : task.priority == 'Medium'
                      ? Colors.orange.shade900
                      : Colors.green.shade900,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              decoration: task.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isDone ? Colors.grey : Colors.black87,
                            ),
                          ),
                        ),
                        if (task.isDone)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Selesai',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('dd MMM yyyy').format(task.deadline),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade400,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.flag,
                          size: 14,
                          color: task.priority == 'High'
                              ? Colors.red
                              : task.priority == 'Medium'
                              ? Colors.orange
                              : Colors.green,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          task.priority,
                          style: TextStyle(
                            fontSize: 12,
                            color: task.priority == 'High'
                                ? Colors.red
                                : task.priority == 'Medium'
                                ? Colors.orange
                                : Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddEditDetailScreen(
                            task: task,
                            onSave: (updatedTask) =>
                                _updateTask(task, updatedTask),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit, size: 20),
                    color: Colors.blue,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                  ),
                  IconButton(
                    onPressed: () => _showDeleteDialog(context, task),
                    icon: const Icon(Icons.delete, size: 20),
                    color: Colors.red,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.task_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Belum Ada Tugas',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tambahkan tugas baru dengan menekan\ntombol + di bawah',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
