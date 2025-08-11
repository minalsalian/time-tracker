// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import '../providers/time_entry_provider.dart';
import '../theme.dart';
import 'add_edit_entry_screen.dart';
import '../models/time_entry.dart';

const Map<String, IconData> projectIcons = {
  'Project 1': Icons.work_outline,
  'Project 2': Icons.code,
  'Project 3': Icons.design_services,
};

const Map<String, Color> projectColors = {
  'Project 1': Colors.blue,
  'Project 2': Colors.green,
  'Project 3': Colors.orange,
};

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Route _buildRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 360),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();
    final entries = provider.entries;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimary,
        title: SizedBox(
          height: 42,
          child: TextField(
            onChanged: provider.updateSearch,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              hintText: 'Search by project, task, notes...',
              hintStyle: TextStyle(color: Colors.white70),
              border: InputBorder.none,
            ),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, color: Colors.white),
            onSelected: provider.sortEntries,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'newest', child: Text('Newest First')),
              PopupMenuItem(value: 'oldest', child: Text('Oldest First')),
              PopupMenuItem(value: 'time', child: Text('Most Time Spent')),
            ],
          ),
        ],
      ),
      body: entries.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 220,
                    child: Lottie.network(
                      'https://assets6.lottiefiles.com/packages/lf20_jtbfg2nb.json',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No time entries yet.\nTap + to add your first entry',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 12, bottom: 18),
              itemCount: entries.length,
              itemBuilder: (context, i) {
                final TimeEntry e = entries[i];
                final projectName = e.projectId;
                final projectIcon = projectIcons[projectName] ?? Icons.folder;
                final projectColor =
                    projectColors[projectName] ?? Colors.blueGrey;

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: projectColor.withOpacity(0.14),
                      child: Icon(projectIcon, color: projectColor),
                    ),
                    title: Text(projectName),
                    subtitle: Text(
                      '${e.taskId} • ${e.totalTime.toStringAsFixed(2)} h\n${e.date.toLocal().toIso8601String().split('T')[0]}',
                      style: const TextStyle(height: 1.25),
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.blueAccent,
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              _buildRoute(AddEditEntryScreen(existingEntry: e)),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete entry?'),
                                content: const Text(
                                  'This action is permanent.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      provider.deleteEntry(e);
                                      Navigator.pop(ctx);
                                    },
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.of(context).push(_buildRoute(const AddEditEntryScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
