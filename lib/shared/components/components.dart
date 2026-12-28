// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, avoid_types_as_parameter_names, non_constant_identifier_names

import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:news_app/modules/web_view/web_view_screen.dart';

/// The published time as `2026-12-26 09:30`, or null when the service sends
/// something that is not a date. The old code cut fixed slices out of the raw
/// string, which threw as soon as a value was missing or short.
String? articleTimestamp(dynamic publishedAt) {
  if (publishedAt is! String) return null;
  final parsed = DateTime.tryParse(publishedAt);
  if (parsed == null) return null;
  final local = parsed.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)}  '
      '${two(local.hour)}:${two(local.minute)}';
}

/// Shown when a tab has nothing to list: a missing key, a failed request, or
/// an empty result. Without it the tab spun forever and said nothing.
Widget emptyMessage(String text) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Text(
          text,
          textAlign: TextAlign.center,
        ),
      ),
    );

Widget defaultFromField({
  required BuildContext context,
  required TextEditingController controller,
  required TextInputType keyboardType,
  Function? onSubmit,
  Function(String)? onChange,
  required String? Function(String?) validator,
  required String labelText,
  IconData? prefix,
  IconData? suffix,
  Function()? suffixOnPressed,
  bool isPassword = false,
}) =>
    TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onFieldSubmitted: onSubmit == null ? null : (v) => onSubmit(v),
      onChanged: onChange,
      validator: validator,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: Theme.of(context).textTheme.labelMedium,
        border: OutlineInputBorder(),
        prefixIcon: prefix != null
            ? Icon(
                prefix,
                color: Theme.of(context).iconTheme.color,
              )
            : null,
        suffixIcon: suffix != null
            ? IconButton(
                icon: Icon(suffix),
                onPressed: suffixOnPressed,
              )
            : null,
      ),
      style: TextStyle(
        color: Theme.of(context).iconTheme.color,
      ),
      textDirection: TextDirection.ltr,
    );

Widget articleBuilder(
  List<dynamic> list, {
  bool isSearch = false,
}) =>
    ConditionalBuilder(
      condition: list.isNotEmpty,
      builder: (context) => ListView.separated(
        physics: BouncingScrollPhysics(),
        itemBuilder: (context, index) => buildArticleItem(list[index], context),
        separatorBuilder: (context, index) => divider(),
        itemCount: list.length,
      ),
      fallback: (context) =>
          Center(child: isSearch ? Container() : CircularProgressIndicator()),
    );

Widget buildArticleItem(dynamic article, BuildContext context) {
  if (article is! Map) return const SizedBox.shrink();
  final url = article['url'];
  final timestamp = articleTimestamp(article['publishedAt']);
  return InkWell(
    onTap: url is String && url.isNotEmpty
        ? () => navigateTo(context, WebViewScreen(url))
        : null,
    child: Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          SizedBox(
              width: 120.0,
              height: 100.0,
              child: article['urlToImage'] is String &&
                      (article['urlToImage'] as String).isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(20.0),
                      child: CachedNetworkImage(
                        placeholder: (context, url) => Image.asset(
                          'assets/images/loadingOrange.gif',
                        ),
                        imageUrl: article['urlToImage'] as String,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => Image.asset(
                          'assets/images/notAvailable.jpg',
                        ),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(20.0),
                      child: Image.asset('assets/images/notAvailable.jpg'),
                    )),
          SizedBox(
            width: 20.0,
          ),
          Expanded(
            child: SizedBox(
              height: 120,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${article['title']}',
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (timestamp != null)
                    Text(
                      timestamp,
                      style: TextStyle(
                        fontSize: 16.0,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget divider() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        height: 1,
        color: Colors.grey,
      ),
    );

void navigateTo(BuildContext context, Widget page) => Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
