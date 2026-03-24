// models
import 'package:cake_it_app/src/data/models/cake.dart';

enum CakeListStatus {
  initial,
  loading,
  success,
  failure,
}

final class CakeListState {
  final CakeListStatus status;
  final List<Cake> cakes;
  final String? errorMessage;

  const CakeListState(
      {this.status = CakeListStatus.initial,
      this.cakes = const [],
      this.errorMessage});

  CakeListState copyWith({
    CakeListStatus? status,
    List<Cake>? cakes,
    String? errorMessage,
  }) {
    return CakeListState(
      status: status ?? this.status,
      cakes: cakes ?? this.cakes,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
