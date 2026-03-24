import 'dart:io';
import 'package:cake_it_app/src/settings/settings_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// models
import 'package:cake_it_app/src/data/models/cake.dart';
// bloc
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_bloc.dart';
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_event.dart';
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_state.dart';
// widgets
import 'package:cake_it_app/src/features/cake_list/widgets/cake_list_item.dart';

class CakeListView extends StatelessWidget {
  const CakeListView({super.key});

  static const routeName = "/";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎂 CakeItApp 🍰'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.restorablePushNamed(context, SettingsView.routeName);
            },
          ),
        ],
      ),
      body: BlocBuilder<CakeListBloc, CakeListState>(
        builder: (context, state) {
          return switch (state.status) {
            CakeListStatus.initial ||
            CakeListStatus.loading =>
              const Center(child: CircularProgressIndicator.adaptive()),
            CakeListStatus.failure => _ErrorView(
                message: state.errorMessage ?? 'Something went wrong.',
              ),
            CakeListStatus.success => _CakeListBody(cakes: state.cakes),
          };
        },
      ),
    );
  }
}

class _CakeListBody extends StatelessWidget {
  const _CakeListBody({required this.cakes});

  final List<Cake> cakes;

  Future<void> _onRefresh(BuildContext context) async {
    final bloc = context.read<CakeListBloc>();
    bloc.add(const RefreshCakeList());
    await bloc.stream.firstWhere(
      (s) =>
          s.status == CakeListStatus.success ||
          s.status == CakeListStatus.failure,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return CustomScrollView(
        slivers: [
          CupertinoSliverRefreshControl(
            onRefresh: () => _onRefresh(context),
          ),
          SliverList.builder(
            itemCount: cakes.length,
            itemBuilder: (context, index) => CakeListItem(cake: cakes[index]),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => _onRefresh(context),
      child: ListView.builder(
        restorationId: 'cakeListView',
        itemCount: cakes.length,
        itemBuilder: (context, index) => CakeListItem(cake: cakes[index]),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  context.read<CakeListBloc>().add(const LoadCakeList()),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/* import 'package:cake_it_app/src/features/cake.dart';
import 'package:cake_it_app/src/features/cake_details_view.dart';
import 'package:cake_it_app/src/settings/settings_view.dart';

import 'package:http/http.dart' as http;

/// Displays a list of cakes.
/// Hmmm Stateful Widget is used here, but it could be a StatelessWidget?
class CakeListView extends StatefulWidget {
  const CakeListView({
    super.key,
  });

  static const routeName = '/';

  @override
  State<CakeListView> createState() => _CakeListViewState();
}

class _CakeListViewState extends State<CakeListView> {
  List<Cake> cakes = [];

  @override
  void initState() {
    super.initState();
    fetchCakes();
  }

  Future<void> fetchCakes() async {
    final url = Uri.parse(
        "https://gist.githubusercontent.com/hart88/79a65d27f52cbb74db7df1d200c4212b/raw/ebf57198c7490e42581508f4f40da88b16d784ba/cakeList");
    final response = await http.get(url);
    await Future.delayed(const Duration(seconds: 2));
    if (response.statusCode == 200) {
      List<dynamic> decodedResponse = json.decode(response.body);
      setState(() {
        cakes = decodedResponse.map((cake) => Cake.fromJson(cake)).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎂CakeItApp🍰'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Navigate to the settings page. If the user leaves and returns
              // to the app after it has been killed while running in the
              // background, the navigation stack is restored.
              Navigator.restorablePushNamed(context, SettingsView.routeName);
            },
          ),
        ],
      ),
      body: ListView.builder(
        restorationId: 'cakeListView',
        itemCount: cakes.length,
        itemBuilder: (BuildContext context, int index) {
          final cake = cakes[index];

          return ListTile(
              title: Text('${cake.title}'),
              subtitle: Text('${cake.description}'),
              leading: CircleAvatar(
                child: Image.network(
                  cakes[index].image!,
                ),
              ),
              onTap: () {
                Navigator.restorablePushNamed(
                  context,
                  CakeDetailsView.routeName,
                  arguments: const Cake(
                    title: 'failed cake',
                    description: 'soggy bottom',
                    image: 'https://www.example.com',
                  ).toJson(),
                );
              });
        },
      ),
    );
  }
}
 */
