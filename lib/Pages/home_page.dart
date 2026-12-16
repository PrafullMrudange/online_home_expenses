
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:online_home_expenses/Pages/add_expenses_page.dart';

import 'profile_page.dart';

class HomePage extends StatefulWidget {
  final String groupId;

  const HomePage({
    super.key,
    required this.groupId,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color navy = Color(0xff29245B);
  static const Color purple = Color(0xff6254C8);
  static const Color background = Color(0xffF3F3FA);

  int? selectedYear;
  int? selectedMonth;

  String selectedPaymentFilter = 'All';

  final List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: navy,
        elevation: 0,
        title: const Text(
          'Home Expenses',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'My Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfilePage(),
                ),
              );
            },
            icon: const Icon(
              Icons.account_circle_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('groups')
            .doc(widget.groupId)
            .collection('expenses')
            .orderBy('expenseDate', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load expenses.',
                style: TextStyle(color: navy),
              ),
            );
          }

          final allExpenses = snapshot.data?.docs ?? [];

          final years = <int>{DateTime.now().year};

          for (final document in allExpenses) {
            final date = document.data()['expenseDate'];

            if (date is Timestamp) {
              years.add(date.toDate().year);
            }
          }

          final yearList = years.toList()
            ..sort((a, b) => b.compareTo(a));

          final expenses = allExpenses.where((document) {
            final dateValue = document.data()['expenseDate'];

            if (dateValue is! Timestamp) {
              return selectedYear == null && selectedMonth == null;
            }

            final date = dateValue.toDate();

            if (selectedYear != null &&
                date.year != selectedYear) {
              return false;
            }

            if (selectedMonth != null &&
                date.month != selectedMonth) {
              return false;
            }

            return true;
          }).toList();

          double total = 0;
          double cashTotal = 0;
          double onlineTotal = 0;

          for (final document in expenses) {
            final expense = document.data();

            final amount =
                (expense['amount'] as num?)?.toDouble() ?? 0;

            total += amount;

            if (expense['paymentMethod'] == 'Cash') {
              cashTotal += amount;
            } else if (expense['paymentMethod'] == 'Online') {
              onlineTotal += amount;
            }
          }

          final filteredExpenses = expenses.where((document) {
            final payment =
                document.data()['paymentMethod'] ?? 'Cash';

            if (selectedPaymentFilter == 'Cash') {
              return payment == 'Cash';
            }

            if (selectedPaymentFilter == 'Online') {
              return payment == 'Online';
            }

            return true;
          }).toList();

          return LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;

              final isSmall = screenWidth < 450;
              final isWide = screenWidth >= 750;

              final horizontalPadding = isSmall ? 12.0 : 20.0;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1100,
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(horizontalPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Family Dashboard',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          'Your family spending at a glance',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Year and Month Filters

                        if (isSmall)
                          Column(
                            children: [
                              DropdownButtonFormField<int?>(
                                initialValue: selectedYear,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: 'Year',
                                  prefixIcon: const Icon(
                                    Icons.calendar_today,
                                    color: purple,
                                    size: 20,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                items: [
                                  const DropdownMenuItem<int?>(
                                    value: null,
                                    child: Text('All Years'),
                                  ),
                                  ...yearList.map((year) {
                                    return DropdownMenuItem<int?>(
                                      value: year,
                                      child: Text(year.toString()),
                                    );
                                  }),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    selectedYear = value;
                                  });
                                },
                              ),

                              const SizedBox(height: 12),

                              DropdownButtonFormField<int?>(
                                initialValue: selectedMonth,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: 'Month',
                                  prefixIcon: const Icon(
                                    Icons.date_range,
                                    color: purple,
                                    size: 20,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                items: [
                                  const DropdownMenuItem<int?>(
                                    value: null,
                                    child: Text('All Months'),
                                  ),
                                  ...List.generate(12, (index) {
                                    return DropdownMenuItem<int?>(
                                      value: index + 1,
                                      child: Text(months[index]),
                                    );
                                  }),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    selectedMonth = value;
                                  });
                                },
                              ),
                            ],
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<int?>(
                                  initialValue: selectedYear,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Year',
                                    prefixIcon: const Icon(
                                      Icons.calendar_today,
                                      color: purple,
                                      size: 20,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  items: [
                                    const DropdownMenuItem<int?>(
                                      value: null,
                                      child: Text('All Years'),
                                    ),
                                    ...yearList.map((year) {
                                      return DropdownMenuItem<int?>(
                                        value: year,
                                        child: Text(year.toString()),
                                      );
                                    }),
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      selectedYear = value;
                                    });
                                  },
                                ),
                              ),

                              const SizedBox(width: 15),

                              Expanded(
                                child: DropdownButtonFormField<int?>(
                                  initialValue: selectedMonth,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Month',
                                    prefixIcon: const Icon(
                                      Icons.date_range,
                                      color: purple,
                                      size: 20,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  items: [
                                    const DropdownMenuItem<int?>(
                                      value: null,
                                      child: Text('All Months'),
                                    ),
                                    ...List.generate(12, (index) {
                                      return DropdownMenuItem<int?>(
                                        value: index + 1,
                                        child: Text(months[index]),
                                      );
                                    }),
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      selectedMonth = value;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),

                        const SizedBox(height: 20),

                        // Total Expenses Card

                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(isSmall ? 18 : 24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [navy, purple],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Wrap(
                                crossAxisAlignment:
                                WrapCrossAlignment.center,
                                spacing: 10,
                                children: [
                                  Icon(
                                    Icons.account_balance_wallet_outlined,
                                    color: Colors.white70,
                                    size: 22,
                                  ),
                                  Text(
                                    'Total Family Expenses',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 15),

                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '₹${total.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isSmall ? 29 : 34,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text(
                                '${expenses.length} '
                                    '${expenses.length == 1 ? 'expense' : 'expenses'} recorded',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Cash and Online Cards

                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.all(
                                  isSmall ? 12 : 18,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                  BorderRadius.circular(18),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    const Wrap(
                                      crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                      spacing: 7,
                                      children: [
                                        Icon(
                                          Icons.payments_outlined,
                                          color: Colors.green,
                                          size: 22,
                                        ),
                                        Text(
                                          'Cash',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '₹${cashTotal.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: navy,
                                          fontSize: isSmall ? 16 : 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Container(
                                padding: EdgeInsets.all(
                                  isSmall ? 12 : 18,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                  BorderRadius.circular(18),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    const Wrap(
                                      crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                      spacing: 7,
                                      children: [
                                        Icon(
                                          Icons.account_balance_outlined,
                                          color: purple,
                                          size: 22,
                                        ),
                                        Text(
                                          'Online',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '₹${onlineTotal.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: navy,
                                          fontSize: isSmall ? 16 : 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // Expense List Heading

                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 5,
                          children: [
                            const Text(
                              'Family Expenses',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                            Text(
                              '${filteredExpenses.length} records',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Payment Filters

                        Row(
                          children: ['All', 'Cash', 'Online'].map((filter) {
                            final isSelected =
                                selectedPaymentFilter == filter;

                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedPaymentFilter = filter;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? purple
                                        : Colors.white,
                                    borderRadius:
                                    BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      filter,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : navy,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 14),

                        // Empty State

                        if (filteredExpenses.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 35,
                              horizontal: 20,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 55,
                                  color: purple,
                                ),

                                const SizedBox(height: 12),

                                const Text(
                                  'No Expenses Found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: navy,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  selectedPaymentFilter != 'All'
                                      ? 'No $selectedPaymentFilter expenses found.'
                                      : selectedYear != null ||
                                      selectedMonth != null
                                      ? 'Try changing the selected month or year.'
                                      : 'Add your first family expense.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Expense List

                        ...filteredExpenses.map((document) {
                          final expense = document.data();

                          final title =
                              expense['title'] ?? 'Untitled';
                          final category =
                              expense['category'] ?? 'Other';
                          final payment =
                              expense['paymentMethod'] ?? 'Cash';
                          final addedBy =
                              expense['addedByEmail'] ?? '';

                          final amount =
                              (expense['amount'] as num?)?.toDouble() ?? 0;

                          final expenseDate =
                          (expense['expenseDate'] as Timestamp?)
                              ?.toDate();

                          final dateText = expenseDate == null
                              ? 'Date unavailable'
                              : '${expenseDate.day.toString().padLeft(2, '0')}/'
                              '${expenseDate.month.toString().padLeft(2, '0')}/'
                              '${expenseDate.year}';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: EdgeInsets.all(isSmall ? 11 : 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  height: isSmall ? 42 : 48,
                                  width: isSmall ? 42 : 48,
                                  decoration: BoxDecoration(
                                    color: purple.withValues(alpha: 0.10),
                                    borderRadius:
                                    BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    payment == 'Cash'
                                        ? Icons.payments_outlined
                                        : Icons.account_balance_outlined,
                                    color: purple,
                                    size: isSmall ? 22 : 25,
                                  ),
                                ),

                                SizedBox(width: isSmall ? 9 : 13),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title.toString(),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: navy,
                                          fontSize: isSmall ? 14 : 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 5),

                                      Text(
                                        '$category • $payment',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      Text(
                                        addedBy.toString(),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),

                                      const SizedBox(height: 3),

                                      Text(
                                        dateText,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 5),

                                SizedBox(
                                  width: isSmall ? 90 : 125,
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.end,
                                    children: [
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          '₹${amount.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            color: navy,
                                            fontSize: isSmall ? 13 : 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),

                                      PopupMenuButton<String>(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(
                                          Icons.more_vert,
                                          color: navy,
                                        ),
                                        onSelected: (value) async {
                                          if (value == 'edit') {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    AddExpensePage(
                                                      expenseId: document.id,
                                                      expenseData: expense,
                                                    ),
                                              ),
                                            );
                                          }

                                          if (value == 'delete') {
                                            final confirm =
                                            await showDialog<bool>(
                                              context: context,
                                              builder: (context) {
                                                return AlertDialog(
                                                  title: const Text(
                                                    'Delete Expense?',
                                                  ),
                                                  content: Text(
                                                    'Are you sure you want to delete "$title"?',
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () {
                                                        Navigator.pop(
                                                          context,
                                                          false,
                                                        );
                                                      },
                                                      child: const Text(
                                                        'Cancel',
                                                      ),
                                                    ),
                                                    TextButton(
                                                      onPressed: () {
                                                        Navigator.pop(
                                                          context,
                                                          true,
                                                        );
                                                      },
                                                      child: const Text(
                                                        'Delete',
                                                        style: TextStyle(
                                                          color: Colors.red,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              },
                                            );

                                            if (confirm == true) {
                                              try {
                                                await FirebaseFirestore
                                                    .instance
                                                    .collection('groups')
                                                    .doc(widget.groupId)
                                                    .collection('expenses')
                                                    .doc(document.id)
                                                    .delete();

                                                if (context.mounted) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Expense deleted successfully!',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              } catch (e) {
                                                if (context.mounted) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Unable to delete expense.',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              }
                                            }
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem<String>(
                                            value: 'edit',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.edit_outlined,
                                                  color: purple,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 10),
                                                Text('Edit'),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem<String>(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.delete_outline,
                                                  color: Colors.red,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 10),
                                                Text('Delete'),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddExpensePage(),
            ),
          );
        },
        backgroundColor: purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Expense',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
