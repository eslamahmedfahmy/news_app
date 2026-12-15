// ignore_for_file: use_key_in_widget_constructors, prefer_const_constructors

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app/layout/news_app/cubit/cubit.dart';
import 'package:news_app/layout/news_app/cubit/states.dart';
import 'package:news_app/shared/components/components.dart';


class ScienceScreen extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewsCubit, NewsStates>(
      listener: (context, state) => NewsCubit(),
      builder: (context, state) {
        var cubit = NewsCubit.get(context);
        List<dynamic> list = cubit.science;
        if (!cubit.scienceLoading && list.isEmpty) {
          return emptyMessage(
              cubit.scienceError ?? 'No articles for this country.');
        }
        return articleBuilder(list);
      },
    );
  }
}