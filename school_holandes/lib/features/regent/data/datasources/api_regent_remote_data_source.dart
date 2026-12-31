import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/core/network/paged_json.dart';
import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/core/utils/api_date.dart';
import 'package:school_holandes/features/regent/data/datasources/regent_remote_data_source.dart';
import 'package:school_holandes/features/regent/data/models/control_parallel_model.dart';
import 'package:school_holandes/features/regent/data/models/license_draft_model.dart';
import 'package:school_holandes/features/regent/data/models/license_model.dart';
import 'package:school_holandes/features/regent/data/models/license_result_model.dart';
import 'package:school_holandes/features/regent/data/models/student_option_model.dart';
import 'package:school_holandes/features/regent/domain/entities/control_parallel.dart';
import 'package:school_holandes/features/regent/domain/entities/license.dart';
import 'package:school_holandes/features/regent/domain/entities/license_draft.dart';
import 'package:school_holandes/features/regent/domain/entities/license_result.dart';
import 'package:school_holandes/features/regent/domain/entities/student_option.dart';

class ApiRegentRemoteDataSource implements RegentRemoteDataSource {
  const ApiRegentRemoteDataSource(this._client);

  static const _parallelsKey = 'paralelos';
  static const _recordIdsKey = 'registroIds';

  final ApiClient _client;

  @override
  Future<List<ControlParallel>> getControlBoard(DateTime date) async {
    final json = await _client.get(
      ApiConstants.controlEndpoint,
      queryParameters: {ApiConstants.dateParam: ApiDate.format(date)},
    );
    return (json[_parallelsKey] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(ControlParallelModel.fromJson)
        .toList();
  }

  @override
  Future<PagedResult<License>> getActiveLicenses(
    DateTime date, {
    required int page,
  }) async {
    final json = await _client.get(
      ApiConstants.licensesEndpoint,
      queryParameters: {
        ApiConstants.dateParam: ApiDate.format(date),
        ...PagedJson.query(page),
      },
    );
    return PagedJson.parse<License>(json, LicenseModel.fromJson);
  }

  @override
  Future<List<StudentOption>> searchStudents(String query) async {
    final page = await _client.get(
      ApiConstants.studentsEndpoint,
      queryParameters: {
        ApiConstants.searchParam: query,
        ApiConstants.pageParam: ApiConstants.firstPage,
        ApiConstants.pageSizeParam: ApiConstants.defaultPageSize,
      },
    );
    return (page[ApiConstants.pageContentKey] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(StudentOptionModel.fromJson)
        .toList();
  }

  @override
  Future<LicenseResult> registerLicense(LicenseDraft draft) async {
    final form = FormData.fromMap({
      ApiConstants.licenseDataPart: MultipartFile.fromString(
        jsonEncode(LicenseDraftModel.toJson(draft)),
        contentType: DioMediaType.parse(ApiConstants.jsonContentType),
      ),
    });
    final json = await _client.post(
      ApiConstants.licensesEndpoint,
      body: form,
    );
    return LicenseResultModel.fromJson(json);
  }

  @override
  Future<void> convertAbsences({
    required String licenseId,
    required List<String> recordIds,
  }) async {
    await _client.post(
      ApiConstants.convertAbsencesEndpoint(licenseId),
      body: {_recordIdsKey: recordIds},
    );
  }
}
