import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'ui/home/home_page.dart';
import 'ui/search_view_model.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TuwenApp());
}

class TuwenApp extends StatelessWidget {
  const TuwenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SearchViewModel(),
      child: MaterialApp(
        title: '图文搜',
        debugShowCheckedModeBanner: false,
        theme: buildTuwenTheme(),
        home: const HomePage(),
      ),
    );
  }
}
