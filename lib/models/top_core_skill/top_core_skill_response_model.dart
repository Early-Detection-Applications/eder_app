import 'top_core_skill_model.dart';

class TopCoreSkillResponseModel {
  final List<TopCoreSkillModel> data;

  const TopCoreSkillResponseModel({required this.data});

  factory TopCoreSkillResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    if (rawData is! List) {
      throw const FormatException('Data Top 10 Core Skills tidak valid.');
    }

    return TopCoreSkillResponseModel(
      data: rawData
          .map((item) {
            if (item is! Map) {
              throw const FormatException('Item Core Skill tidak valid.');
            }
            return TopCoreSkillModel.fromJson(Map<String, dynamic>.from(item));
          })
          .toList(growable: false),
    );
  }
}
