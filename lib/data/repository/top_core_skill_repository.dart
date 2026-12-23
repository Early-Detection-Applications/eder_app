import 'package:dio/dio.dart';
import 'package:eder_app/data/api_endpoints.dart';
import 'package:eder_app/models/top_core_skill/top_core_skill_response_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TopCoreSkillRepository {
  final Dio _dio;

  TopCoreSkillRepository({Dio? dio}) : _dio = dio ?? Dio();

  Future<TopCoreSkillResponseModel> getList() async {
    final response = await _dio.get(
      '${dotenv.get('BASE_URL')}${ApiEndpoints.topCoreSkills}',
    );

    if (response.statusCode != 200 || response.data is! Map) {
      throw Exception('Data Top 10 Core Skills tidak dapat dimuat.');
    }

    return TopCoreSkillResponseModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
