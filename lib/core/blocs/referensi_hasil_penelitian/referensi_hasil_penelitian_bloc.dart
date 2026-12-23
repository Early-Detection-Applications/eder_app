// Copyright 2026 ariefsetyonugroho
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     https://www.apache.org/licenses/LICENSE-2.0
import 'package:eder_app/core/error/error.dart';
import 'package:eder_app/data/repository/referensi_hasil_penelitian_repository.dart';
import 'package:eder_app/models/models.dart';
import 'package:eder_app/models/referensi_hasil_penelitian/referensi_hasil_penelitian_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'referensi_hasil_penelitian_event.dart';
part 'referensi_hasil_penelitian_state.dart';
part 'referensi_hasil_penelitian_bloc.freezed.dart';

final _yearPattern = RegExp(r'\d{4}');

int? _getPublicationYear(String? value) {
  final years = _yearPattern.allMatches(value?.trim() ?? '');
  if (years.isEmpty) return null;

  return int.tryParse(years.last.group(0)!);
}

class ReferensiHasilPenelitianBloc
    extends Bloc<ReferensiHasilPenelitianEvent, ReferensiHasilPenelitianState> {
  final ReferensiHasilPenelitianRepository _repository;
  List<ReferensiHasilPenelitianModel>? _allItems;
  int? _cachedPerPage;

  ReferensiHasilPenelitianBloc(this._repository)
    : super(const ReferensiHasilPenelitianState()) {
    on<_Fetch>(_onFetch);
    on<_FetchDetail>(_onFetchDetail);
  }

  Future<void> _onFetch(
    _Fetch event,
    Emitter<ReferensiHasilPenelitianState> emit,
  ) async {
    emit(
      state.copyWith(
        listStatus: ReferensiHasilPenelitianStateStatus.loading,
        error: '',
      ),
    );

    try {
      if (_allItems == null || _cachedPerPage != event.perPage) {
        final firstPage = await _repository.getList(
          page: 1,
          perPage: event.perPage,
        );
        final allItems = [...?firstPage.data];
        final pagination = firstPage.pagination;
        final reportedLastPage = pagination?.lastPage ?? 1;
        final totalItems = pagination?.total;
        final lastPageFromTotal = totalItems == null || totalItems == 0
            ? 1
            : (totalItems + event.perPage - 1) ~/ event.perPage;
        final lastPage = reportedLastPage > lastPageFromTotal
            ? reportedLastPage
            : lastPageFromTotal;

        for (var page = 2; page <= lastPage; page++) {
          final response = await _repository.getList(
            page: page,
            perPage: event.perPage,
          );
          allItems.addAll(response.data ?? []);
        }

        allItems.sort((a, b) {
          final yearA = _getPublicationYear(a.tahun);
          final yearB = _getPublicationYear(b.tahun);

          if (yearA == null && yearB == null) {
            return (b.id ?? 0).compareTo(a.id ?? 0);
          }
          if (yearA == null) return 1;
          if (yearB == null) return -1;

          final yearComparison = yearB.compareTo(yearA);
          if (yearComparison != 0) return yearComparison;

          return (b.id ?? 0).compareTo(a.id ?? 0);
        });

        _allItems = allItems;
        _cachedPerPage = event.perPage;
      }

      final allItems = _allItems!;
      final startIndex = (event.page - 1) * event.perPage;
      final endIndex = (startIndex + event.perPage).clamp(0, allItems.length);
      final data = startIndex >= allItems.length
          ? <ReferensiHasilPenelitianModel>[]
          : allItems.sublist(startIndex, endIndex);
      final lastPage = allItems.isEmpty
          ? 1
          : (allItems.length + event.perPage - 1) ~/ event.perPage;

      emit(
        state.copyWith(
          listStatus: ReferensiHasilPenelitianStateStatus.loaded,
          data: data,
          pagination: PaginationModel(
            currentPage: event.page,
            lastPage: lastPage,
            perPage: event.perPage,
            total: allItems.length,
          ),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          listStatus: ReferensiHasilPenelitianStateStatus.error,
          error: AppErrorMessage.from(
            e,
            fallback: 'Referensi penelitian gagal dimuat. Silakan coba lagi.',
          ),
        ),
      );
    }
  }

  Future<void> _onFetchDetail(
    _FetchDetail event,
    Emitter<ReferensiHasilPenelitianState> emit,
  ) async {
    emit(
      state.copyWith(
        detailStatus: ReferensiHasilPenelitianStateStatus.loading,
        error: '',
      ),
    );

    try {
      final detail = await _repository.getDetail(event.id);
      emit(
        state.copyWith(
          detailStatus: ReferensiHasilPenelitianStateStatus.loaded,
          detail: detail,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          detailStatus: ReferensiHasilPenelitianStateStatus.error,
          error: AppErrorMessage.from(
            e,
            fallback: 'Detail penelitian gagal dimuat. Silakan coba lagi.',
          ),
        ),
      );
    }
  }
}
