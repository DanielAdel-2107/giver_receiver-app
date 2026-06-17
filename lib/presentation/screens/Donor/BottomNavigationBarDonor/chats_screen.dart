import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giver_receiver/logic/cubit/chat/chat_cubit.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/presentation/screens/chats/chat_detail_screen.dart';
import 'package:giver_receiver/presentation/widgets/CustomHeader/custom_header.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatLastMessageTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final dateTime = DateTime.parse(dateStr).toLocal();
      final difference = DateTime.now().difference(dateTime);
      if (difference.inDays > 0) {
        return DateFormat('yyyy/MM/dd').format(dateTime);
      } else {
        return DateFormat('hh:mm a').format(dateTime);
      }
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final myId = supabase.auth.currentUser!.id;
    final primary = AppColors().primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      body: Column(
        children: [
          const CustomHeader(icon: Icons.chat, title: 'المحادثات'),
          const SizedBox(height: 15),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  // 🔹 حقل البحث
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: _searchController,
                            cursorColor: primary,
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value.trim().toLowerCase();
                              });
                            },
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.transparent,
                              hintText: 'ابحث في المحادثات...',
                              prefixIcon: Icon(Icons.search, color: primary),
                              border: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 🔹 قائمة المحادثات
                  Expanded(
                    child: StreamBuilder(
                      // We use a Stream to get live updates on the chat list!
                      stream: supabase
                          .from('chats')
                          .stream(primaryKey: ['id'])
                          .neq('id', '!')
                          .order('created_at', ascending: false),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'حدث خطأ أثناء تحميل المحادثات: ${snapshot.error}',
                              style: const TextStyle(fontFamily: 'Cairo'),
                            ),
                          );
                        }

                        final chatData = snapshot.data;
                        if (chatData == null || chatData.isEmpty) {
                          return _buildEmptyState(primary);
                        }

                        // We also need to fetch user details for each chat. Since StreamBuilder only streams rows,
                        // we can fetch the users inside a FutureBuilder or resolve them.
                        // Wait, to keep it simple and load names instantly, we can query users details dynamically or display a FutureBuilder.
                        // Let's resolve the users from a Future to match the original style:
                        return FutureBuilder<List<Map<String, dynamic>>>(
                          future: _resolveChatParticipants(chatData, myId),
                          builder: (context, futureSnapshot) {
                            if (!futureSnapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            final chatsList = futureSnapshot.data!;

                            // Filter by search query locally
                            final filteredChats = chatsList.where((chat) {
                              final name = (chat['recipient_name'] as String)
                                  .toLowerCase();
                              return name.contains(_searchQuery);
                            }).toList();

                            if (filteredChats.isEmpty) {
                              return Center(
                                child: Text(
                                  _searchQuery.isEmpty
                                      ? 'لا توجد محادثات'
                                      : 'لا توجد نتائج بحث مطابقة',
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            }

                            return ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: filteredChats.length,
                              itemBuilder: (context, index) {
                                final chatItem = filteredChats[index];
                                final chatId = chatItem['id'];
                                final recipientId = chatItem['recipient_id'];
                                final recipientName =
                                    chatItem['recipient_name'];
                                final recipientImage =
                                    chatItem['recipient_image'];
                                final messages =
                                    chatItem['messages'] as List<dynamic>? ??
                                    [];
                                final lastMessage = messages.isNotEmpty
                                    ? messages.last['message'] ?? ''
                                    : 'لا توجد رسائل بعد';
                                final lastMsgTime = messages.isNotEmpty
                                    ? _formatLastMessageTime(
                                        messages.last['created_at'],
                                      )
                                    : '';

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.03),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => BlocProvider(
                                            create: (_) => UserChatCubit(
                                              chatId: chatId,
                                              currentUserId: myId,
                                              otherUserId: recipientId,
                                            ),
                                            child: ChatDetailScreen(
                                              chatId: chatId,
                                              recipientName: recipientName,
                                              recipientImage: recipientImage,
                                            ),
                                          ),
                                        ),
                                      ).then((_) {
                                        setState(() {});
                                      });
                                    },
                                    title: Text(
                                      recipientName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        lastMessage,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[600],
                                          fontFamily: 'Cairo',
                                        ),
                                      ),
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          lastMsgTime,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Icon(
                                          Icons.arrow_back_ios_new_rounded,
                                          size: 14,
                                          color: Colors.grey[400],
                                        ),
                                      ],
                                    ),
                                    leading: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.grey[200],
                                        image: recipientImage != null
                                            ? DecorationImage(
                                                image: NetworkImage(
                                                  recipientImage,
                                                ),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                      ),
                                        child: recipientImage == null
                                          ? Icon(
                                              Icons.person,
                                              color: primary,
                                              size: 28,
                                            )
                                          : null,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(Color primaryColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 72,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'لا توجد محادثات نشطة حالياً',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _resolveChatParticipants(
    List<Map<String, dynamic>> rawChats,
    String myId,
  ) async {
    final List<Map<String, dynamic>> resolved = [];

    for (final chat in rawChats) {
      final String chatId = chat['id'] ?? '';
      final String userOneId = chat['user_one_id'] ?? '';
      final String userTwoId = chat['user_two_id'] ?? '';

      // Skip chats that don't involve this user
      if (userOneId != myId && userTwoId != myId) continue;

      final String otherUserId = userOneId == myId ? userTwoId : userOneId;

      // Query database for other user's info
      final otherUserRes = await supabase
          .from('users')
          .select('full_name, image')
          .eq('id', otherUserId)
          .maybeSingle();

      String otherName = 'المسؤول';
      String? otherImage;

      if (otherUserRes != null) {
        otherName = otherUserRes['full_name'] ?? otherName;
        otherImage = otherUserRes['image'];
      }

      resolved.add({
        'id': chatId,
        'recipient_id': otherUserId,
        'recipient_name': otherName,
        'recipient_image': otherImage,
        'messages': chat['messages'],
      });
    }

    return resolved;
  }
}
