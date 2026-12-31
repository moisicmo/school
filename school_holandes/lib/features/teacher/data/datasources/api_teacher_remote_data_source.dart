import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/core/utils/api_date.dart';
import 'package:school_holandes/features/teacher/data/datasources/teacher_remote_data_source.dart';
import 'package:school_holandes/features/teacher/data/models/attendance_submission_model.dart';
import 'package:school_holandes/features/teacher/data/models/class_slot_model.dart';
import 'package:school_holandes/features/teacher/data/models/correction_request_model.dart';
import 'package:school_holandes/features/teacher/data/models/missing_task_request_model.dart';
import 'package:school_holandes/features/teacher/data/models/roster_student_model.dart';
import 'package:school_holandes/features/teacher/data/models/taken_list_model.dart';
import 'package:school_holandes/features/teacher/data/models/teacher_assignment_model.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_roster.dart';
import 'package:school_holandes/features/teacher/domain/entities/attendance_submission.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/entities/correction_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/missing_task_request.dart';
import 'package:school_holandes/features/teacher/domain/entities/taken_list.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_assignment.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_profile.dart';

class ApiTeacherRemoteDataSource implements TeacherRemoteDataSource {
  const ApiTeacherRemoteDataSource(this._client);

  static const _studentsKey = 'alumnos';
  static const _fullNameKey = 'nombreCompleto';
  static const _emailKey = 'correo';

  final ApiClient _client;

  @override
  Future<List<ClassSlot>> getClasses(DateTime date) async {
    final items = await _client.getList(
      ApiConstants.myAttendanceListsEndpoint,
      queryParameters: {ApiConstants.dateParam: ApiDate.format(date)},
    );
    return items
        .cast<Map<String, dynamic>>()
        .map((json) => ClassSlotModel.fromJson(json, date))
        .toList();
  }

  @override
  Future<AttendanceRoster> getRoster(ClassSlot slot) async {
    final json = await _client.get(
      ApiConstants.attendancePreloadEndpoint,
      queryParameters: {
        ApiConstants.typeParam: ApiConstants.subjectAttendanceType,
        ApiConstants.scheduleParam: slot.scheduleId,
        ApiConstants.dateParam: ApiDate.format(slot.date),
      },
    );
    final students = (json[_studentsKey] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(RosterStudentModel.fromJson)
        .toList();
    return AttendanceRoster(students: students);
  }

  @override
  Future<void> submitAttendance(AttendanceSubmission submission) async {
    await _client.post(
      ApiConstants.attendanceListsEndpoint,
      body: AttendanceSubmissionModel.toJson(submission),
    );
  }

  @override
  Future<TakenList> getTakenList(String listId) async {
    final json = await _client.get(ApiConstants.attendanceListEndpoint(listId));
    return TakenListModel.fromJson(json);
  }

  @override
  Future<void> correctRecord(CorrectionRequest request) async {
    final form = FormData.fromMap({
      ApiConstants.correctionDataPart: MultipartFile.fromString(
        jsonEncode(CorrectionRequestModel.toJson(request)),
        contentType: DioMediaType.parse(ApiConstants.jsonContentType),
      ),
    });
    await _client.post(
      ApiConstants.correctionEndpoint(request.recordId),
      body: form,
    );
  }

  @override
  Future<List<TeacherAssignment>> getAssignments() async {
    final items = await _client.getList(ApiConstants.assignmentsEndpoint);
    return items
        .cast<Map<String, dynamic>>()
        .map(TeacherAssignmentModel.fromJson)
        .toList();
  }

  @override
  Future<void> registerMissingTask(MissingTaskRequest request) async {
    await _client.post(
      ApiConstants.missingTasksEndpoint,
      body: MissingTaskRequestModel.toJson(request),
    );
  }

  @override
  Future<TeacherProfile> getProfile() async {
    final json = await _client.get(ApiConstants.profileEndpoint);
    final assignments = await getAssignments();
    return TeacherProfile(
      fullName: json[_fullNameKey] as String,
      email: json[_emailKey] as String?,
      assignments: assignments,
    );
  }
}
