import 'package:flutter_bloc/flutter_bloc.dart';

// repositories
import 'package:cake_it_app/src/data/repositories/cake_repository.dart';
// events
import 'cake_list_event.dart';
// states
import 'cake_list_state.dart';
// core
import 'package:cake_it_app/src/core/errors/exceptions.dart';

class CakeListBloc extends Bloc<CakeListEvent, CakeListState> {
  final CakeRepository _repository;

  CakeListBloc({required CakeRepository repository})
      : _repository = repository,
        super(const CakeListState()) {
    on<LoadCakeList>(_onLoad);
    on<RefreshCakeList>(_onRefresh);
  }

  // Initial load — emits loading state (shows full-screen spinner)
  Future<void> _onLoad(
  LoadCakeList event,
  Emitter<CakeListState> emit,
) async {
  emit(state.copyWith(status: CakeListStatus.loading));
  try {
    final cakes = await _repository.fetchCakes();
    emit(state.copyWith(status: CakeListStatus.success, cakes: cakes));
  } on NetworkException catch (e) {
    emit(state.copyWith(
      status: CakeListStatus.failure,
      errorMessage: e.message,
    ));
  } on ServerException catch (e) {
    emit(state.copyWith(
      status: CakeListStatus.failure,
      errorMessage: e.toString(),
    ));
  }
}

  // Pull-to-refresh — does NOT emit loading (keeps list visible)
Future<void> _onRefresh(
  RefreshCakeList event,
  Emitter<CakeListState> emit,
) async {
  try {
    final cakes = await _repository.fetchCakes();
    emit(state.copyWith(status: CakeListStatus.success, cakes: cakes));
  } on NetworkException catch (e) {
    emit(state.copyWith(
      status: CakeListStatus.failure,
      errorMessage: e.message,
    ));
  } on ServerException catch (e) {
    emit(state.copyWith(
      status: CakeListStatus.failure,
      errorMessage: e.toString(),
    ));
  }
}
}
