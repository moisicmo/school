import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/features/notices/data/datasources/notice_detail_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/models/notice_detail_model.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';

class ApiNoticeDetailRemoteDataSource implements NoticeDetailRemoteDataSource {
  const ApiNoticeDetailRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<NoticeDetail> getNoticeDetail(String noticeId) async {
    final json = await _client.get(ApiConstants.noticeEndpoint(noticeId));
    return NoticeDetailModel.fromJson(json);
  }
}
