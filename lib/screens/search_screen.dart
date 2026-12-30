import 'package:crud_application/models/students.dart';
import 'package:crud_application/screens/student_details_screen.dart';
import 'package:crud_application/screens/student_form_screen.dart';
import 'package:crud_application/util/app_colors.dart';
import 'package:crud_application/util/database_helper.dart';
import 'package:crud_application/widgets/students_card.dart';
import 'package:material_ui/material_ui.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();

  List<Students> students = [];

  bool isLoading = false;

  String selectedCourse = 'All';

  final List<String> courses = [
    'All',
    'Flutter',
    'Java',
    'Spring Boot',
    'Angular',
  ];

  @override
  void initState() {
    super.initState();
    searchStudents();
  }

  // Search students and apply course filter
  Future<void> searchStudents() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final keyword = searchController.text.trim();

      List<Students> result;

      if (keyword.isEmpty) {
        result = await DatabaseHelper.instance.getAllStudents();
      } else {
        result = await DatabaseHelper.instance.searchStudents(keyword);
      }

      // Apply course filter
      if (selectedCourse != 'All') {
        result = result.where((student) {
          return student.course.toLowerCase() == selectedCourse.toLowerCase();
        }).toList();
      }

      if (!mounted) return;

      setState(() {
        students = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Search failed: $e')));
    }
  }

  // Clear search and filters
  void clearSearch() {
    searchController.clear();

    setState(() {
      selectedCourse = 'All';
    });

    searchStudents();
  }

  // Open student details
  Future<void> viewStudent(Students student) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => StudentDetailsScreen(student: student),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      searchStudents();
    }
  }

  // Edit student
  Future<void> editStudent(Students student) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => StudentFormScreen(student: student),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      searchStudents();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student updated successfully')),
      );
    }
  }

  // Delete student
  Future<void> deleteStudent(Students student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Student'),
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

      searchStudents();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student deleted successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Search Students',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        actions: [
          IconButton(
            onPressed: clearSearch,
            icon: const Icon(Icons.refresh),
            tooltip: 'Clear filters',
          ),
        ],
      ),

      body: Column(
        children: [
          // Search box
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                searchStudents();
              },
              decoration: InputDecoration(
                hintText: 'Name, email, phone or course',
                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                suffixIcon: IconButton(
                  onPressed: () {
                    searchController.clear();
                    searchStudents();
                  },
                  icon: const Icon(Icons.clear),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Course filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter by Course',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: courses.map((course) {
                      final isSelected = selectedCourse == course;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(course),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textDark,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              selectedCourse = course;
                            });

                            searchStudents();
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // Search result header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Search Results',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                Text(
                  '${students.length} Students',
                  style: const TextStyle(color: AppColors.textLight),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Student list
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : students.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 65, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                          'No students found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Try another search keyword.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 5,
                    ),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];

                      return StudentCard(
                        student: student,
                        onView: () {
                          viewStudent(student);
                        },
                        onEdit: () {
                          editStudent(student);
                        },
                        onDelete: () {
                          deleteStudent(student);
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
