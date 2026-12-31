import 'package:school_holandes/features/parent/data/models/student_model.dart';
import 'package:school_holandes/features/parent/domain/entities/parent_overview.dart';
import 'package:school_holandes/features/parent/domain/entities/unread_counts.dart';

class ParentOverviewModel extends ParentOverview {
  const ParentOverviewModel({
    required super.guardianFullName,
    required super.students,
    required super.unread,
    super.guardianEmail,
    super.guardianPhone,
  });

  factory ParentOverviewModel.fromJson({
    required Map<String, dynamic> profile,
    required List<dynamic> children,
    int unreadCommunications = 0,
  }) {
    final students = children
        .cast<Map<String, dynamic>>()
        .map(StudentModel.fromJson)
        .toList();
    final unreadNotices = students.fold<int>(
      0,
      (total, student) => total + student.unreadNotices,
    );

    return ParentOverviewModel(
      guardianFullName: profile[_fullNameKey] as String,
      guardianEmail: profile[_emailKey] as String?,
      guardianPhone: profile[_phoneKey] as String?,
      students: students,
      unread: UnreadCounts(
        notices: unreadNotices,
        communications: unreadCommunications,
      ),
    );
  }

  static const _fullNameKey = 'nombreCompleto';
  static const _emailKey = 'correo';
  static const _phoneKey = 'celular';
}
