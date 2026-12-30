class Students {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String course;

  Students({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.course,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'course': course,
    };
  }

  factory Students.formMap(Map<String, dynamic> map) {
    return Students(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      course: map['course'] as String,
    );
  }
}
