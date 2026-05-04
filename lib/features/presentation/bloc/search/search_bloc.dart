import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/resources/data_state.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../domain/entities/products/product_entity.dart';
import '../../../../domain/usecases/products/search_products_usecase.dart';

part 'search_event.dart';
part 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._search) : super(const SearchState()) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<_SearchExecuted>(_onExecute);
    on<SearchCleared>((_, emit) {
      _debouncer.cancel();
      emit(const SearchState());
    });
  }

  final SearchProductsUseCase _search;
  final Debouncer _debouncer = Debouncer();

  void _onQueryChanged(SearchQueryChanged event, Emitter<SearchState> emit) {
    final query = event.query.trim();
    if (query.isEmpty) {
      _debouncer.cancel();
      emit(const SearchState());
      return;
    }
    emit(state.copyWith(query: query, status: SearchStatus.loading));
    _debouncer.run(() => add(_SearchExecuted(query)));
  }

  Future<void> _onExecute(
    _SearchExecuted event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query != state.query) return; // stale debounce fire
    final result = await _search(event.query);
    if (event.query != state.query) return;
    switch (result) {
      case DataSuccess(:final data):
        emit(state.copyWith(status: SearchStatus.success, results: data));
      case DataFailure(:final message):
        emit(
          state.copyWith(status: SearchStatus.failure, errorMessage: message),
        );
    }
  }

  @override
  Future<void> close() async {
    _debouncer.dispose();
    return super.close();
  }
}
