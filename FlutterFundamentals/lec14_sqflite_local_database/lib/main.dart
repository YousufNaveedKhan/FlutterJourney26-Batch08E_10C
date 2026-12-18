import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

late Database db;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  db = await openDatabase(
    join(await getDatabasesPath(), 'students.db'),
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE students(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          age INTEGER
        )
      ''');
    },
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(debugShowCheckedModeBanner: false, home: Home());
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Map<String, dynamic>> students = [];

  @override
  void initState() {
    super.initState();
    readStudents();
  }

  // READ
  Future<void> readStudents() async {
    final data = await db.query('students'); // SELECT * FROM students;

    setState(() {
      students = data;
    });
  }

  // CREATE
  Future<void> addStudent(String name, int age) async {
    await db.insert('students', {
      'name': name,
      'age': age,
    }); // INSERT INTO students

    readStudents();
  }

  // DELETE
  Future<void> deleteStudent(int id) async {
    await db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    ); // DELETE FROM students

    readStudents();
  }

  // ADD STUDENT FORM
  void showForm(BuildContext context) {
    final nameController = TextEditingController();
    final ageController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text("Add Student"),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Age"),
            ),
          ],
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final age = int.tryParse(ageController.text.trim());

              if (name.isEmpty || age == null) return;

              await addStudent(name, age);

              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SQLite Students"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      body: students.isEmpty
          ? Center(child: Text("No Students Found!"))
          : ListView.builder(
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];

                return Card(
                  margin: const EdgeInsets.all(10),

                  child: ListTile(
                    leading: CircleAvatar(child: Text("${student['id']}"),),
                    title: Text(student['name']),
                    subtitle: Text("${student['age']}"), 
                    trailing: IconButton(onPressed: () => deleteStudent(student['id']), icon: Icon(Icons.delete)),
                  ),
                );
              },
            ),

            floatingActionButton: FloatingActionButton(onPressed: () => showForm(context), child: Icon(Icons.add),),
    );
  }
}
