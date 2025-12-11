import 'package:flutter/material.dart';
import '../models/schedule_item.dart';
import '../services/timetable_api_service.dart';
import '../widgets/schedule_tile.dart';

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  final TimetableApiService _api = TimetableApiService();
  final List<ScheduleItem> _items = [];

  bool _isLoading = false;
  String? _errorMessage;

  static const List<String> _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  @override
  void initState() {
    super.initState();
    _loadFromApi();
  }

  Future<void> _loadFromApi({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final data = await _api.fetchTimetables();
      setState(() {
        _items
          ..clear()
          ..addAll(data);
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted && showLoading) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  List<ScheduleItem> _itemsByDay(String day) {
    final list = _items.where((i) => i.day == day).toList();
    list.sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  void _showAddEditDialog({ScheduleItem? existing}) {
    final courseC = TextEditingController(text: existing?.course ?? '');
    final startC = TextEditingController(text: existing?.start ?? '');
    final endC = TextEditingController(text: existing?.end ?? '');
    final roomC = TextEditingController(text: existing?.room ?? '');

    String selectedDay = existing?.day ?? _days.first;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return AlertDialog(
              title: Text(existing == null ? 'Tambah Jadwal' : 'Edit Jadwal'),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedDay,
                      items: _days
                          .map(
                            (d) => DropdownMenuItem(value: d, child: Text(d)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setLocalState(() => selectedDay = v);
                      },
                      decoration: const InputDecoration(labelText: 'Hari'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: courseC,
                      decoration: const InputDecoration(
                        labelText: 'Mata kuliah',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: startC,
                      decoration: const InputDecoration(
                        labelText: 'Jam mulai',
                        hintText: '08:00',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: endC,
                      decoration: const InputDecoration(
                        labelText: 'Jam selesai',
                        hintText: '09:40',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: roomC,
                      decoration: const InputDecoration(labelText: 'Ruang'),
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
                    final course = courseC.text.trim();
                    final start = startC.text.trim();
                    final end = endC.text.trim();
                    final room = roomC.text.trim();

                    if (course.isEmpty || start.isEmpty || end.isEmpty) {
                      return;
                    }

                    Navigator.of(dialogContext).pop();

                    if (existing == null) {
                      await _createItem(
                        ScheduleItem(
                          course: course,
                          day: selectedDay,
                          start: start,
                          end: end,
                          room: room,
                        ),
                      );
                    } else {
                      await _updateItem(
                        existing.copyWith(
                          course: course,
                          day: selectedDay,
                          start: start,
                          end: end,
                          room: room,
                        ),
                      );
                    }
                  },
                  child: Text(existing == null ? 'Simpan' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _createItem(ScheduleItem item) async {
    try {
      final created = await _api.createTimetable(item);
      setState(() => _items.add(created));
    } catch (e) {
      _showSnack('Gagal menambah jadwal: $e');
    }
  }

  Future<void> _updateItem(ScheduleItem item) async {
    try {
      final updated = await _api.updateTimetable(item);
      final idx = _items.indexWhere((x) => x.id == updated.id);
      if (idx != -1) {
        setState(() => _items[idx] = updated);
      }
    } catch (e) {
      _showSnack('Gagal mengubah jadwal: $e');
    }
  }

  Future<void> _confirmDelete(ScheduleItem item) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Jadwal'),
          content: Text('Yakin ingin menghapus jadwal:\n"${item.course}"?'),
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

    if (item.id == null) {
      _showSnack('Jadwal tidak memiliki id');
      return;
    }

    final backupIndex = _items.indexOf(item);

    setState(() => _items.remove(item));

    try {
      await _api.deleteTimetable(item.id!);
    } catch (e) {
      setState(() {
        if (backupIndex < 0 || backupIndex > _items.length) {
          _items.add(item);
        } else {
          _items.insert(backupIndex, item);
        }
      });
      _showSnack('Gagal menghapus jadwal: $e');
    }
  }

  Widget _emptyStateList(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 80),
        Center(child: Text(message)),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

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
                onPressed: _loadFromApi,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_items.isEmpty) {
      return _emptyStateList(
        'Belum ada jadwal. Tekan tombol + untuk menambah.\n'
        'Tarik ke bawah untuk refresh.',
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: _days.length,
      itemBuilder: (context, index) {
        final day = _days[index];
        final items = _itemsByDay(day);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (items.isEmpty) const Text('Belum ada jadwal.'),
                for (final s in items)
                  // ListTile(
                  //   contentPadding: EdgeInsets.zero,
                  //   leading: const Icon(Icons.class_outlined),
                  //   title: Text(s.course),
                  //   subtitle: Text(
                  //     '${s.start} - ${s.end}'
                  //     '${s.room.isNotEmpty ? " • ${s.room}" : ""}',
                  //   ),
                  //   trailing: Row(
                  //     mainAxisSize: MainAxisSize.min,
                  //     children: [
                  //       IconButton(
                  //         tooltip: 'Edit',
                  //         icon: const Icon(Icons.edit),
                  //         onPressed: () => _showAddEditDialog(existing: s),
                  //       ),
                  //       IconButton(
                  //         tooltip: 'Hapus',
                  //         icon: const Icon(Icons.delete),
                  //         onPressed: () => _confirmDelete(s),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  ScheduleTile(
                    item: s,
                    onEdit: () => _showAddEditDialog(existing: s),
                    onDelete: () => _confirmDelete(s),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Kuliah'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadFromApi,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadFromApi(showLoading: false),
        child: _buildContent(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
