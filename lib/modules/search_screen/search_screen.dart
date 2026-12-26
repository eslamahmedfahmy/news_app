// ignore_for_file: use_key_in_widget_constructors, prefer_const_constructors, must_be_immutable, curly_braces_in_flow_control_structures

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app/layout/news_app/cubit/cubit.dart';
import 'package:news_app/layout/news_app/cubit/states.dart';
import 'package:news_app/shared/components/components.dart';

class SearchScreen extends StatefulWidget {
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewsCubit, NewsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = NewsCubit.get(context);
        final list = cubit.search;
        return Scaffold(
          appBar: AppBar(),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: defaultFromField(
                    context: context,
                    controller: searchController,
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Search must not be empty';
                      }
                      return null;
                    },
                    labelText: 'Search',
                    prefix: Icons.search,
                    onChange: (value) {
                      // An empty field clears nothing; it does not query.
                      cubit.getSearch(value);
                    }),
              ),
              Expanded(
                child: cubit.searchLoading
                    ? const Center(child: CircularProgressIndicator())
                    : list.isEmpty
                        ? emptyMessage(
                            cubit.searchError ?? 'No articles for this search.')
                        : articleBuilder(list, isSearch: true),
              ),
            ],
          ),
        );
      },
    );
  }
}
