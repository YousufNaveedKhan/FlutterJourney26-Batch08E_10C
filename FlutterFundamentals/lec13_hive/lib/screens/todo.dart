import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class TodoAppSCR extends StatefulWidget {
  const TodoAppSCR({super.key});

  @override
  State<TodoAppSCR> createState() => _TodoAppSCRState();
}

class _TodoAppSCRState extends State<TodoAppSCR> {
  final TextEditingController todoCtrl = TextEditingController();
  Box? todoBox;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    todoBox = Hive.box("todoBox");
  }

  void addTodo() {
    if (todoCtrl.text.isNotEmpty) {
      todoBox?.add(todoCtrl.text);
      todoCtrl.clear();
    }
  }

  void deleteTodo(int index) {
    todoBox?.deleteAt(index);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Task deleted successfully!"),
        backgroundColor: Colors.red,
      ),
    );
  }

  void editTodo(int index) {
    todoCtrl.text = todoBox?.getAt(index);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Todo"),
          content: TextField(
            controller: todoCtrl,
            decoration: InputDecoration(hintText: "Edit Todo"),
          ),

          actions: [
            TextButton(
              onPressed: () {
                todoCtrl.clear();
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (todoCtrl.text.isNotEmpty) {
                  todoBox?.putAt(index, todoCtrl.text);
                }
                todoCtrl.clear();
                Navigator.pop(context);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextField(
            controller: todoCtrl,
            decoration: InputDecoration(
              hintText: "Enter task",
              prefixIcon: Icon(Icons.note_alt_sharp),
            ),
          ),
          SizedBox(height: 10),
          ElevatedButton(onPressed: addTodo, child: Text("Add Task")),
          SizedBox(height: 20),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: todoBox!.listenable(),
              builder: (context, Box box, _) {
                if (box.isEmpty) {
                  return Center(child: Text("No task found!"));
                }
                return ListView.builder(
                  itemCount: box.length,
                  itemBuilder: (context, index) {
                    return Card(
                      child: ListTile(
                        title: Text(box.getAt(index)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => editTodo(index),
                              icon: Icon(Icons.edit),
                            ),
                            SizedBox(width: 5),
                            IconButton(
                              onPressed: () => deleteTodo(index),
                              icon: Icon(Icons.delete),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
