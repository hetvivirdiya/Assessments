import 'package:flutter/material.dart';

import 'food_item.dart';
import 'database_helper.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => SavedScreenState();
}

class SavedScreenState extends State<SavedScreen> {
  List<FoodItem> savedFoods = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result =
          await DatabaseHelper.instance.getBookmarks();

      if (!mounted) return;

      setState(() {
        savedFoods = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load bookmarks';
      });
    }
  }

  Future<void> deleteBookmark(int id) async {
    try {
      await DatabaseHelper.instance.removeBookmark(id);

      if (!mounted) return;

      setState(() {
        savedFoods.removeWhere(
          (food) => food.id == id,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bookmark deleted'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delete failed: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Text(errorMessage!),
      );
    }

    if (savedFoods.isEmpty) {
      return const Center(
        child: Text(
          'No bookmarks saved yet',
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: savedFoods.length,

      itemBuilder: (context, index) {
        final food = savedFoods[index];

        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.bookmark,
              color: Colors.orange,
            ),

            title: Text(food.name),

            subtitle: Text(
              '₹${food.price.toStringAsFixed(0)}\n'
              '${food.description}',
            ),

            isThreeLine: true,

            trailing: IconButton(
              icon: const Icon(
                Icons.delete,
                color: Colors.red,
              ),

              onPressed: () {
                deleteBookmark(food.id);
              },
            ),
          ),
        );
      },
    );
  }
}
