// ignore_for_file: prefer_const_constructors, avoid_print

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_app/layout/news_app/cubit/states.dart';
import 'package:news_app/modules/business/business_screan.dart';
import 'package:news_app/modules/science/science_screen.dart';
import 'package:news_app/modules/sports/sports_screen.dart';
import 'package:news_app/shared/network/local/cache_helper.dart';
import 'package:news_app/shared/network/remote/dio_helper.dart';

class NewsCubit extends Cubit<NewsStates> {
  /// [apiKey] is for tests; the app reads the key at build time.
  NewsCubit({String? apiKey})
      : apiKeyOverride = apiKey,
        super(NewsInitialState());

  static NewsCubit get(BuildContext context) => BlocProvider.of(context);

  static const String _builtApiKey = String.fromEnvironment('NEWSAPI_KEY');
  static const String _missingKey =
      'No NewsAPI key. Build with --dart-define=NEWSAPI_KEY=<key>.';
  final String? apiKeyOverride;
  String get _apiKey => apiKeyOverride ?? _builtApiKey;

  int currentIndex = 0;
  List<Widget> screens = [
    BusinessScreen(),
    SportsScreen(),
    ScienceScreen(),
  ];
  List<BottomNavigationBarItem> bottomItems = [
    BottomNavigationBarItem(
      icon: Icon(
        Icons.business,
      ),
      label: 'Business',
    ),
    BottomNavigationBarItem(
      icon: Icon(
        Icons.sports_martial_arts,
      ),
      label: 'Sports',
    ),
    BottomNavigationBarItem(
      icon: Icon(
        Icons.science,
      ),
      label: 'Science',
    ),
  ];
  List<String> title = [
    'Business',
    'Sports',
    'Science',
  ];

  void changeBottomNavigationBar(int index) {
    currentIndex = index;
    emit(NewsBottomNavState());
  }

  // Per tab, so a tab can say why it is empty. The bloc state is shared by all
  // tabs, so the last request to finish would otherwise hide the others.
  String? businessError, sportsError, scienceError, searchError;
  bool businessLoading = false,
      sportsLoading = false,
      scienceLoading = false,
      searchLoading = false;
  String country = 'eg';

  // Bumped on every request; a response only lands if its request is still the
  // newest one, so a slow earlier search or country cannot overwrite it.
  int _businessRequest = 0,
      _sportsRequest = 0,
      _scienceRequest = 0,
      _searchRequest = 0;

  List<dynamic> business = [];
  List<dynamic> sports = [];
  List<dynamic> science = [];
  List<dynamic> search = [];

  Future<void> getBusiness() => _loadCategory(
        category: 'business',
        nextRequest: () => ++_businessRequest,
        isCurrent: (request) => request == _businessRequest,
        setLoading: (value) => businessLoading = value,
        setError: (value) => businessError = value,
        setArticles: (value) => business = value,
        loadingState: () => NewsGetBusinessLoadingState(),
        successState: () => NewsGetBusinessSuccessState(),
        errorState: (message) => NewsGetBusinessErrorState(message),
      );

  Future<void> getSports() => _loadCategory(
        category: 'sports',
        nextRequest: () => ++_sportsRequest,
        isCurrent: (request) => request == _sportsRequest,
        setLoading: (value) => sportsLoading = value,
        setError: (value) => sportsError = value,
        setArticles: (value) => sports = value,
        loadingState: () => NewsGetSportsLoadingState(),
        successState: () => NewsGetSportsSuccessState(),
        errorState: (message) => NewsGetSportsErrorState(message),
      );

  Future<void> getScience() => _loadCategory(
        category: 'science',
        nextRequest: () => ++_scienceRequest,
        isCurrent: (request) => request == _scienceRequest,
        setLoading: (value) => scienceLoading = value,
        setError: (value) => scienceError = value,
        setArticles: (value) => science = value,
        loadingState: () => NewsGetScienceLoadingState(),
        successState: () => NewsGetScienceSuccessState(),
        errorState: (message) => NewsGetScienceErrorState(message),
      );

  Future<void> _loadCategory({
    required String category,
    required int Function() nextRequest,
    required bool Function(int) isCurrent,
    required void Function(bool) setLoading,
    required void Function(String?) setError,
    required void Function(List<dynamic>) setArticles,
    required NewsStates Function() loadingState,
    required NewsStates Function() successState,
    required NewsStates Function(String) errorState,
  }) async {
    final request = nextRequest();
    final key = _apiKey;
    if (key.isEmpty) {
      setLoading(false);
      setError(_missingKey);
      emit(errorState(_missingKey));
      return;
    }
    setLoading(true);
    setError(null);
    emit(loadingState());
    try {
      final articles = await _articles(
        urlPath: 'v2/top-headlines',
        query: {'country': country, 'category': category},
        key: key,
      );
      if (isClosed || !isCurrent(request)) return;
      setArticles(articles);
      setLoading(false);
      setError(null);
      emit(successState());
    } catch (error) {
      if (isClosed || !isCurrent(request)) return;
      setLoading(false);
      setError(_message(error));
      emit(errorState(_message(error)));
    }
  }

  Future<void> getSearch(String value) async {
    final query = value.trim();
    if (query.isEmpty) return;
    final request = ++_searchRequest;
    final key = _apiKey;
    if (key.isEmpty) {
      searchLoading = false;
      searchError = _missingKey;
      emit(NewsGetSearchErrorState(_missingKey));
      return;
    }
    searchLoading = true;
    searchError = null;
    emit(NewsGetSearchLoadingState());
    try {
      final articles = await _articles(
        urlPath: 'v2/everything',
        query: {'q': query},
        key: key,
      );
      if (isClosed || request != _searchRequest) return;
      search = articles;
      searchLoading = false;
      searchError = null;
      emit(NewsGetSearchSuccessState());
    } catch (error) {
      if (isClosed || request != _searchRequest) return;
      searchLoading = false;
      searchError = _message(error);
      emit(NewsGetSearchErrorState(searchError!));
    }
  }

  Future<List<dynamic>> _articles({
    required String urlPath,
    required Map<String, dynamic> query,
    required String key,
  }) async {
    final response = await DioHelper.getData(
      urlPath: urlPath,
      query: query,
      apiKey: key,
    );
    final data = response.data;
    if (data is! Map || data['articles'] is! List) {
      throw const FormatException('No article list in the response.');
    }
    return data['articles'] as List<dynamic>;
  }

  /// A message for the user. Dio's own `toString` carries the request URI, so
  /// it is never shown: it can include the key and means nothing to a reader.
  String _message(Object error) {
    if (error is DioError) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) {
        return data['message'] as String;
      }
      switch (error.type) {
        case DioErrorType.connectTimeout:
        case DioErrorType.sendTimeout:
        case DioErrorType.receiveTimeout:
          return 'Could not reach the news service. Check your connection.';
        case DioErrorType.other:
          if (error.message.contains('SocketException') ||
              error.message.contains('Connection')) {
            return 'Could not reach the news service. Check your connection.';
          }
          return 'The news service could not be reached. Try again.';
        default:
          return 'The news service could not be reached. Try again.';
      }
    }
    return 'The news service sent an unexpected response. Try again.';
  }

  bool isDark = false;

  void changeMode({
    bool? fromCache,
  }) {
    if (fromCache != null) {
      isDark = fromCache;
      emit(NewsChangeModeState());
    } else {
      isDark = !isDark;
      CacheHelper.setBoolData(key: 'isDark', value: isDark).then((value) {
        if (!isClosed) emit(NewsChangeModeState());
      });
    }
  }

  void changeCountry(String country) {
    if (this.country == country) return;
    this.country = country;
    // Reload every tab; the newest request for each one wins.
    getBusiness();
    getSports();
    getScience();
  }
}
