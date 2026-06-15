import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const Lab3Screen(),
    );
  }
}

class Lab3Screen extends StatelessWidget {
  const Lab3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorite Recipes',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.grey[100],

      // CRITERION 5: Body is a SingleChildScrollView wrapping createLayout()
      body: SingleChildScrollView(
        child: createLayout(),
      ),

      // CRITERION 4: BottomNavigationBar with 5 icons and empty string labels
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.amber[800],
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: ""),
        ],
      ),
    );
  }

  // CRITERION 5: Function called createLayout() that returns the main layout widget
  Widget createLayout() {
    // CRITERION 1 & 2: Main Column containing the items, using SpaceBetween
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Items 1 and 2 side-by-side
          Row(
            children: [
              Expanded(
                child: _buildFoodItem(
                  'https://images.pexels.com/photos/704971/pexels-photo-704971.jpeg',
                  'Veggie Stir-fry',
                  'Colorful, crisp, vibrant',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildFoodItem(
                  'https://images.pexels.com/photos/106343/pexels-photo-106343.jpeg',
                  'Caesar Salad',
                  'Crisp, creamy, tangy',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Row 2: Items 3 and 4 side-by-side
          Row(
            children: [
              Expanded(
                child: _buildFoodItem(
                  'https://images.pexels.com/photos/1211887/pexels-photo-1211887.jpeg',
                  'Sushi Rolls',
                  'Fresh, delicate, flavorful',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildFoodItem(
                  'https://images.pexels.com/photos/2097090/pexels-photo-2097090.jpeg',
                  'Chocolate Brownie',
                  'Rich, fudgy, sweet',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Row 3: Items 5 and 6 side-by-side
          Row(
            children: [
              Expanded(
                child: _buildFoodItem(
                  'https://images.pexels.com/photos/376464/pexels-photo-376464.jpeg',
                  'Grilled Salmon',
                  'Juicy, smoky, healthy',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildFoodItem(
                  'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg',
                  'Beef Tacos',
                  'Spicy, crunchy, tasty',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // CRITERION 3: Reusable helper function to build each individual food card item
  Widget _buildFoodItem(String imageUrl, String title, String description) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stack places the Heart icon cleanly on top right of the Image
            Stack(
              alignment: Alignment.topRight,
              children: [
                Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: 140,
                  fit: BoxFit.cover,
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(6.0),
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text String 1: Title
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Text String 2: Subtitle description
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}