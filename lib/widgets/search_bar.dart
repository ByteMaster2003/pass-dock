import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pass_dock/data/notifiers.dart';
import 'package:provider/provider.dart';

class CustomSearchBar extends StatefulWidget {
  const CustomSearchBar({super.key});

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final _search = TextEditingController();
  Timer? _debounce;

  InputDecoration customStyle = InputDecoration(
    hintText: "Search...",
    hintStyle: TextStyle(fontSize: 14),
    isDense: true,
    prefixIcon: Icon(Icons.search, size: 25),
    contentPadding: EdgeInsets.all(8.0),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
  );

  @override
  void dispose() {
    _search.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 9,
      child: Consumer<DataNotifier>(
        builder: (context, notifier, child) {
          return TextField(
            controller: _search,
            onChanged: (value) {
              if (_debounce?.isActive ?? false) _debounce!.cancel();
              _debounce = Timer(const Duration(milliseconds: 500), () {
                notifier.setSearchText = value;
              });
            },
            style: TextStyle(fontSize: 14),
            decoration: customStyle,
          );
        },
      ),
    );
  }
}
