import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class Task {
  String name;
  bool isCompleted;
  String priority;

  Task({required this.name, this.isCompleted = false, this.priority = 'Low'});

  // Convert Task to JSON
  Map<String, dynamic> toJson() =>
      {'name': name, 'isCompleted': isCompleted, 'priority': priority};

  // Convert JSON to Task
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      name: json['name'],
      isCompleted: json['isCompleted'],
      priority: json['priority'],
    );
  }
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: TaskListScreen(
        toggleTheme: () {
          setState(() {
            isDarkMode = !isDarkMode;
          });
        },
      ),
    );
  }
}

class TaskListScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  TaskListScreen({required this.toggleTheme});

  @override
  _TaskListScreenState createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _controller = TextEditingController();
  String selectedPriority = 'Low';
  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  // Load tasks from SharedPreferences
  Future<void> loadTasks() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? storedTasks = prefs.getStringList('tasks');
    if (storedTasks != null) {
      setState(() {
        tasks = storedTasks
            .map((taskJson) => Task.fromJson(json.decode(taskJson)))
            .toList();
        sortTasks();
      });
    }
  }

  // Save tasks to SharedPreferences
  Future<void> saveTasks() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> taskJsonList =
        tasks.map((task) => json.encode(task.toJson())).toList();
    await prefs.setStringList('tasks', taskJsonList);
  }

  void addTask() {
    String name = _controller.text.trim();
    if (name.isEmpty) return;

    setState(() {
      tasks.add(Task(name: name, priority: selectedPriority));
      _controller.clear();
      selectedPriority = 'Low';
      sortTasks();
    });
    saveTasks();
  }

  void deleteTask(Task task) {
    setState(() {
      tasks.remove(task);
    });
    saveTasks();
  }

  void toggleCompletion(Task task, bool? value) {
    setState(() {
      task.isCompleted = value ?? false;
    });
    saveTasks();
  }

  void changePriority(Task task, String? newPriority) {
    if (newPriority == null) return;
    setState(() {
      task.priority = newPriority;
      sortTasks();
    });
    saveTasks();
  }

  void sortTasks() {
    const priorityOrder = {'High': 0, 'Medium': 1, 'Low': 2};
    tasks.sort((a, b) {
      int cmp = priorityOrder[a.priority]!.compareTo(priorityOrder[b.priority]!);
      if (cmp == 0) return a.name.compareTo(b.name); // sort by name if same priority
      return cmp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Task Manager'),
        actions: [
          IconButton(
            icon: Icon(Icons.brightness_6),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(labelText: 'Enter task'),
                  ),
                ),
                SizedBox(width: 8),
                DropdownButton<String>(
                  value: selectedPriority,
                  items: ['Low', 'Medium', 'High']
                      .map((p) => DropdownMenuItem(
                            child: Text(p),
                            value: p,
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedPriority = value!;
                    });
                  },
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: addTask,
                  child: Text('Add'),
                ),
              ],
            ),
            SizedBox(height: 16),
            Expanded(
              child: tasks.isEmpty
                  ? Center(child: Text('No tasks yet'))
                  : ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        Task task = tasks[index];
                        return Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: task.isCompleted,
                              onChanged: (value) => toggleCompletion(task, value),
                            ),
                            title: Text(task.name),
                            subtitle: Text('Priority: ${task.priority}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                DropdownButton<String>(
                                  value: task.priority,
                                  items: ['Low', 'Medium', 'High']
                                      .map((p) => DropdownMenuItem(
                                            child: Text(p),
                                            value: p,
                                          ))
                                      .toList(),
                                  onChanged: (value) => changePriority(task, value),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete),
                                  onPressed: () => deleteTask(task),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
