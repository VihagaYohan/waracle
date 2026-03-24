import 'dart:io';

import 'package:cake_it_app/src/core/errors/exceptions.dart';
import 'package:cake_it_app/src/core/network/app_http_client.dart';
import 'package:cake_it_app/src/data/models/cake.dart';
import 'package:cake_it_app/src/data/repositories/cake_repository.dart';
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_bloc.dart';
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_event.dart';
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Helpers

const _fakeCakesJson = '''
[
  {"title": "Lemon Cheesecake", "desc": "A zesty lemon cheesecake", "image": "https://example.com/1.jpg"},
  {"title": "Carrot Cake",      "desc": "Classic carrot cake",      "image": "https://example.com/2.jpg"}
]
''';

CakeRepository _buildRepository({
  required int statusCode,
  String? body,
  bool throwSocket = false,
}) {
  return CakeRepository(
    client: AppHttpClient(
      client: MockClient((_) async {
        if (throwSocket) throw const SocketException('no network');
        return http.Response(body ?? _fakeCakesJson, statusCode);
      }),
    ),
  );
}

// Cake model

void main() {
  group('Cake.fromJson', () {
    test('maps title, desc and image keys correctly', () {
      final cake = Cake.fromJson({
        'title': 'Lemon Cheesecake',
        'desc': 'A zesty lemon cheesecake',
        'image': 'https://example.com/1.jpg',
      });

      expect(cake.title, 'Lemon Cheesecake');
      expect(cake.description, 'A zesty lemon cheesecake');
      expect(cake.imageUrl, 'https://example.com/1.jpg');
    });

    test('falls back to empty strings when fields are missing', () {
      final cake = Cake.fromJson({});

      expect(cake.title, '');
      expect(cake.description, '');
      expect(cake.imageUrl, '');
    });
  });

  group('Cake.toJson', () {
    test('serialises using API keys (desc, image)', () {
      const cake = Cake(
        title: 'Lemon Cheesecake',
        description: 'A zesty lemon cheesecake',
        imageUrl: 'https://example.com/1.jpg',
      );

      final json = cake.toJson();

      expect(json['title'], 'Lemon Cheesecake');
      expect(json['desc'], 'A zesty lemon cheesecake');
      expect(json['image'], 'https://example.com/1.jpg');
      expect(json.containsKey('description'), isFalse);
      expect(json.containsKey('imageUrl'), isFalse);
    });
  });

  // CakeRepository

  group('CakeRepository.fetchCakes', () {
    test('returns a list of Cake on HTTP 200', () async {
      final cakes =
          await _buildRepository(statusCode: 200).fetchCakes();

      expect(cakes, hasLength(2));
      expect(cakes.first.title, 'Lemon Cheesecake');
      expect(cakes.first.description, 'A zesty lemon cheesecake');
    });

    test('throws ServerException on non-200 response', () async {
      expect(
        () => _buildRepository(statusCode: 500).fetchCakes(),
        throwsA(isA<ServerException>()),
      );
    });

    test('throws NetworkException on SocketException', () async {
      expect(
        () => _buildRepository(statusCode: 0, throwSocket: true).fetchCakes(),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  // CakeListBloc

  group('CakeListBloc', () {
    test('initial state is CakeListStatus.initial with empty list', () {
      final bloc =
          CakeListBloc(repository: _buildRepository(statusCode: 200));

      expect(bloc.state.status, CakeListStatus.initial);
      expect(bloc.state.cakes, isEmpty);
      bloc.close();
    });

    test('LoadCakeList emits loading → success with parsed cakes', () async {
      final bloc =
          CakeListBloc(repository: _buildRepository(statusCode: 200));

      expect(
        bloc.stream,
        emitsInOrder([
          predicate<CakeListState>(
              (s) => s.status == CakeListStatus.loading),
          predicate<CakeListState>(
              (s) => s.status == CakeListStatus.success && s.cakes.length == 2),
        ]),
      );

      bloc.add(const LoadCakeList());
      await bloc.close();
    });

    test('LoadCakeList emits loading → failure on server error', () async {
      final bloc =
          CakeListBloc(repository: _buildRepository(statusCode: 500));

      expect(
        bloc.stream,
        emitsInOrder([
          predicate<CakeListState>(
              (s) => s.status == CakeListStatus.loading),
          predicate<CakeListState>((s) =>
              s.status == CakeListStatus.failure &&
              s.errorMessage != null),
        ]),
      );

      bloc.add(const LoadCakeList());
      await bloc.close();
    });

    test('LoadCakeList emits loading → failure on network error', () async {
      final bloc = CakeListBloc(
          repository: _buildRepository(statusCode: 0, throwSocket: true));

      expect(
        bloc.stream,
        emitsInOrder([
          predicate<CakeListState>(
              (s) => s.status == CakeListStatus.loading),
          predicate<CakeListState>((s) =>
              s.status == CakeListStatus.failure &&
              s.errorMessage!.contains('internet')),
        ]),
      );

      bloc.add(const LoadCakeList());
      await bloc.close();
    });

    test('RefreshCakeList does not emit loading state', () async {
      final bloc =
          CakeListBloc(repository: _buildRepository(statusCode: 200));

      // Get to success state first
      bloc.add(const LoadCakeList());
      await bloc.stream
          .firstWhere((s) => s.status == CakeListStatus.success);

      // Collect states during refresh
      final refreshStates = <CakeListState>[];
      final sub = bloc.stream.listen(refreshStates.add);

      bloc.add(const RefreshCakeList());
      await bloc.stream
          .firstWhere((s) => s.status == CakeListStatus.success);

      await sub.cancel();
      await bloc.close();

      expect(
        refreshStates.any((s) => s.status == CakeListStatus.loading),
        isFalse,
        reason: 'Pull-to-refresh must not show loading state',
      );
    });
  });
}
