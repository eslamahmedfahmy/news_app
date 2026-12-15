// ignore_for_file: prefer_const_constructors, avoid_print

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app/layout/news_app/cubit/states.dart';
import 'package:news_app/modules/business/business_screan.dart';
import 'package:news_app/modules/science/science_screen.dart';
import 'package:news_app/modules/sports/sports_screen.dart';
import 'package:news_app/shared/network/local/cache_helper.dart';
import 'package:news_app/shared/network/remote/dio_helper.dart';



class NewsCubit extends Cubit<NewsStates>{
  NewsCubit():super(NewsInitialState());
  static NewsCubit get(BuildContext context)=>BlocProvider.of(context);
  int currentIndex=0;
  List<Widget> screens=[
    BusinessScreen(),
    SportsScreen(),
    ScienceScreen(),
  ];
  List<BottomNavigationBarItem> bottomItems =[
    BottomNavigationBarItem(
      icon: Icon(Icons.business,),
      label: 'Business',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.sports_martial_arts,),
      label: 'Sports',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.science,),
      label: 'Science',
    ),
  ];
  List<String> title=[
    'Business',
    'Sports',
    'Science',

  ];
  void changeBottomNavigationBar(int index){
    currentIndex=index;
    emit(NewsBottomNavState());
  }
  // Read at build time, never from source:
  //   flutter run --dart-define=NEWSAPI_KEY=<key>
  //   flutter build web --dart-define=NEWSAPI_KEY=<key>
  static const String apiKey = String.fromEnvironment('NEWSAPI_KEY');
  static const String _missingKey =
      'No NewsAPI key. Build with --dart-define=NEWSAPI_KEY=<key>.';
  // Per tab, so a tab can say why it is empty. The bloc state is shared by all
  // tabs, so the last request to finish would otherwise hide the others.
  String? businessError, sportsError, scienceError, searchError;
  bool businessLoading = false,
      sportsLoading = false,
      scienceLoading = false,
      searchLoading = false;
  String country='eg';

  List<dynamic> business=[];
  void getBusiness(){
    if (apiKey.isEmpty) {
      businessLoading = false;
      businessError = _missingKey;
      emit(NewsGetBusinessErrorState(_missingKey));
      return;
    }
    businessLoading = true;
    businessError = null;
    emit(NewsGetBusinessLoadingState());
    DioHelper.getData(
      urlPath:"v2/top-headlines" ,
      query: {
        'country':country,
        'category':'business',
        'apiKey':apiKey,
      },
    ).then((value) {
      business=value.data["articles"];
      businessLoading = false;
      businessError = null;
      emit(NewsGetBusinessSuccessState());
    }).catchError((er){
      businessLoading = false;
      businessError = er.toString();
      emit(NewsGetBusinessErrorState(er.toString()));

    });


  }
  List<dynamic> sports=[];
  void getSports(){
    if (apiKey.isEmpty) {
      sportsLoading = false;
      sportsError = _missingKey;
      emit(NewsGetSportsErrorState(_missingKey));
      return;
    }
    sportsLoading = true;
    sportsError = null;
    emit(NewsGetSportsLoadingState());
    DioHelper.getData(
      urlPath: 'v2/top-headlines',
      query:  {
        'country':country,
        'category':'sports',
        'apiKey':apiKey,
      },
    ).then((value){
      sports=value.data["articles"];
      sportsLoading = false;
      sportsError = null;
      emit(NewsGetSportsSuccessState());
    }).catchError((error){
      sportsLoading = false;
      sportsError = error.toString();
      emit(NewsGetSportsErrorState(error));
    });
  }
  List<dynamic> science=[];
  void getScience(){
    if (apiKey.isEmpty) {
      scienceLoading = false;
      scienceError = _missingKey;
      emit(NewsGetScienceErrorState(_missingKey));
      return;
    }
    scienceLoading = true;
    scienceError = null;
    emit(NewsGetScienceLoadingState());
    DioHelper.getData(
      urlPath: 'v2/top-headlines',
      query:  {
        'country':country,
        'category':'science',
        'apiKey':apiKey,
      },
    ).then((value){
      science=value.data["articles"];
      scienceLoading = false;
      scienceError = null;
      emit(NewsGetScienceSuccessState());
    }).catchError((error){
      scienceLoading = false;
      scienceError = error.toString();
      emit(NewsGetScienceErrorState(error));
    });
  }
  List<dynamic> search=[];
  void getSearch(String value){
    if (apiKey.isEmpty) {
      searchLoading = false;
      searchError = _missingKey;
      emit(NewsGetSearchErrorState(_missingKey));
      return;
    }
    searchLoading = true;
    searchError = null;
    DioHelper.getData(
        urlPath: "v2/everything",
        query: {
          'q':value,
          'apiKey':apiKey,
        }).then((value){
      search=value.data["articles"];
      searchLoading = false;
      searchError = null;
      emit(NewsGetSearchSuccessState());
    }).catchError((error){
      searchLoading = false;
      searchError = error.toString();
      emit(NewsGetSearchErrorState(error));
    });

  }

  bool isDark=false;

  void changeMode({
    bool? fromCache,
  })  {
    if(fromCache!=null){
      isDark=fromCache;
      emit(NewsChangeModeState());
    }
    else{
      isDark=!isDark;
      CacheHelper.setBoolData(key:'isDark', value: isDark).then((value){
        emit(NewsChangeModeState());
      });
    }




  }

  void changeCountry(String country){{
    if(this.country!=country){
      this.country=country;
      if(currentIndex==0){
        getBusiness();
        getSports();
        getScience();
      }
      if(currentIndex==1){
        getSports();
        getBusiness();
        getScience();
      }
      if(currentIndex==2){
        getScience();
        getSports();
        getBusiness();
      }



    }
  }}

}