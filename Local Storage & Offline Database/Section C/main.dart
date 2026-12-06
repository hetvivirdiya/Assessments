import 'package:flutter/material.dart';

import 'food_item.dart';
import 'food_detail_screen.dart';
import 'saved_screen.dart';

void main() {
  runApp(const FoodBookmarksApp());
}

class FoodBookmarksApp extends StatelessWidget {
  const FoodBookmarksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Bookmarks',

      initialRoute: '/',

      routes: {
        '/': (context) => const HomeScreen(),
        '/details': (context) => const FoodDetailScreen(),
      },
    );
  }
}

// Six hardcoded food items.
const List<FoodItem> foodItems = [
  FoodItem(
    id: 1,
    name: 'Pizza',
    price: 199,
    description: 'Cheese pizza with fresh vegetables.',
  ),
  FoodItem(
    id: 2,
    name: 'Burger',
    price: 149,
    description: 'Veg burger with a crispy patty.',
  ),
  FoodItem(
    id: 3,
    name: 'Pasta',
    price: 179,
    description: 'Creamy white sauce pasta.',
  ),
  FoodItem(
    id: 4,
    name: 'Sandwich',
    price: 99,
    description: 'Grilled sandwich with vegetables.',
  ),
  FoodItem(
    id: 5,
    name: 'French Fries',
    price: 89,
    description: 'Crispy golden potato fries.',
  ),
  FoodItem(
    id: 6,
    name: 'Dosa',
    price: 120,
    description: 'South Indian dosa served with chutney.',
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final GlobalKey<SavedScreenState> savedScreenKey =
      GlobalKey<SavedScreenState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Bookmarks'),
      ),

      body: IndexedStack(
        index: selectedIndex,
        children: [
          const BrowseScreen(),
          SavedScreen(key: savedScreenKey),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,

        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });

          if (index == 1) {
            savedScreenKey.currentState?.loadBookmarks();
          }
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Browse',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}

class BrowseScreen extends StatelessWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: foodItems.length,

      itemBuilder: (context, index) {
        final food = foodItems[index];

        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.fastfood,
              size: 35,
            ),

            title: Text(food.name),

            subtitle: Text(
              '₹${food.price.toStringAsFixed(0)}',
            ),

            trailing: const Icon(
              Icons.arrow_forward_ios,
            ),

            onTap: () {
              Navigator.pushNamed(
                context,
                '/details',
                arguments: food,
              );
            },
          ),
        );
      },
    );
  }
}
