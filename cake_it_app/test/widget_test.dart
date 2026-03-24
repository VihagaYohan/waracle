import 'package:cake_it_app/src/core/network/app_http_client.dart';
import 'package:cake_it_app/src/data/repositories/cake_repository.dart';
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_bloc.dart';
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_event.dart';
import 'package:cake_it_app/src/features/cake_list/view/cake_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// ─── Helpers ────────────────────────────────────────────────────────────────

const _fakeCakesJson = '''
[
  {"title": "Lemon Cheesecake", "desc": "A zesty lemon cheesecake", "image": ""},
  {"title": "Carrot Cake",      "desc": "Classic carrot cake",      "image": ""}
]
''';

Widget _buildTestApp({required CakeRepository repository}) {
  return BlocProvider(
    create: (_) => CakeListBloc(repository: repository)
      ..add(const LoadCakeList()),
    child: const MaterialApp(home: CakeListView()),
  );
}

CakeRepository _buildRepository({
  required bool succeed,
  Duration delay = Duration.zero,
}) {
  return CakeRepository(
    client: AppHttpClient(
      client: MockClient((_) async {
        await Future.delayed(delay);
        return succeed
            ? http.Response(_fakeCakesJson, 200)
            : http.Response('error', 500);
      }),
    ),
  );
}

// ─── Tests ───────────────────────────────────────────────────────────────────

void main() {
  group('CakeListView', () {
    testWidgets('shows loading indicator while fetching', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          repository: _buildRepository(
            succeed: true,
            delay: const Duration(seconds: 1),
          ),
        ),
      );

      // After pump but before response arrives
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows cake titles after successful fetch', (tester) async {
      await tester.pumpWidget(
          _buildTestApp(repository: _buildRepository(succeed: true)));
      await tester.pumpAndSettle();

      expect(find.text('Lemon Cheesecake'), findsOneWidget);
      expect(find.text('Carrot Cake'), findsOneWidget);
    });

    testWidgets('shows cake subtitles after successful fetch', (tester) async {
      await tester.pumpWidget(
          _buildTestApp(repository: _buildRepository(succeed: true)));
      await tester.pumpAndSettle();

      expect(find.text('A zesty lemon cheesecake'), findsOneWidget);
    });

    testWidgets('shows retry button on fetch failure', (tester) async {
      await tester.pumpWidget(
          _buildTestApp(repository: _buildRepository(succeed: false)));
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    });

    testWidgets('retry button triggers a new fetch', (tester) async {
      int callCount = 0;

      final repository = CakeRepository(
        client: AppHttpClient(
          client: MockClient((_) async {
            callCount++;
            // First call fails, second succeeds
            return callCount == 1
                ? http.Response('error', 500)
                : http.Response(_fakeCakesJson, 200);
          }),
        ),
      );

      await tester.pumpWidget(_buildTestApp(repository: repository));
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Lemon Cheesecake'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });
  });
}
