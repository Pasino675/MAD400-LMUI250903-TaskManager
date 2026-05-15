import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task;
  final VoidCallback onDelete;
  final VoidCallback onToggleComplete;
  final Function(Task) onEdit;

  const TaskDetailScreen({
    super.key,
    required this.task,
    required this.onDelete,
    required this.onToggleComplete,
    required this.onEdit,
  });

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task _task;

  // Controllers for editing
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _editCategory = 'School';
  String _editPriority = 'Medium';
  DateTime _editDueDate = DateTime.now();

  final List<String> _categories = [
    'School',
    'Personal',
    'Health',
    'Work',
    'Finance',
  ];
  final List<String> _priorities = ['Low', 'Medium', 'High'];

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      case 'Low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'School':
        return Icons.school;
      case 'Personal':
        return Icons.person;
      case 'Health':
        return Icons.favorite;
      case 'Work':
        return Icons.work;
      case 'Finance':
        return Icons.attach_money;
      default:
        return Icons.label;
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDelete();
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openEditSheet() {
    _titleController.text = _task.title;
    _descController.text = _task.description;
    _editCategory = _task.category;
    _editPriority = _task.priority;
    _editDueDate = _task.dueDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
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
                    const Text(
                      'Edit Task',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _editCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setModalState(() => _editCategory = val!),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _editPriority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                      items: _priorities
                          .map(
                            (p) => DropdownMenuItem(value: p, child: Text(p)),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setModalState(() => _editPriority = val!),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: _editDueDate,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setModalState(() => _editDueDate = picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        'Due: ${_editDueDate.day}/${_editDueDate.month}/${_editDueDate.year}',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_titleController.text.trim().isEmpty ||
                              _descController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fill all fields'),
                              ),
                            );
                            return;
                          }
                          setState(() {
                            _task.title = _titleController.text.trim();
                            _task.description = _descController.text.trim();
                            _task.category = _editCategory;
                            _task.priority = _editPriority;
                            _task.dueDate = _editDueDate;
                          });
                          widget.onEdit(_task);
                          Navigator.pop(ctx);
                        },
                        child: const Text('Save Changes'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isOverdue =
        !_task.isCompleted && _task.dueDate.isBefore(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _openEditSheet,
            tooltip: 'Edit',
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF1F8E9),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Row(
              children: [
                Icon(
                  _categoryIcon(_task.category),
                  color: const Color(0xFF2E7D32),
                  size: 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _task.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      decoration: _task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      color: _task.isCompleted ? Colors.grey : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Info chips row
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text(_task.priority),
                  backgroundColor: _priorityColor(
                    _task.priority,
                  ).withValues(alpha: 0.15),
                  labelStyle: TextStyle(
                    color: _priorityColor(_task.priority),
                    fontWeight: FontWeight.bold,
                  ),
                  avatar: Icon(
                    Icons.flag,
                    color: _priorityColor(_task.priority),
                    size: 16,
                  ),
                ),
                Chip(
                  label: Text(_task.category),
                  backgroundColor: const Color(0xFFE8F5E9),
                  avatar: Icon(
                    _categoryIcon(_task.category),
                    color: const Color(0xFF2E7D32),
                    size: 16,
                  ),
                ),
                Chip(
                  label: Text(
                    '${_task.dueDate.day}/${_task.dueDate.month}/${_task.dueDate.year}',
                  ),
                  backgroundColor: isOverdue
                      ? Colors.red[50]
                      : const Color(0xFFE8F5E9),
                  labelStyle: TextStyle(
                    color: isOverdue ? Colors.red : Colors.black87,
                    fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                  ),
                  avatar: Icon(
                    Icons.calendar_today,
                    color: isOverdue ? Colors.red : const Color(0xFF2E7D32),
                    size: 16,
                  ),
                ),
                Chip(
                  label: Text(_task.isCompleted ? 'Completed' : 'Pending'),
                  backgroundColor: _task.isCompleted
                      ? Colors.green[50]
                      : Colors.orange[50],
                  labelStyle: TextStyle(
                    color: _task.isCompleted ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Description
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCCE5CC)),
              ),
              child: Text(
                _task.description,
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
            ),

            const Spacer(),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _task.isCompleted = !_task.isCompleted;
                      });
                      widget.onToggleComplete();
                    },
                    icon: Icon(
                      _task.isCompleted
                          ? Icons.undo
                          : Icons.check_circle_outline,
                    ),
                    label: Text(
                      _task.isCompleted ? 'Mark Pending' : 'Mark Done',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _task.isCompleted
                          ? Colors.orange
                          : const Color(0xFF2E7D32),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _confirmDelete,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
