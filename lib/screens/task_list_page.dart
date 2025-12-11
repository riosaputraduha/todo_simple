import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_api_service.dart';
import '../widgets/task_tile.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final TaskApiService _apiService = TaskApiService();
  final List<Task> _tasks = [];

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTasksFromApi();
  }

  Future<void> _loadTasksFromApi() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final tasks = await _apiService.fetchTasks();
      setState(() {
        _tasks
          ..clear()
          ..addAll(tasks);
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showAddTaskDialog() {
    final courseController = TextEditingController();
    final titleController = TextEditingController();
    final deadlineController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Tambah Tugas Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: courseController,
                  decoration: const InputDecoration(
                    labelText: 'Mata kuliah',
                    hintText: 'Contoh: Pemrograman Mobile',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Nama tugas',
                    hintText: 'Contoh: Tugas 1 - Layout Login',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: deadlineController,
                  decoration: const InputDecoration(
                    labelText: 'Deadline',
                    hintText: 'Contoh: 20 Des 2025',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final course = courseController.text.trim();
                final title = titleController.text.trim();
                final deadline = deadlineController.text.trim();

                if (course.isEmpty || title.isEmpty || deadline.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Lengkapi semua field terlebih dahulu.'),
                    ),
                  );
                  return;
                }

                // Tutup dialog dulu biar UI terasa responsif
                Navigator.of(dialogContext).pop();

                try {
                  final newTask = Task(
                    course: course,
                    title: title,
                    deadline: deadline,
                    isDone: false,
                  );

                  final created = await _apiService.createTask(newTask);

                  setState(() {
                    _tasks.add(created);
                  });
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menambah tugas: $e')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _toggleTaskStatus(Task task) async {
    final oldValue = task.isDone;

    setState(() {
      task.isDone = !task.isDone;
    });

    try {
      await _apiService.updateTask(task);
    } catch (e) {
      // rollback kalau gagal
      setState(() {
        task.isDone = oldValue;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengubah status: $e')));
    }
  }

  Future<void> _deleteTask(Task task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Tugas'),
          content: Text('Yakin ingin menghapus tugas:\n"${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    try {
      if (task.id == null) {
        throw Exception('Task id null');
      }

      await _apiService.deleteTask(task.id!);

      setState(() {
        _tasks.remove(task);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus tugas: $e')));
    }
  }

  List<Task> _filteredTasks(int tabIndex) {
    if (tabIndex == 1) {
      return _tasks.where((t) => !t.isDone).toList();
    }
    if (tabIndex == 2) {
      return _tasks.where((t) => t.isDone).toList();
    }
    return _tasks;
  }

  Widget _buildTaskList(int tabIndex) {
    // Loading hanya full-screen jika data kosong
    if (_isLoading && _tasks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error state
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Terjadi kesalahan:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(_errorMessage!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadTasksFromApi,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = _filteredTasks(tabIndex);

    if (_tasks.isEmpty) {
      return const Center(
        child: Text('Belum ada tugas. Tekan tombol + untuk menambah.'),
      );
    }

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          tabIndex == 1
              ? 'Semua tugas sudah selesai 🎉'
              : 'Belum ada tugas selesai.',
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final task = filtered[index];

        // return Card(
        //   child: ListTile(
        //     leading: Icon(
        //       task.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
        //     ),
        //     title: Text(
        //       task.title,
        //       style: TextStyle(
        //         decoration: task.isDone
        //             ? TextDecoration.lineThrough
        //             : TextDecoration.none,
        //       ),
        //     ),
        //     subtitle: Text('${task.course} • Deadline: ${task.deadline}'),
        //     trailing: IconButton(
        //       icon: const Icon(Icons.delete),
        //       onPressed: () => _deleteTask(task),
        //     ),
        //     onTap: () => _toggleTaskStatus(task),
        //   ),
        // );

        return TaskTile(
          task: task,
          onToggle: () => _toggleTaskStatus(task),
          onDelete: () => _deleteTask(task),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pengingat Tugas Kuliah'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: _loadTasksFromApi,
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Semua'),
              Tab(text: 'Belum Selesai'),
              Tab(text: 'Selesai'),
            ],
          ),
        ),
        body: TabBarView(
          children: [_buildTaskList(0), _buildTaskList(1), _buildTaskList(2)],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddTaskDialog,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
