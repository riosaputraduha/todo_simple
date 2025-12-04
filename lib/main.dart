import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pengingat Tugas Kuliah',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const TaskListPage(),
    );
  }
}

// Model sederhana untuk Tugas
class Task {
  final String course; // Mata kuliah
  final String title; // Nama tugas
  final String deadline; // Deadline (sementara pakai String dulu)
  final bool isDone; // Status selesai / belum

  const Task({
    required this.course,
    required this.title,
    required this.deadline,
    this.isDone = false,
  });
}

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  // Untuk awal, kita pakai data dummy dulu
  final List<Task> _tasks = const [
    Task(
      course: 'Pemrograman Mobile',
      title: 'Buat rancangan UI halaman login',
      deadline: '10 Des 2025',
    ),
    Task(
      course: 'Basis Data',
      title: 'Laporan normalisasi tabel',
      deadline: '12 Des 2025',
    ),
    Task(
      course: 'Sistem Informasi Manajemen',
      title: 'Ringkasan materi Bab 3',
      deadline: '15 Des 2025',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengingat Tugas Kuliah')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _tasks.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final task = _tasks[index];

          return Card(
            child: ListTile(
              leading: const Icon(Icons.assignment),
              title: Text(task.title),
              subtitle: Text('${task.course} • Deadline: ${task.deadline}'),
              trailing: Icon(
                task.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              ),
              onTap: () {
                // Nanti di sini kita buat fitur ubah status / edit tugas
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Nanti di sini kita buat ubah status / edit tugas.',
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Nanti di sini kita buat form tambah tugas
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Nanti di sini kita buat form tambah tugas baru.'),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
