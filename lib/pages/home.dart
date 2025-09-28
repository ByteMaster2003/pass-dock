import 'package:flutter/material.dart';
import 'package:pass_dock/widgets/logout.dart';

import '../pages/vault_item.dart';
import '../widgets/list_vault_items.dart';
import '../widgets/search_bar.dart';
import '../widgets/theme_icon.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Passwords"),
        actionsPadding: EdgeInsets.only(right: 10.0),
        actions: [ThemeIcon()],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Drawer",
                  style: TextStyle(fontSize: 25),
                  textAlign: TextAlign.start,
                ),
                SizedBox(height: 20.0),
                LogOutWidget(),
              ],
            ),
          ),
        ),
      ),
      body: Center(
        child: Container(
          margin: EdgeInsets.only(top: deviceWidth > 500 ? 50.0 : 0),
          padding: const EdgeInsets.all(20.0),
          width: deviceWidth > 500 ? 500 : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 20.0,
            children: [
              SizedBox(height: 5.0),
              Row(
                spacing: 10.0,
                children: [
                  CustomSearchBar(),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VaultItemPage(isNew: true),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: deviceWidth > 500 ? 15 : 10,
                      ),
                    ),

                    child: Icon(Icons.add, size: 30),
                  ),
                ],
              ),
              ListVaultItems(),
            ],
          ),
        ),
      ),
    );
  }
}
