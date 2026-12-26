import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/layout/news_app/cubit/cubit.dart';
import 'package:news_app/layout/news_app/cubit/states.dart';
import 'package:news_app/shared/network/remote/dio_helper.dart';

import 'support/fake_adapter.dart';

void main() {
  const key = 'test-secret-key';

  test('the newest search wins when an older one answers later', () async {
    final release = Completer<void>();
    var calls = 0;
    final adapter = FakeAdapter((options) async {
      calls++;
      if (calls == 1) {
        await release.future;
        return FakeAdapter.jsonResponse({
          'articles': [
            {'title': 'stale'}
          ]
        });
      }
      return FakeAdapter.jsonResponse({
        'articles': [
          {'title': 'fresh'}
        ]
      });
    });
    DioHelper.init(client: dioWith(adapter));
    final cubit = NewsCubit(apiKey: key);

    final older = cubit.getSearch('cairo');
    final newer = cubit.getSearch('alexandria');
    await newer;
    release.complete();
    await older;

    expect(cubit.search.single['title'], 'fresh');
    expect(cubit.searchError, isNull);
    await cubit.close();
  });

  test('an empty search never reaches the service', () async {
    final adapter = FakeAdapter(
        (options) async => FakeAdapter.jsonResponse({'articles': []}));
    DioHelper.init(client: dioWith(adapter));
    final cubit = NewsCubit(apiKey: key);

    await cubit.getSearch('   ');

    expect(adapter.requested, isEmpty);
    expect(cubit.searchLoading, isFalse);
    await cubit.close();
  });

  test('the key travels in a header and the error stays readable', () async {
    final adapter = FakeAdapter((options) async => FakeAdapter.jsonResponse(
          {
            'status': 'error',
            'code': 'apiKeyInvalid',
            'message': 'Your API key is invalid or incorrect.',
          },
          status: 401,
        ));
    DioHelper.init(client: dioWith(adapter));
    final cubit = NewsCubit(apiKey: key);
    final states = <NewsStates>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getBusiness();
    await Future<void>.delayed(Duration.zero);

    expect(adapter.requested.single, isNot(contains('apiKey')));
    expect(adapter.requested.single, isNot(contains(key)));
    expect(states.last, isA<NewsGetBusinessErrorState>());
    final message = (states.last as NewsGetBusinessErrorState).error;
    expect(message, 'Your API key is invalid or incorrect.');
    expect(message, isNot(contains(key)));
    await sub.cancel();
    await cubit.close();
  });

  test('closing the cubit during a request does not throw', () async {
    final release = Completer<void>();
    final adapter = FakeAdapter((options) async {
      await release.future;
      return FakeAdapter.jsonResponse({'articles': []});
    });
    DioHelper.init(client: dioWith(adapter));
    final cubit = NewsCubit(apiKey: key);

    final pending = cubit.getBusiness();
    await cubit.close();
    release.complete();

    await pending;
  });

  test('without a key the tab says so and nothing is requested', () async {
    final adapter = FakeAdapter(
        (options) async => FakeAdapter.jsonResponse({'articles': []}));
    DioHelper.init(client: dioWith(adapter));
    final cubit = NewsCubit(apiKey: '');
    final states = <NewsStates>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getSports();
    await Future<void>.delayed(Duration.zero);

    expect(adapter.requested, isEmpty);
    expect(states.last, isA<NewsGetSportsErrorState>());
    expect((states.last as NewsGetSportsErrorState).error,
        contains('NEWSAPI_KEY'));
    await sub.cancel();
    await cubit.close();
  });
}
