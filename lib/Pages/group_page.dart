
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GroupPage extends StatefulWidget {
  const GroupPage({super.key});

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> {
  final TextEditingController groupNameController =
  TextEditingController();

  final TextEditingController groupCodeController =
  TextEditingController();

  bool isCreating = false;
  bool isJoining = false;

  final Color navy = const Color(0xff29245B);
  final Color purple = const Color(0xff6254C8);

  @override
  void dispose() {
    groupNameController.dispose();
    groupCodeController.dispose();
    super.dispose();
  }

  String generateGroupCode() {
    const characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();

    return List.generate(
      8,
          (index) => characters[random.nextInt(characters.length)],
    ).join();
  }

  Future<void> createGroup() async {
    final groupName = groupNameController.text.trim();

    if (groupName.isEmpty) {
      showMessage('Please enter a group name.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => isCreating = true);

    try {
      final db = FirebaseFirestore.instance;
      final userRef = db.collection('users').doc(user.uid);

      bool created = false;

      for (int attempt = 0; attempt < 10; attempt++) {
        final code = generateGroupCode();
        final groupRef = db.collection('groups').doc(code);
        final memberRef = groupRef.collection('members').doc(user.uid);

        try {
          await db.runTransaction((transaction) async {
            final groupSnapshot = await transaction.get(groupRef);

            if (groupSnapshot.exists) {
              throw Exception('CODE_EXISTS');
            }

            final userSnapshot = await transaction.get(userRef);
            final existingGroupId =
            userSnapshot.data()?['groupId'];

            if (existingGroupId != null &&
                existingGroupId.toString().isNotEmpty) {
              throw Exception('ALREADY_IN_GROUP');
            }

            transaction.set(groupRef, {
              'name': groupName,
              'code': code,
              'createdBy': user.uid,
              'createdAt': FieldValue.serverTimestamp(),
            });

            transaction.set(
              userRef,
              {
                'uid': user.uid,
                'email': user.email,
                'groupId': code,
                'role': 'admin',
              },
              SetOptions(merge: true),
            );

            transaction.set(memberRef, {
              'uid': user.uid,
              'email': user.email,
              'role': 'admin',
              'joinedAt': FieldValue.serverTimestamp(),
            });
          });

          created = true;
          break;
        } catch (e) {
          if (e.toString().contains('CODE_EXISTS')) {
            continue;
          }
          rethrow;
        }
      }

      if (!created) {
        throw Exception('Could not generate a unique group code.');
      }

      showMessage('Family group created successfully!');
    } catch (e) {
      if (e.toString().contains('ALREADY_IN_GROUP')) {
        showMessage('You are already in a family group.');
      } else {
        showMessage('Error creating group: $e');
      }
    } finally {
      if (mounted) {
        setState(() => isCreating = false);
      }
    }
  }

  Future<void> joinGroup() async {
    final code = groupCodeController.text.trim().toUpperCase();

    if (code.isEmpty) {
      showMessage('Please enter the group code.');
      return;
    }

    if (code.length != 8) {
      showMessage('Please enter a valid 8-character code.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => isJoining = true);

    try {
      final db = FirebaseFirestore.instance;

      final userRef = db.collection('users').doc(user.uid);
      final groupRef = db.collection('groups').doc(code);
      final memberRef = groupRef.collection('members').doc(user.uid);

      await db.runTransaction((transaction) async {
        final groupSnapshot = await transaction.get(groupRef);
        final userSnapshot = await transaction.get(userRef);

        if (!groupSnapshot.exists) {
          throw Exception('GROUP_NOT_FOUND');
        }

        final existingGroupId =
        userSnapshot.data()?['groupId'];

        if (existingGroupId != null &&
            existingGroupId.toString().isNotEmpty) {
          throw Exception('ALREADY_IN_GROUP');
        }

        transaction.set(
          userRef,
          {
            'uid': user.uid,
            'email': user.email,
            'groupId': code,
            'role': 'member',
          },
          SetOptions(merge: true),
        );

        transaction.set(memberRef, {
          'uid': user.uid,
          'email': user.email,
          'role': 'member',
          'joinedAt': FieldValue.serverTimestamp(),
        });
      });

      showMessage('You joined the family group successfully!');
    } catch (e) {
      if (e.toString().contains('GROUP_NOT_FOUND')) {
        showMessage('Group code not found. Please check the code.');
      } else if (e.toString().contains('ALREADY_IN_GROUP')) {
        showMessage('You are already in a family group.');
      } else {
        showMessage('Error joining group: $e');
      }
    } finally {
      if (mounted) {
        setState(() => isJoining = false);
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void showCreateGroupDialog() {
    groupNameController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Family Group'),
          content: SizedBox(
            width: 400,
            child: TextField(
              controller: groupNameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Enter family group name',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isCreating
                  ? null
                  : () async {
                Navigator.pop(dialogContext);
                await createGroup();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void showJoinGroupDialog() {
    groupCodeController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Join Family Group'),
          content: SizedBox(
            width: 400,
            child: TextField(
              controller: groupCodeController,
              maxLength: 8,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'Enter 8-character group code',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isJoining
                  ? null
                  : () async {
                Navigator.pop(dialogContext);
                await joinGroup();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Join'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF3F3FA),
      appBar: AppBar(
        title: const Text(
          'Family Expenses',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: navy,
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 700;
            final horizontalPadding =
            constraints.maxWidth < 400 ? 18.0 : 28.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(horizontalPadding),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 950),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: isWide ? 35 : 20),

                      Text(
                        'Welcome!',
                        style: TextStyle(
                          fontSize: constraints.maxWidth < 400 ? 25 : 28,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Manage your family expenses together.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey,
                        ),
                      ),

                      SizedBox(height: isWide ? 40 : 30),

                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: isCreating || isJoining
                                    ? null
                                    : showCreateGroupDialog,
                                child: Container(
                                  padding: const EdgeInsets.all(22),
                                  decoration: BoxDecoration(
                                    color: purple,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.add_circle_outline,
                                        size: 45,
                                        color: Colors.white,
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        'Create Family Group',
                                        style: TextStyle(
                                          fontSize: 21,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Create a new group and invite your family members.',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 20),

                            Expanded(
                              child: GestureDetector(
                                onTap: isCreating || isJoining
                                    ? null
                                    : showJoinGroupDialog,
                                child: Container(
                                  padding: const EdgeInsets.all(22),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: purple,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.group_add_outlined,
                                        size: 45,
                                        color: Color(0xff6254C8),
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        'Join Family Group',
                                        style: TextStyle(
                                          fontSize: 21,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xff29245B),
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Enter a family group code to join an existing group.',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      else ...[
                        GestureDetector(
                          onTap: isCreating || isJoining
                              ? null
                              : showCreateGroupDialog,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: purple,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.add_circle_outline,
                                  size: 45,
                                  color: Colors.white,
                                ),
                                SizedBox(height: 20),
                                Text(
                                  'Create Family Group',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Create a new group and invite your family members.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        GestureDetector(
                          onTap: isCreating || isJoining
                              ? null
                              : showJoinGroupDialog,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: purple,
                                width: 1.5,
                              ),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.group_add_outlined,
                                  size: 45,
                                  color: Color(0xff6254C8),
                                ),
                                SizedBox(height: 20),
                                Text(
                                  'Join Family Group',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff29245B),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Enter a family group code to join an existing group.',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      if (isCreating || isJoining) ...[
                        const SizedBox(height: 25),
                        const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ],

                      const SizedBox(height: 20),
                    ],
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
