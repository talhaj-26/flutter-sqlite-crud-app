import 'package:crud_application/models/students.dart';
import 'package:crud_application/screens/search_screen.dart';
import 'package:crud_application/screens/student_details_screen.dart';
import 'package:crud_application/screens/student_form_screen.dart';
import 'package:crud_application/util/app_colors.dart';
import 'package:crud_application/util/database_helper.dart';
import 'package:crud_application/widgets/students_card.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ==============================
  // VARIABLES
  // ==============================

  late Future<List<Students>> studentsFuture;

  late Future<int> countFuture;

  // ==============================
  // INITIALIZATION
  // ==============================

  @override
  void initState() {
    super.initState();

    loadStudents();
  }

  // ==============================
  // LOAD STUDENTS
  // ==============================

  void loadStudents() {
    studentsFuture = DatabaseHelper.instance.getAllStudents();

    countFuture = DatabaseHelper.instance.getStudentCount();
  }

  // ==============================
  // REFRESH DATA
  // ==============================

  void refreshStudents() {
    setState(() {
      loadStudents();
    });
  }

  // ==============================
  // ADD STUDENT
  // ==============================

  Future<void> addStudent() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const StudentFormScreen()),
    );

    if (!mounted) return;

    if (result == true) {
      refreshStudents();

      showMessage('Student added successfully!');
    }
  }

  // ==============================
  // EDIT STUDENT
  // ==============================

  Future<void> editStudent(Students student) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => StudentFormScreen(student: student),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      refreshStudents();

      showMessage('Student updated successfully!');
    }
  }

  // ==============================
  // STUDENT DETAILS
  // ==============================

  Future<void> viewStudent(Students student) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => StudentDetailsScreen(student: student),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      refreshStudents();

      showMessage('Student information updated!');
    }
  }

  // ==============================
  // DELETE STUDENT
  // ==============================

  Future<void> deleteStudent(Students student) async {
    final confirm = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Student?'),

          content: Text('Are you sure you want to delete ${student.name}?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(context, true);
              },

              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await DatabaseHelper.instance.deleteStudent(student.id!);

      if (!mounted) return;

      refreshStudents();

      showMessage('Student deleted successfully!');
    } catch (e) {
      if (!mounted) return;

      showMessage('Unable to delete student: $e');
    }
  }

  // ==============================
  // SEARCH SCREEN
  // ==============================

  Future<void> openSearchScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SearchScreen()),
    );

    if (!mounted) return;

    refreshStudents();
  }

  // ==============================
  // SNACKBAR MESSAGE
  // ==============================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // ==============================
  // DISPOSE
  // ==============================

  @override
  void dispose() {
    super.dispose();
  }

  // ==============================
  // BUILD UI
  // ==============================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ==============================
      // APP BAR
      // ==============================
      appBar: AppBar(
        title: const Text(
          'Student Manager',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        backgroundColor: Colors.white,

        foregroundColor: AppColors.textDark,

        elevation: 0,

        actions: [
          // Search Button

          IconButton(
            onPressed: openSearchScreen,

            icon: const Icon(Icons.search),

            tooltip: 'Search Students',
          ),

          // Refresh Button
          IconButton(
            onPressed: refreshStudents,

            icon: const Icon(Icons.refresh),

            tooltip: 'Refresh',
          ),
        ],
      ),

      // ==============================
      // FLOATING ACTION BUTTON
      // ==============================
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addStudent,

        backgroundColor: AppColors.primary,

        foregroundColor: Colors.white,

        icon: const Icon(Icons.add),

        label: const Text('Add Student'),
      ),

      // ==============================
      // BODY
      // ==============================
      body: Column(
        children: [
          // ==============================
          // DASHBOARD HEADER
          // ==============================

          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(20),

            color: Colors.white,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Manage your students easily.',
                  style: TextStyle(color: AppColors.textLight),
                ),

                const SizedBox(height: 20),

                // TOTAL STUDENTS CARD
                FutureBuilder<int>(
                  future: countFuture,

                  builder: (context, snapshot) {
                    final count = snapshot.data ?? 0;

                    return Container(
                      width: double.infinity,

                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        color: AppColors.primary,

                        borderRadius: BorderRadius.circular(16),
                      ),

                      child: Row(
                        children: [
                          const Icon(
                            Icons.groups,
                            color: Colors.white,
                            size: 38,
                          ),

                          const SizedBox(width: 16),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              const Text(
                                'Total Students',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),

                              Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 28,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // ==============================
          // STUDENT LIST HEADER
          // ==============================
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                const Text(
                  'All Students',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),

                TextButton.icon(
                  onPressed: openSearchScreen,

                  icon: const Icon(Icons.search, size: 18),

                  label: const Text('Search'),
                ),
              ],
            ),
          ),

          // ==============================
          // STUDENT LIST
          // ==============================
          Expanded(
            child: FutureBuilder<List<Students>>(
              future: studentsFuture,

              builder: (context, snapshot) {
                // LOADING

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // ERROR

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 55,
                          color: AppColors.danger,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'Error: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 12),

                        ElevatedButton(
                          onPressed: refreshStudents,
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  );
                }

                // GET DATA

                final students = snapshot.data ?? [];

                // EMPTY STATE

                if (students.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        const Icon(
                          Icons.school_outlined,
                          size: 75,
                          color: Colors.grey,
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'No Students Found',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Add your first student to get started.',
                          style: TextStyle(color: AppColors.textLight),
                        ),

                        const SizedBox(height: 20),

                        ElevatedButton.icon(
                          onPressed: addStudent,

                          icon: const Icon(Icons.add),

                          label: const Text('Add Student'),
                        ),
                      ],
                    ),
                  );
                }

                // STUDENT LIST VIEW

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),

                  itemCount: students.length,

                  itemBuilder: (context, index) {
                    final student = students[index];

                    return StudentCard(
                      student: student,

                      // VIEW STUDENT
                      onView: () {
                        viewStudent(student);
                      },

                      // EDIT STUDENT
                      onEdit: () {
                        editStudent(student);
                      },

                      // DELETE STUDENT
                      onDelete: () {
                        deleteStudent(student);
                      },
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
