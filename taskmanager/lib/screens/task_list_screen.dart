import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  // ─── Sample seed data ───────────────────────────────────────────────────────
  final List<Task> _tasks = [
    Task(
      title: 'Submit Assignment',
      description: 'Complete and submit the Mobile App Development assignment.',
      category: 'School',
      priority: 'High',
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
    Task(
      title: 'Morning Run',
      description: 'Go for a 5km run around the campus.',
      category: 'Health',
      priority: 'Medium',
      dueDate: DateTime.now().add(const Duration(days: 1)),
    ),
    Task(
      title: 'Read Flutter Docs',
      description: 'Study Navigator, State Management and Layout widgets.',
      category: 'Personal',
      priority: 'Low',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      isCompleted: true,
    ),
  ];

  // ─── State ───────────────────────────────────────────────────────────────────
  String _filter = 'All'; // All | Pending | Completed
  String _sortBy = 'None'; // None | Date | Priority
  String _searchQuery = '';
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  // ─── Form controllers ────────────────────────────────────────────────────────
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _newCategory = 'School';
  String _newPriority = 'Medium';
  DateTime _newDueDate = DateTime.now().add(const Duration(days: 1));

  final List<String> _categories = [
    'School',
    'Personal',
    'Health',
    'Work',
    'Finance',
  ];
  final List<String> _priorities = ['Low', 'Medium', 'High'];

  // ─── Filtered + sorted list ──────────────────────────────────────────────────
  List<Task> get _visibleTasks {
    List<Task> list = _tasks.where((t) {
      if (_filter == 'Pending') return !t.isCompleted;
      if (_filter == 'Completed') return t.isCompleted;
      return true;
    }).toList();

    if (_searchQuery.isNotEmpty) {
      list = list
          .where(
            (t) => t.title.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    if (_sortBy == 'Date') {
      list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    } else if (_sortBy == 'Priority') {
      const order = {'High': 0, 'Medium': 1, 'Low': 2};
      list.sort(
        (a, b) => (order[a.priority] ?? 2).compareTo(order[b.priority] ?? 2),
      );
    }

    return list;
  }

  // ─── Statistics ──────────────────────────────────────────────────────────────
  int get _totalTasks => _tasks.length;
  int get _completedTasks => _tasks.where((t) => t.isCompleted).length;
  int get _pendingTasks => _tasks.where((t) => !t.isCompleted).length;
  double get _completionRate =>
      _totalTasks == 0 ? 0 : _completedTasks / _totalTasks;

  // ─── Add / Edit task bottom sheet ────────────────────────────────────────────
  void _openAddTaskSheet() {
    _titleController.clear();
    _descController.clear();
    _newCategory = 'School';
    _newPriority = 'Medium';
    _newDueDate = DateTime.now().add(const Duration(days: 1));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _buildTaskForm(ctx, isEdit: false),
    );
  }

  Widget _buildTaskForm(BuildContext ctx, {required bool isEdit}) {
    return StatefulBuilder(
      builder: (ctx, setModalState) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? 'Edit Task' : 'Add New Task',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 12),

                // Description
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),

                // Category dropdown
                DropdownButtonFormField<String>(
                  initialValue: _newCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) => setModalState(() => _newCategory = val!),
                ),
                const SizedBox(height: 12),

                // Priority dropdown
                DropdownButtonFormField<String>(
                  initialValue: _newPriority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.flag),
                  ),
                  items: _priorities
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (val) => setModalState(() => _newPriority = val!),
                ),
                const SizedBox(height: 12),

                // Date picker
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: _newDueDate,
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setModalState(() => _newDueDate = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    'Due Date: ${_newDueDate.day}/${_newDueDate.month}/${_newDueDate.year}',
                  ),
                ),
                const SizedBox(height: 20),

                // Submit
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final title = _titleController.text.trim();
                      final desc = _descController.text.trim();
                      if (title.isEmpty || desc.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please fill all fields'),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        _tasks.add(
                          Task(
                            title: title,
                            description: desc,
                            category: _newCategory,
                            priority: _newPriority,
                            dueDate: _newDueDate,
                          ),
                        );
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Add Task',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Sort dialog ─────────────────────────────────────────────────────────────
  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Sort By',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Due Date (Earliest First)'),
              trailing: _sortBy == 'Date' ? const Icon(Icons.check) : null,
              onTap: () {
                setState(() => _sortBy = 'Date');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.flag),
              title: const Text('Priority (High → Low)'),
              trailing: _sortBy == 'Priority' ? const Icon(Icons.check) : null,
              onTap: () {
                setState(() => _sortBy = 'Priority');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.clear),
              title: const Text('Clear Sort'),
              onTap: () {
                setState(() => _sortBy = 'None');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── Clear all dialog ────────────────────────────────────────────────────────
  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Tasks'),
        content: const Text(
          'This will permanently delete all tasks. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() => _tasks.clear());
              Navigator.pop(ctx);
            },
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleTasks;

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  hintText: 'Search tasks...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : const Text('My Tasks'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _showSortOptions,
            tooltip: 'Sort',
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _confirmClearAll,
            tooltip: 'Clear All',
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF1F8E9),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddTaskSheet,
        tooltip: 'Add Task',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // ── Statistics bar ────────────────────────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statItem('Total', _totalTasks, Colors.blueGrey),
                    _statItem('Done', _completedTasks, Colors.green),
                    _statItem('Pending', _pendingTasks, Colors.orange),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: _completionRate,
                  backgroundColor: Colors.grey[200],
                  color: const Color(0xFF2E7D32),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${(_completionRate * 100).toStringAsFixed(0)}% complete',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),

          // ── Filter buttons ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Row(
              children: ['All', 'Pending', 'Completed'].map((f) {
                final selected = _filter == f;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ElevatedButton(
                      onPressed: () => setState(() => _filter = f),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selected
                            ? const Color.fromARGB(255, 241, 5, 5) 245, 5, 5)
                            : Colors.white,
                        foregroundColor: selected
                            ? Colors.white
                            : Colors.grey[700],
                        elevation: selected ? 2 : 0,
                        side: BorderSide(
                          color: selected
                              ? const Color(0xFF2E7D32)
                              : Colors.grey.shade300,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(f, style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // ── Task list ─────────────────────────────────────────────────────
          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _filter == 'All'
                              ? 'No tasks yet.\nTap + to add one!'
                              : 'No $_filter tasks.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80, top: 4),
                    itemCount: visible.length,
                    itemBuilder: (ctx, i) {
                      final task = visible[i];
                      return TaskCard(
                        task: task,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TaskDetailScreen(
                                task: task,
                                onDelete: () {
                                  setState(() => _tasks.remove(task));
                                },
                                onToggleComplete: () {
                                  setState(
                                    () => task.isCompleted = !task.isCompleted,
                                  );
                                },
                                onEdit: (updatedTask) {
                                  setState(() {
                                    final index = _tasks.indexOf(task);
                                    if (index != -1) {
                                      _tasks[index] = updatedTask;
                                    }
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        onDelete: () {
                          setState(() => _tasks.remove(task));
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}
