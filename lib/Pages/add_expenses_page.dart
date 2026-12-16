
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddExpensePage extends StatefulWidget {
  final String? expenseId;
  final Map<String, dynamic>? expenseData;
  final String? initialTitle;
  final String? initialCategory;

  const AddExpensePage({
    super.key,
    this.expenseId,
    this.expenseData,
    this.initialTitle,
    this.initialCategory,
  });

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  static const Color navy = Color(0xff29245B);
  static const Color purple = Color(0xff6254C8);

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String? selectedCategory;
  String selectedPayment = 'Cash';

  DateTime selectedDate = DateTime.now();

  bool isSaving = false;

  bool get isEditing => widget.expenseId != null;

  final List<String> categories = [
    'WiFi',
    'Water',
    'Electricity',
    'Grocery',
    'TV Recharge',
    'Milk Man',
    'Grains',
    'Gas Cylinder',
    'Mobile Recharge',
    'Cleaning',
    'Vegetables',
    'Medicine',
    'Fruits',
    'Snacks',
    'Maintenance',
    'Newspaper',
    'Laundry',
    'Parking',
    'Petrol',
    'Transport',
    'Fees',
    'Personal Care',
    'Home Repair',
    'Eating Out',
    'Shopping',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    if (isEditing && widget.expenseData != null) {
      final expense = widget.expenseData!;

      titleController.text = expense['title'] ?? '';
      amountController.text = (expense['amount'] ?? '').toString();

      selectedCategory = categories.contains(expense['category'])
          ? expense['category']
          : 'Other';

      selectedPayment = expense['paymentMethod'] ?? 'Cash';

      final date = expense['expenseDate'];

      if (date is Timestamp) {
        selectedDate = date.toDate();
      }
    } else {
      titleController.text = widget.initialTitle ?? '';

      selectedCategory = categories.contains(widget.initialCategory)
          ? widget.initialCategory
          : null;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> selectExpenseDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null && mounted) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  Future<void> saveExpense() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category.'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() {
      isSaving = true;
    });

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final groupId = userDoc.data()?['groupId'];

      if (groupId == null || groupId.toString().isEmpty) {
        throw Exception('You are not part of any family group.');
      }

      final amount = double.parse(amountController.text.trim());

      final expenseData = {
        'title': titleController.text.trim(),
        'amount': amount,
        'category': selectedCategory,
        'paymentMethod': selectedPayment,
        'expenseDate': Timestamp.fromDate(selectedDate),
      };

      final expensesCollection = FirebaseFirestore.instance
          .collection('groups')
          .doc(groupId)
          .collection('expenses');

      if (isEditing) {
        await expensesCollection.doc(widget.expenseId).update({
          ...expenseData,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await expensesCollection.add({
          ...expenseData,
          'addedBy': user.uid,
          'addedByEmail': user.email ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Expense updated successfully!'
                  : 'Expense added successfully!',
            ),
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save expense: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF3F3FA),
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Expense' : 'Add Expense',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: navy,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding =
            constraints.maxWidth < 400 ? 16.0 : 24.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(horizontalPadding),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Expense Information',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Expense Title',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: navy,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextFormField(
                          controller: titleController,
                          textCapitalization:
                          TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: 'Enter expense title',
                            prefixIcon: const Icon(
                              Icons.receipt_long,
                              color: purple,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter expense title';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Amount',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: navy,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextFormField(
                          controller: amountController,
                          keyboardType:
                          const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter amount',
                            prefixIcon: const Icon(
                              Icons.currency_rupee,
                              color: purple,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter amount';
                            }

                            final amount =
                            double.tryParse(value.trim());

                            if (amount == null || amount <= 0) {
                              return 'Enter a valid amount';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Category',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: navy,
                          ),
                        ),

                        const SizedBox(height: 8),

                        DropdownButtonFormField<String>(
                          initialValue: selectedCategory,
                          isExpanded: true,
                          decoration: InputDecoration(
                            hintText: 'Select category',
                            prefixIcon: const Icon(
                              Icons.category_outlined,
                              color: purple,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: categories.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedCategory = value;
                            });
                          },
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Expense Date',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: navy,
                          ),
                        ),

                        const SizedBox(height: 8),

                        InkWell(
                          onTap: selectExpenseDate,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(17),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month,
                                  color: purple,
                                ),

                                const SizedBox(width: 12),

                                Text(
                                  '${selectedDate.day.toString().padLeft(2, '0')}/'
                                      '${selectedDate.month.toString().padLeft(2, '0')}/'
                                      '${selectedDate.year}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: navy,
                                  ),
                                ),

                                const Spacer(),

                                const Icon(
                                  Icons.arrow_drop_down,
                                  color: purple,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Payment Method',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: navy,
                          ),
                        ),

                        const SizedBox(height: 8),

                        DropdownButtonFormField<String>(
                          initialValue: selectedPayment,
                          isExpanded: true,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.payment,
                              color: purple,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: ['Cash', 'Online'].map((payment) {
                            return DropdownMenuItem(
                              value: payment,
                              child: Text(payment),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                selectedPayment = value;
                              });
                            }
                          },
                        ),

                        const SizedBox(height: 35),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton.icon(
                            onPressed: isSaving ? null : saveExpense,
                            icon: isSaving
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(Icons.save),
                            label: Text(
                              isSaving
                                  ? 'Saving...'
                                  : isEditing
                                  ? 'Update Expense'
                                  : 'Save Expense',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: navy,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                              navy.withValues(alpha: 0.6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
