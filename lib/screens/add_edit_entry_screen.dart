// lib/screens/add_edit_entry_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';
import '../theme.dart';

class AddEditEntryScreen extends StatefulWidget {
  final TimeEntry? existingEntry;
  const AddEditEntryScreen({this.existingEntry, Key? key}) : super(key: key);

  @override
  State<AddEditEntryScreen> createState() => _AddEditEntryScreenState();
}

class _AddEditEntryScreenState extends State<AddEditEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  String _projectId = '';
  String _taskId = '';
  double _totalTime = 0.0;
  DateTime _date = DateTime.now();
  String _notes = '';

  final List<String> sampleProjects = ['Project 1', 'Project 2', 'Project 3'];
  final List<String> sampleTasks = ['Task 1', 'Task 2', 'Task 3'];

  @override
  void initState() {
    super.initState();
    if (widget.existingEntry != null) {
      final e = widget.existingEntry!;
      _projectId = e.projectId;
      _taskId = e.taskId;
      _totalTime = e.totalTime;
      _date = e.date;
      _notes = e.notes;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TimeEntryProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingEntry == null ? 'Add Time Entry' : 'Edit Time Entry',
        ),
        backgroundColor: kPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _projectId.isEmpty ? null : _projectId,
                items: sampleProjects
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) => setState(() => _projectId = v ?? ''),
                decoration: const InputDecoration(labelText: 'Project'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Select a project' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _taskId.isEmpty ? null : _taskId,
                items: sampleTasks
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _taskId = v ?? ''),
                decoration: const InputDecoration(labelText: 'Task'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Select a task' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _totalTime == 0 ? '' : _totalTime.toString(),
                decoration: const InputDecoration(
                  labelText: 'Total time (hours)',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter time';
                  final parsed = double.tryParse(v.trim());
                  if (parsed == null || parsed <= 0)
                    return 'Enter a valid number';
                  return null;
                },
                onSaved: (v) => _totalTime = double.parse(v!.trim()),
              ),
              const SizedBox(height: 12),
              ListTile(
                tileColor: Theme.of(
                  context,
                ).colorScheme.secondary.withOpacity(0.08),
                title: Text(
                  'Date: ${_date.toLocal().toIso8601String().split('T')[0]}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _notes,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
                onSaved: (v) => _notes = v?.trim() ?? '',
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    final id = widget.existingEntry?.id ?? const Uuid().v4();
                    final newEntry = TimeEntry(
                      id: id,
                      projectId: _projectId,
                      taskId: _taskId,
                      totalTime: _totalTime,
                      date: _date,
                      notes: _notes,
                    );
                    if (widget.existingEntry == null) {
                      provider.addEntry(newEntry);
                    } else {
                      provider.updateEntry(widget.existingEntry!, newEntry);
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text(
                  widget.existingEntry == null ? 'Add Entry' : 'Save Changes',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
