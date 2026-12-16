
import 'package:flutter/material.dart';
import 'package:online_home_expenses/Pages/add_expenses_page.dart';
import 'package:online_home_expenses/Pages/profile_page.dart';

import 'home_page.dart';

class DisplayPage extends StatelessWidget {
  final String groupId;

  const DisplayPage({
    super.key,
    required this.groupId,
  });

  static const Color navy = Color(0xff29245B);

  @override
  Widget build(BuildContext context) {
    final quickActions = <Map<String, dynamic>>[
      {'title': 'WiFi', 'icon': Icons.wifi, 'color': Colors.purple},
      {'title': 'Water', 'icon': Icons.water_drop, 'color': Colors.blue},
      {'title': 'Electricity', 'icon': Icons.bolt, 'color': Colors.orange},
      {'title': 'Grocery', 'icon': Icons.shopping_cart, 'color': Colors.green},
      {'title': 'TV Recharge', 'icon': Icons.tv, 'color': Colors.deepPurple},
      {'title': 'Milk Man', 'icon': Icons.local_drink, 'color': Colors.lightBlue},
      {'title': 'Grains', 'icon': Icons.grain, 'color': Colors.brown},
      {'title': 'Gas Cylinder', 'icon': Icons.local_fire_department, 'color': Colors.red},
      {'title': 'Mobile Recharge', 'icon': Icons.phone_android, 'color': Colors.indigo},
      {'title': 'Cleaning', 'icon': Icons.cleaning_services, 'color': Colors.teal},
      {'title': 'Vegetables', 'icon': Icons.eco, 'color': Colors.green},
      {'title': 'Medicine', 'icon': Icons.medical_services, 'color': Colors.red},
      {'title': 'Fruits', 'icon': Icons.apple, 'color': Colors.deepOrange},
      {'title': 'Snacks', 'icon': Icons.fastfood, 'color': Colors.orange},
      {'title': 'Maintenance', 'icon': Icons.build, 'color': Colors.blueGrey},
      {'title': 'Newspaper', 'icon': Icons.newspaper, 'color': Colors.blueGrey},
      {'title': 'Laundry', 'icon': Icons.local_laundry_service, 'color': Colors.cyan},
      {'title': 'Parking', 'icon': Icons.local_parking, 'color': Colors.indigo},
      {'title': 'Petrol', 'icon': Icons.local_gas_station, 'color': Colors.deepOrange},
      {'title': 'Transport', 'icon': Icons.directions_bus, 'color': Colors.blue},
      {'title': 'Fees', 'icon': Icons.school, 'color': Colors.purple},
      {'title': 'Personal Care', 'icon': Icons.spa, 'color': Colors.pink},
      {'title': 'Home Repair', 'icon': Icons.home_repair_service, 'color': Colors.brown},
      {'title': 'Eating Out', 'icon': Icons.restaurant, 'color': Colors.deepOrange},
      {'title': 'Shopping', 'icon': Icons.shopping_bag, 'color': Colors.pink},
      {'title': 'Other', 'icon': Icons.more_horiz, 'color': Colors.grey},
    ];

    return Scaffold(
      backgroundColor: const Color(0xffF3F3FA),

      appBar: AppBar(
        title: const Text(
          'Home Expenses',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'My Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfilePage(),
                ),
              );
            },
          ),
        ],
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;

          final columns = screenWidth < 400
              ? 2
              : screenWidth < 650
              ? 3
              : screenWidth < 950
              ? 4
              : 5;

          final horizontalPadding = screenWidth < 400
              ? 12.0
              : screenWidth < 700
              ? 16.0
              : 24.0;

          final iconSize = screenWidth < 400 ? 20.0 : 24.0;
          final textSize = screenWidth < 400 ? 10.0 : 12.0;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1100,
              ),
              child: Padding(
                padding: EdgeInsets.all(horizontalPadding),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Home!',
                      style: TextStyle(
                        fontSize: screenWidth < 400 ? 21 : 24,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Manage your household expenses easily.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: screenWidth < 400 ? 12 : 14,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                  const AddExpensePage(),
                                ),
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.all(
                                screenWidth < 400 ? 10 : 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.blue.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.add_circle_outline,
                                    size: screenWidth < 400 ? 24 : 30,
                                    color: Colors.blue,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Add Expense',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: screenWidth < 400 ? 12 : 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      HomePage(groupId: groupId),
                                ),
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.all(
                                screenWidth < 400 ? 10 : 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.green.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.receipt_long,
                                    size: screenWidth < 400 ? 24 : 30,
                                    color: Colors.green,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'All Expenses',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: screenWidth < 400 ? 12 : 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: screenWidth < 400 ? 17 : 19,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Expanded(
                      child: GridView.builder(
                        itemCount: quickActions.length,
                        gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: screenWidth < 400 ? 1.65 : 1.7,
                        ),
                        itemBuilder: (context, index) {
                          final action = quickActions[index];
                          final title = action['title'] as String;
                          final icon = action['icon'] as IconData;
                          final color = action['color'] as Color;

                          return InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddExpensePage(
                                    initialTitle: title,
                                    initialCategory: title,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: color.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    icon,
                                    size: iconSize,
                                    color: color,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: textSize,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
