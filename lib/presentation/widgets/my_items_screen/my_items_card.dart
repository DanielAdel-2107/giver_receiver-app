import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giver_receiver/logic/cubit/chat/chat_cubit.dart';
import 'package:giver_receiver/logic/services/Donor/GetCurrentUserData/get_current_user_data.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/Donor/my_items_services/my_items_servises/my_items_services.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/presentation/screens/Donor/BottomNavigationBarDonor/my_items_screen/edit_my_items_screen.dart';
import 'package:giver_receiver/presentation/screens/chats/chat_detail_screen.dart';
import 'package:giver_receiver/presentation/widgets/my_items_screen/save_button_widget_my_items.dart';
import 'package:giver_receiver/presentation/widgets/app_dialog/app_dialog.dart';

class MyItemsCard extends StatefulWidget {
  final VoidCallback onRefresh;
  final String itemId;
  final String title;
  final String description;
  final List<String> images;
  final bool isAvailable;
  final String timeAgo;
  final String status;
  final Color statusColor;
  final String currentUserId;
  final String? otherUserId;
  final String? otherName;
  final String? otherImage;
  final String? requestId;
  final int? requestsCount;

  const MyItemsCard({
    super.key,
    required this.onRefresh,
    required this.itemId,
    required this.title,
    required this.description,
    required this.images,
    required this.isAvailable,
    required this.timeAgo,
    required this.status,
    required this.statusColor,
    required this.currentUserId,
    required this.otherUserId,
    required this.otherName,
    required this.otherImage,
    required this.requestId,
    required this.requestsCount,
  });

  @override
  State<MyItemsCard> createState() => _MyItemsCardState();
}

class _MyItemsCardState extends State<MyItemsCard> {
  int currentPage = 0;
  bool isDisEnable = true;

  @override
  void initState() {
    super.initState();
    pageControllerImagesMyItems = PageController();
    isDisEnable = widget.isAvailable;
  }

  ////////////////////////////////////////////////////////////////////////
  // String generateChatId(String userA, String userB) {
  //   final ids = [userA, userB]..sort();
  //   return "${ids[0]}_${ids[1]}";
  // }
  String generateChatId({
    required String userA,
    required String userB,
    required String requestId,
    required String chatType, // admin | donor
  }) {
    final ids = [userA, userB]..sort();
    return "${chatType}_${requestId}_${ids[0]}_${ids[1]}";
  }

  ///////////////////////////////////////////////////////////////////////////////
  void openDonorRecipientChat({
    required BuildContext context,
    required String currentUserId, // موهوب
    required String otherUserId, // واهب
    required String otherName,
    required String otherImage,
    required String requestId,
  }) {
    // final chatId = generateChatId(currentUserId, otherUserId);
    final chatId = generateChatId(
      userA: currentUserId,
      userB: otherUserId,
      requestId: requestId,
      chatType: 'donor',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => UserChatCubit(
            chatId: chatId,
            currentUserId: currentUserId,
            otherUserId: otherUserId,
          )..loadChat(),
          child: ChatDetailScreen(
            chatId: chatId,
            recipientName: otherName,
            recipientImage: otherImage,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(right: 15, left: 15, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ------------------------- الهيدر (اسم المستخدم + الوقت + الصورة) -------------------------
          FutureBuilder(
            future: CurrentUserData()
                .getCurrentUserData(), // استدعاء بيانات المستخدم
            builder: (context, snapshot) {
              return Container(
                height: 40,
                //padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.bottomCenter,

                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // ---------------------- العنوان ----------------------
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ---------------------- الوقت (trailing) ----------------------
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors().primaryColor,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text(
                        widget.timeAgo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // ------------------------- الوصف -------------------------
          Text(
            widget.description,
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),

          const SizedBox(height: 15),

          // ------------------------- صور المنتج (السلايدر) -------------------------
          if (widget.images.isNotEmpty)
            SizedBox(
              height: 220,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  // ----------------- صور العنصر -----------------
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: PageView.builder(
                      controller: pageControllerImagesMyItems,
                      itemCount: widget.images.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentPage = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return Image.network(
                          widget.images[index],
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        );
                      },
                    ),
                  ),

                  // ----------------- طبقة التعتيم السوداء -----------------
                  IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(
                          0.35,
                        ), // ← التعتيم (غيّر النسبة)
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),

                  // ----------------- رقم في الأعلى جهة اليسار -----------------
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 1.5),
                        shape: BoxShape.circle,
                        color: AppColors().primaryColor,
                      ),
                      child: Center(
                        child: Text(
                          "${widget.requestsCount}", // ← حط الرقم اللي بدك ياه
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ----------------- المؤشر (dots) -----------------
                  if (widget.images.length > 1)
                    Positioned(
                      bottom: 10,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          widget.images.length,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: currentPage == index ? 12 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: currentPage == index
                                  ? Colors.white
                                  : Colors.white54,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            )
          else
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.grey[300],
              ),
              child: const Icon(Icons.image, size: 40, color: Colors.grey),
            ),

          const SizedBox(height: 18),

          // ------------------------- الحالة -------------------------
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: widget.isAvailable ? Colors.green : Colors.red,
                    width: 1.2,
                  ),
                  color: widget.isAvailable
                      ? Colors.green[100]
                      : Colors.red[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.isAvailable ? 'متاح' : 'غير متاح',
                  style: TextStyle(
                    color: widget.isAvailable ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: widget.statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: widget.statusColor, width: 1.2),
                ),
                child: Text(
                  widget.status,
                  style: TextStyle(
                    color: widget.statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // Row(
              //   children: [
              //     Text(
              //       isDisEnable ? "Enable" : 'Disable',
              //       style: const TextStyle(
              //         fontWeight: FontWeight.bold,
              //         fontSize: 16,
              //       ),
              //     ),
              //     SizedBox(width: 5),
              //     Switch(
              //       value: isDisEnable,
              //       activeColor: AppColors().primaryColor,
              //       onChanged: (v) {
              //         setState(() {
              //           isDisEnable = v;
              //         });
              //       },
              //     ),
              //   ],
              // ),
            ],
          ),

          SizedBox(height: 18),

          // ------------------------- الأزرار السفلية -------------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: SaveButtonWidgetMyItems(
                  icon: Icons.edit,
                  title: 'تعديل',
                  ontap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditItemsScreen(
                          itemId: widget.itemId,
                          onItemUpdated: () {},
                        ),
                      ),
                    );

                    if (result == true) {
                      widget.onRefresh();
                    }
                  },
                ),
              ),
              SizedBox(width: 10),

              Expanded(
                child: SaveButtonWidgetMyItems(
                  icon: Icons.delete,
                  title: 'حذف',
                  ontap: () async {
                    final confirm = await showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Container(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ---------------- Icon ----------------
                              Container(
                                padding: EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.delete_forever,
                                  color: Colors.red,
                                  size: 48,
                                ),
                              ),

                              SizedBox(height: 18),

                              // ---------------- Title ----------------
                              Text(
                                'حذف التبرع',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              SizedBox(height: 10),

                              // ---------------- Content ----------------
                              Text(
                                'هل أنت متأكد من حذف هذا التبرع؟ لا يمكن التراجع عن هذا الإجراء.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),

                              SizedBox(height: 25),

                              // ---------------- Buttons ----------------
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        backgroundColor: Colors.grey[200],
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: Text(
                                        'إلغاء',
                                        style: TextStyle(
                                          color: Colors.black87,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        backgroundColor: Colors.red,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: Text(
                                        'حذف',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );

                    if (confirm != true) return;

                    final deleted = await MyItemsServices().deleteItem(
                      widget.itemId,
                    );

                    if (deleted) {
                      widget.onRefresh(); // تحديث القائمة
                      showAppDialog(context, const AppDialogData(
                        message: 'تم حذف التبرع بنجاح',
                        type: AppDialogType.success,
                      ));
                    } else {
                      showAppDialog(context, const AppDialogData(
                        message: 'حدث خطأ أثناء حذف التبرع',
                        type: AppDialogType.error,
                      ));
                    }
                  },
                ),
              ),
            ],
          ),
          // widget.status == 'approve'
          //     ? Padding(
          //         padding: const EdgeInsets.only(top: 10),
          //         child: Row(
          //           children: [
          //             Expanded(
          //               child: SaveButtonWidgetMyItems(
          //                 icon: Icons.chat_bubble,
          //                 title: 'Open Chat Session',
          //                 ontap: () async {
          //                   openDonorRecipientChat(
          //                     context: context,
          //                     currentUserId: widget.currentUserId,
          //                     otherUserId: widget.otherUserId,
          //                     otherName: widget.otherName,
          //                     otherImage: widget.otherImage,
          //                     requestId: widget.requestId,
          //                   );
          //                 },
          //               ),
          //             ),
          //           ],
          //         ),
          //       )
          //     : SizedBox.shrink(),
          widget.otherUserId != null &&
                  widget.otherName != null &&
                  widget.otherImage != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: SaveButtonWidgetMyItems(
                          icon: Icons.chat_bubble,
                          title: 'فتح المحادثة',
                          ontap: () async {
                            openDonorRecipientChat(
                              context: context,
                              currentUserId: widget.currentUserId,
                              otherUserId: widget.otherUserId!, // ✅ مضمون
                              otherName: widget.otherName!,
                              otherImage: widget.otherImage!,
                              requestId: widget.requestId!,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
