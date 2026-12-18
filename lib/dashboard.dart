import 'package:flutter/material.dart';

// รูปแบบข้อมูลรายการงาน
class TaskItem {
  String title;
  bool isCompleted;

  TaskItem({
    required this.title,
    this.isCompleted = false,
  });
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {

  final Color purple = const Color(0xFF635BDB);

  // รายการงานทั้งหมด
  List<TaskItem> tasks = [];

  // เพิ่มรายการงาน
  Future<void> addTask() async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add New Task'),

          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter your task...',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) {
              Navigator.pop(
                dialogContext,
                controller.text.trim(),
              );
            },
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result != null && result.isNotEmpty) {
      setState(() {
        tasks.add(TaskItem(title: result));
      });
    }
  }

  // เปลี่ยนสถานะงาน
  void toggleTask(int index) {
    setState(() {
      tasks[index].isCompleted =
          !tasks[index].isCompleted;
    });
  }

  // ลบรายการ
  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
  }

  // ออกจากระบบ
  void logout() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {

    int totalTasks = tasks.length;

    int completedTasks =
        tasks.where((task) => task.isCompleted).length;

    int pendingTasks = totalTasks - completedTasks;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: const Text(
          'Smart To-do List',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        backgroundColor: purple,
        foregroundColor: Colors.white,

        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),

      body: Column(
        children: [

          // ส่วนสรุปผล
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: purple,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  'My Dashboard',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [

                    summaryCard(
                      'Total Tasks',
                      totalTasks.toString(),
                      Icons.list_alt,
                    ),

                    const SizedBox(width: 10),

                    summaryCard(
                      'Completed',
                      completedTasks.toString(),
                      Icons.check_circle_outline,
                    ),

                    const SizedBox(width: 10),

                    summaryCard(
                      'Pending',
                      pendingTasks.toString(),
                      Icons.pending_actions,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // หัวข้อรายการงาน
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  'My Tasks',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                ElevatedButton.icon(
                  onPressed: addTask,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Task'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // แสดงรายการงาน
          Expanded(
            child: tasks.isEmpty

                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        Icon(
                          Icons.note_alt_outlined,
                          size: 75,
                          color: Colors.grey.shade400,
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'No tasks yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),

                        const Text(
                          'Press Add Task to create one',
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )

                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                    ),

                    itemCount: tasks.length,

                    itemBuilder: (context, index) {

                      final task = tasks[index];

                      return Card(
                        margin: const EdgeInsets.only(
                          bottom: 12,
                        ),

                        elevation: 2,

                        child: ListTile(

                          leading: Checkbox(
                            value: task.isCompleted,
                            activeColor: purple,
                            onChanged: (_) {
                              toggleTask(index);
                            },
                          ),

                          title: Text(
                            task.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: task.isCompleted
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),

                          subtitle: Text(
                            task.isCompleted
                                ? 'Completed'
                                : 'Pending',
                          ),

                          trailing: IconButton(
                            onPressed: () {
                              deleteTask(index);
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // กล่องสรุปผล
  Widget summaryCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 15,
          horizontal: 5,
        ),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          children: [

            Icon(
              icon,
              color: purple,
              size: 25,
            ),

            const SizedBox(height: 8),

            Text(
              value,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: purple,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}