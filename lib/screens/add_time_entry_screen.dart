import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/time_entry_provider.dart';
import '../models/time_entry.dart';

class AddTimeEntryScreen extends StatefulWidget {
  const AddTimeEntryScreen({super.key});

  @override
  State<AddTimeEntryScreen> createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  String? projectId;
  String? taskId;
  double? totalTime;
  DateTime date = DateTime.now();
  String notes = '';

  final List<String> projects = ['Project 1', 'Project 2', 'Project 3'];
  final List<String> tasks = ['Task 1', 'Task 2', 'Task 3'];

  // Timer state
  bool isTimerRunning = false;
  DateTime? startTime;
  Duration elapsed = Duration.zero;
  Timer? timer;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => date = picked);
    }
  }

  void _startTimer() {
    setState(() {
      isTimerRunning = true;
      startTime = DateTime.now();
      elapsed = Duration.zero;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        elapsed = DateTime.now().difference(startTime!);
      });
    });
  }

  void _stopTimer() {
    timer?.cancel();
    setState(() {
      isTimerRunning = false;
      totalTime = elapsed.inSeconds / 3600; // convert to hours
    });
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inHours)}:"
        "${twoDigits(d.inMinutes.remainder(60))}:"
        "${twoDigits(d.inSeconds.remainder(60))}";
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Add Time Entry')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Timer section
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        _formatDuration(elapsed),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        icon: Icon(
                          isTimerRunning ? Icons.stop : Icons.play_arrow,
                        ),
                        label: Text(
                          isTimerRunning ? 'Stop Timer' : 'Start Timer',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isTimerRunning
                              ? Colors.red
                              : Colors.green,
                        ),
                        onPressed: isTimerRunning ? _stopTimer : _startTimer,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Project
              DropdownButtonFormField<String>(
                value: projectId,
                decoration: InputDecoration(
                  labelText: 'Project',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: projects
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) => setState(() => projectId = v),
                validator: (v) => v == null ? 'Please select a project' : null,
              ),
              const SizedBox(height: 14),

              // Task
              DropdownButtonFormField<String>(
                value: taskId,
                decoration: InputDecoration(
                  labelText: 'Task',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: tasks
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => taskId = v),
                validator: (v) => v == null ? 'Please select a task' : null,
              ),
              const SizedBox(height: 14),

              // Manual Time Entry (disabled if timer running)
              TextFormField(
                enabled: !isTimerRunning,
                decoration: InputDecoration(
                  labelText: 'Total Time (hours)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (val) {
                  if (totalTime == null && (val == null || val.isEmpty)) {
                    return 'Please enter total time';
                  }
                  if (val != null &&
                      val.isNotEmpty &&
                      double.tryParse(val) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
                onSaved: (val) {
                  if (!isTimerRunning && val != null && val.isNotEmpty) {
                    totalTime = double.parse(val);
                  }
                },
              ),
              const SizedBox(height: 14),

              // Date
              ListTile(
                tileColor: theme.colorScheme.secondary.withOpacity(0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: Text(
                  'Date: ${date.toLocal().toIso8601String().substring(0, 10)}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(context),
              ),
              const SizedBox(height: 14),

              // Notes
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                maxLines: 3,
                onSaved: (v) => notes = v ?? '',
              ),

              const SizedBox(height: 18),

              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save Entry'),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    final newEntry = TimeEntry(
                      id: DateTime.now().toString(),
                      projectId: projectId!,
                      taskId: taskId!,
                      totalTime: totalTime ?? 0,
                      date: date,
                      notes: notes,
                    );
                    Provider.of<TimeEntryProvider>(
                      context,
                      listen: false,
                    ).addEntry(newEntry);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Entry saved')),
                    );
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
