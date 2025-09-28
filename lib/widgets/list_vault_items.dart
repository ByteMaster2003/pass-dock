import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pass_dock/data/notifiers.dart';
import 'package:pass_dock/pages/vault_item.dart';
import 'package:provider/provider.dart';

class ListVaultItems extends StatefulWidget {
  const ListVaultItems({super.key});

  @override
  State<ListVaultItems> createState() => _ListVaultItemsState();
}

class _ListVaultItemsState extends State<ListVaultItems> {
  Future<void> _handleRefresh() async {
    // 1. Access the Notifier instance using read<>
    final notifier = context.read<DataNotifier>();

    // 2. Call the async function and await its completion.
    // The Future<void> return type satisfies the RefreshIndicator's requirement.
    await notifier.fetchVaultData(context);
  }

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (mounted) context.read<DataNotifier>().fetchVaultData(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DataNotifier>(
      builder: (context, notifier, child) {
        // Get filtered Items
        final itemsToDisplay = notifier.filteredItems;

        // Return ListView Widget
        return Expanded(
          child: RefreshIndicator(
            onRefresh: _handleRefresh,
            child: ListView.builder(
              itemCount: itemsToDisplay.length,
              itemBuilder: (context, index) {
                final item = itemsToDisplay[index];

                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 0, vertical: 4.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),

                  child: ListTile(
                    leading: Icon(Icons.key),
                    title: Text(
                      item.label,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.username ?? "",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          "Last updated: ${DateFormat('dd MMM yyyy').format(item.updatedAt)}",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              VaultItemPage(item: item, isEdit: false),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
