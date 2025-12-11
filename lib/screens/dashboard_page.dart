import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_api_service.dart';
import '../widgets/stat_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TaskApiService _api = TaskApiService();

  bool _isLoading = false;
  String? _error;
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _api.fetchTasks();
      setState(() => _tasks = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int get total => _tasks.length;
  int get done => _tasks.where((t) => t.isDone).length;
  int get pending => _tasks.where((t) => !t.isDone).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading && _tasks.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Gagal memuat dashboard'),
                    const SizedBox(height: 8),
                    Text(_error!),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _load,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Total',
                          value: total.toString(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StatCard(
                          title: 'Belum',
                          value: pending.toString(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StatCard(
                          title: 'Selesai',
                          value: done.toString(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ProgressCard(total: total, done: done),
                  const SizedBox(height: 16),
                  _NearestTasksCard(tasks: _tasks),
                ],
              ),
            ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final int total;
  final int done;

  const _ProgressCard({required this.total, required this.done});

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Progress penyelesaian'),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 8),
            Text('$done dari $total tugas selesai'),
          ],
        ),
      ),
    );
  }
}

class _NearestTasksCard extends StatelessWidget {
  final List<Task> tasks;

  const _NearestTasksCard({required this.tasks});

  @override
  Widget build(BuildContext context) {
    final upcoming = tasks.where((t) => !t.isDone).take(3).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tugas belum selesai'),
            const SizedBox(height: 8),
            if (upcoming.isEmpty)
              const Text('Tidak ada tugas yang belum selesai.'),
            for (final t in upcoming)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.assignment_outlined),
                title: Text(t.title),
                subtitle: Text('${t.course} • ${t.deadline}'),
              ),
          ],
        ),
      ),
    );
  }
}
