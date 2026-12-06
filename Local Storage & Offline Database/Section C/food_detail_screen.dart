import 'package:flutter/material.dart';

import 'food_item.dart';
import 'database_helper.dart';

class FoodDetailScreen extends StatefulWidget {
  const FoodDetailScreen({super.key});

  @override
  State<FoodDetailScreen> createState() =>
      _FoodDetailScreenState();
}

class _FoodDetailScreenState
    extends State<FoodDetailScreen> {
  bool isBookmarked = false;
  bool isLoading = true;
  bool isSaving = false;

  late FoodItem food;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    food = ModalRoute.of(context)!.settings.arguments
        as FoodItem;

    checkBookmark();
  }

  Future<void> checkBookmark() async {
    final result = await DatabaseHelper.instance
        .isBookmarked(food.id);

    if (!mounted) return;

    setState(() {
      isBookmarked = result;
      isLoading = false;
    });
  }

  Future<void> toggleBookmark() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {
      if (isBookmarked) {
        await DatabaseHelper.instance
            .removeBookmark(food.id);
      } else {
        await DatabaseHelper.instance
            .addBookmark(food);
      }

      if (!mounted) return;

      setState(() {
        isBookmarked = !isBookmarked;
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBookmarked
                ? 'Bookmark added successfully'
                : 'Bookmark removed successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Database error: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Details'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.fastfood,
              size: 100,
            ),

            const SizedBox(height: 20),

            Text(
              food.name,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Price: ₹${food.price.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 10),

            Text(
              'Description: ${food.description}',
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton.icon(
                onPressed: isLoading || isSaving
                    ? null
                    : toggleBookmark,

                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        isBookmarked
                            ? Icons.bookmark_remove
                            : Icons.bookmark_add,
                      ),

                label: Text(
                  isLoading
                      ? 'Checking...'
                      : isBookmarked
                          ? 'Remove Bookmark'
                          : 'Bookmark',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
