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
import 'package:eder_app/data/repository/repository.dart';
import 'package:eder_app/models/news/news.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rss_news_event.dart';
part 'rss_news_state.dart';
part 'rss_news_bloc.freezed.dart';

class RssNewsBloc extends Bloc<RssNewsEvent, RssNewsState> {
  final RssNewsRepository _rssNewsRepository;

  RssNewsBloc(this._rssNewsRepository) : super(const RssNewsState()) {
    on<_Fetch>(_onFetch);
  }

  Future<void> _onFetch(event, Emitter<RssNewsState> emit) async {
    emit(state.copyWith(status: RssNewsStateStatus.loading, error: ''));

    try {
      final response = await _rssNewsRepository.getRssNews();

      emit(state.copyWith(status: RssNewsStateStatus.loaded, data: response));
    } catch (e) {
      emit(
        state.copyWith(
          status: RssNewsStateStatus.error,
          error: AppErrorMessage.from(
            e,
            fallback: 'Berita terbaru gagal dimuat. Silakan coba lagi.',
          ),
        ),
      );
    }
  }
}
