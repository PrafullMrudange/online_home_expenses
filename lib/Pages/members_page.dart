
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MembersPage extends StatelessWidget {
  final String groupId;

  const MembersPage({
    super.key,
    required this.groupId,
  });

  static const Color navy = Color(0xff29245B);
  static const Color purple = Color(0xff6254C8);

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      backgroundColor: const Color(0xffF3F3FA),

      appBar: AppBar(
        title: const Text(
          'Family Members',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: navy,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .snapshots(),

        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!userSnapshot.hasData ||
              !userSnapshot.data!.exists) {
            return const Center(
              child: Text('Unable to load your account.'),
            );
          }

          final userData = userSnapshot.data!.data()!;
          final isAdmin = userData['role'] == 'admin';

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('groups')
                .doc(groupId)
                .collection('members')
                .orderBy('joinedAt')
                .snapshots(),

            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text('Something went wrong.'),
                );
              }

              if (!snapshot.hasData ||
                  snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text('No members found.'),
                );
              }

              final members = snapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: members.length,

                itemBuilder: (context, index) {
                  final memberDoc = members[index];
                  final member = memberDoc.data();

                  final email = member['email'] ?? 'No email';
                  final role = member['role'] ?? 'member';
                  final uid = member['uid'] ?? memberDoc.id;

                  final memberIsAdmin = role == 'admin';
                  final isCurrentUser = uid == currentUser.uid;

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),

                      leading: CircleAvatar(
                        radius: 25,
                        backgroundColor: purple,
                        child: Icon(
                          memberIsAdmin
                              ? Icons.admin_panel_settings
                              : Icons.person,
                          color: Colors.white,
                        ),
                      ),

                      title: Text(
                        email.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Text(
                              memberIsAdmin ? 'Admin' : 'Member',
                              style: TextStyle(
                                color: memberIsAdmin
                                    ? purple
                                    : Colors.grey[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            if (isCurrentUser) ...[
                              const SizedBox(width: 8),
                              const Text(
                                '(You)',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      trailing: isAdmin &&
                          !isCurrentUser &&
                          !memberIsAdmin
                          ? IconButton(
                        icon: const Icon(
                          Icons.person_remove_outlined,
                          color: Colors.red,
                        ),

                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) {
                              return AlertDialog(
                                title: const Text(
                                  'Remove Member?',
                                ),
                                content: Text(
                                  'Are you sure you want to remove $email from this family group?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(
                                        dialogContext,
                                        false,
                                      );
                                    },
                                    child: const Text('Cancel'),
                                  ),

                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(
                                        dialogContext,
                                        true,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Remove'),
                                  ),
                                ],
                              );
                            },
                          );

                          if (confirm != true) return;

                          try {
                            final batch = FirebaseFirestore.instance
                                .batch();

                            final memberRef =
                            FirebaseFirestore.instance
                                .collection('groups')
                                .doc(groupId)
                                .collection('members')
                                .doc(uid.toString());

                            final userRef =
                            FirebaseFirestore.instance
                                .collection('users')
                                .doc(uid.toString());

                            batch.delete(memberRef);

                            batch.update(userRef, {
                              'groupId': null,
                              'role': null,
                            });

                            await batch.commit();

                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Member removed successfully!',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Unable to remove member: $e',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      )
                          : memberIsAdmin
                          ? const Icon(
                        Icons.verified,
                        color: purple,
                      )
                          : null,
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
