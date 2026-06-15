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
        title: const Text('Lab 3 Layouts'),
        backgroundColor: Colors.amber, // Optional styling
      ),
      // CRITERION 5: body sets to whatever createLayout() returns
      body: SingleChildScrollView(
        child: createLayout(),
      ),
      // CRITERION 4: BottomNavigationBar with 5 icons and empty labels
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Ensures all 5 show up correctly
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ""),
        ],
      ),
    );
  }

  // CRITERION 5: Function called createLayout()
  Widget createLayout() {
    // CRITERION 1: 6 items in the Column
    // CRITERION 2: Column uses MainAxisAlignment.spaceBetween
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFoodItem(
          'https://images.pexels.com/photos/704971/pexels-photo-704971.jpeg',
          'Classic Beef Burger',
          'Delicious cheesy burger with fresh veggies',
        ),
        _buildFoodItem(
          'https://images.pexels.com/photos/106343/pexels-photo-106343.jpeg',
          'Pepperoni Pizza',
          'Freshly baked wood-fired pizza',
        ),
        _buildFoodItem(
          'https://images.pexels.com/photos/1211887/pexels-photo-1211887.jpeg',
          'Healthy Salad Bowl',
          'Mixed greens with organic dressing',
        ),
        _buildFoodItem(
          'https://images.pexels.com/photos/2097090/pexels-photo-2097090.jpeg',
          'Creamy Tomato Pasta',
          'Italian style penne with basil leaf',
        ),
        _buildFoodItem(
          'https://images.pexels.com/photos/376464/pexels-photo-376464.jpeg',
          'Fluffy Blueberry Pancakes',
          'Served with hot maple syrup',
        ),
        _buildFoodItem(
          'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg',
          'Gourmet Salmon Dish',
          'Pan-seared salmon with asparagus',
        ),
      ],
    );
  }

  // CRITERION 3: Helper function to build each repeating food item layout
  Widget _buildFoodItem(String imageUrl, String title, String description) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      oncritical: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stack allows putting the Heart Icon on top of the Image
          Stack(
            alignment: Alignment.topRight,
            children: [
              Image.network(
                imageUrl,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
              const Padding(
                padding: EdgeInsets.all(12.0),
                child: Icon(
                  Icons.favorite_border,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // String 1: Title
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          // String 2: Description
          Text(
            description,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}