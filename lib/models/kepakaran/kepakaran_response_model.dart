import 'package:eder_app/models/pagination/pagination_model.dart';

import 'kepakaran_model.dart';

class KepakaranResponseModel {
  final List<KepakaranModel> data;
  final PaginationModel? pagination;

  const KepakaranResponseModel({required this.data, this.pagination});

  factory KepakaranResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    if (rawData is! List) {
      throw const FormatException('Data kepakaran tidak valid.');
    }

    final rawPagination = json['pagination'];
    return KepakaranResponseModel(
      data: rawData
          .map((item) {
            if (item is! Map) {
              throw const FormatException('Item kepakaran tidak valid.');
            }
            return KepakaranModel.fromJson(Map<String, dynamic>.from(item));
          })
          .toList(growable: false),
      pagination: rawPagination is Map
          ? PaginationModel.fromJson(Map<String, dynamic>.from(rawPagination))
          : null,
    );
  }
}
