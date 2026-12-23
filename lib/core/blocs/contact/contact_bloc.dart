// Copyright 2026 ariefsetyonugroho
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'package:eder_app/core/error/error.dart';
import 'package:eder_app/data/repository/kepakaran_repository.dart';
import 'package:eder_app/models/kepakaran/kepakaran_model.dart';
import 'package:eder_app/models/pagination/pagination_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'contact_event.dart';
part 'contact_state.dart';
part 'contact_bloc.freezed.dart';

class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final KepakaranRepository _repository;

  ContactBloc(this._repository) : super(const ContactState()) {
    on<_Fetch>(_onFetch);
  }

  Future<void> _onFetch(_Fetch event, Emitter<ContactState> emit) async {
    try {
      emit(state.copyWith(status: ContactStatus.loading));

      final response = await _repository.getList(
        page: event.page,
        perPage: event.perPage,
      );
      emit(
        state.copyWith(
          status: ContactStatus.loaded,
          data: response.data,
          pagination: response.pagination,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ContactStatus.error,
          error: AppErrorMessage.from(
            e,
            fallback: 'Struktur kepakaran gagal dimuat. Silakan coba lagi.',
          ),
        ),
      );
    }
  }
}
