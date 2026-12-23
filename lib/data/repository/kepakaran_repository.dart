import 'package:dio/dio.dart';
import 'package:eder_app/data/api_endpoints.dart';
import 'package:eder_app/models/kepakaran/kepakaran_response_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class KepakaranRepository {
  final Dio _dio;

  KepakaranRepository({Dio? dio}) : _dio = dio ?? Dio();

  String get _baseUrl => dotenv.get('BASE_URL');

  Future<KepakaranResponseModel> getList({
    int page = 1,
    int perPage = 9,
  }) async {
    final response = await _dio.get(
      '$_baseUrl${ApiEndpoints.kepakaran}',
      queryParameters: {'page': page, 'per_page': perPage},
    );

    if (response.statusCode != 200 || response.data is! Map) {
      throw Exception('Data kepakaran tidak dapat dimuat.');
    }

    return KepakaranResponseModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
