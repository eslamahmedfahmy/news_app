// ignore_for_file: use_key_in_widget_constructors, prefer_const_constructors

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app/layout/news_app/cubit/cubit.dart';
import 'package:news_app/layout/news_app/cubit/states.dart';
import 'package:news_app/shared/components/components.dart';

class SportsScreen extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewsCubit,NewsStates>(
      listener:(context,state)=>NewsCubit(),
      builder: (context,state){
        var cubit = NewsCubit.get(context);
        var list = cubit.sports;
        if (!cubit.sportsLoading && list.isEmpty) {
          return emptyMessage(
              cubit.sportsError ?? 'No articles for this country.');
        }
        return  articleBuilder(list);
      },
    );
  }
}