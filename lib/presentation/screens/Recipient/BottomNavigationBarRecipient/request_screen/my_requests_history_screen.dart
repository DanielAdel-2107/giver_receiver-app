import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/Recipient/request_screen_services.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/sized_config.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/presentation/widgets/app_dialog/app_dialog.dart';

class MyRequestsHistoryScreen extends StatefulWidget {
  const MyRequestsHistoryScreen({super.key});

  @override
  State<MyRequestsHistoryScreen> createState() =>
      _MyRequestsHistoryScreenState();
}

class _MyRequestsHistoryScreenState extends State<MyRequestsHistoryScreen> {
  final RequestServices _req = RequestServices();
  List<Map<String, dynamic>> myRequests = [];
  List<Map<String, dynamic>> filteredRequests = [];
  bool isLoading = true;
  String selectedStatus = 'All';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadRequests() async {
    setState(() => isLoading = true);
    myRequests = await _req.getMyRequests();
    filteredRequests = List.from(myRequests);
    setState(() => isLoading = false);
  }

  void filterRequests() {
    List<Map<String, dynamic>> temp = List.from(myRequests);
    if (selectedStatus != 'All') {
      temp = temp.where((r) => r['status'] == selectedStatus).toList();
    }
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      temp = temp.where((r) {
        final reason = (r['reason'] ?? '').toString().toLowerCase();
        return reason.contains(query);
      }).toList();
    }
    setState(() => filteredRequests = temp);
  }

  Future<void> deleteRequestById(String id) async {
    final result = await RequestServices().deleteRequest(id);
    if (result) {
      myRequests.removeWhere((r) => r['id'] == id);
      filteredRequests.removeWhere((r) => r['id'] == id);
      setState(() {});
      if (!mounted) return;
      showAppDialog(context, const AppDialogData(
        message: 'تم حذف الطلب بنجاح',
        type: AppDialogType.success,
      ));
    }
  }

  void confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete_forever_rounded,
                      color: Colors.red, size: 46),
                ),
                const SizedBox(height: 16),
                const Text(
                  'حذف الطلب',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'هل أنت متأكد من حذف هذا الطلب؟ لا يمكن التراجع.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600], fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.grey[200],
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('إلغاء',
                            style: TextStyle(
                                color: Colors.black87, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          deleteRequestById(id);
                        },
                        child: const Text('حذف',
                            style: TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'approve':
        return 'مقبول';
      case 'reject':
        return 'مرفوض';
      case 'delivered':
        return 'تم التسليم';
      default:
        return 'قيد الانتظار';
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approve':
        return Colors.green;
      case 'reject':
        return Colors.red;
      case 'delivered':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'approve':
        return Icons.check_circle_outline;
      case 'reject':
        return Icons.cancel_outlined;
      case 'delivered':
        return Icons.local_shipping_outlined;
      default:
        return Icons.hourglass_empty_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final primary = AppColors().primaryColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7F9),
        appBar: AppBar(
          backgroundColor: primary,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'طلباتي',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.filter_list_rounded, color: Colors.white),
              onSelected: (val) {
                selectedStatus = val;
                filterRequests();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'All', child: Text('الكل')),
                const PopupMenuItem(value: 'pending', child: Text('قيد الانتظار')),
                const PopupMenuItem(value: 'approve', child: Text('مقبول')),
                const PopupMenuItem(value: 'reject', child: Text('مرفوض')),
                const PopupMenuItem(value: 'delivered', child: Text('تم التسليم')),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            // Search bar
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: TextFormField(
                controller: _searchController,
                cursorColor: primary,
                onChanged: (_) => filterRequests(),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[100],
                  hintText: 'ابحث في طلباتك...',
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: primary),
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
              ),
            ),

            // Status chips
            Container(
              color: Colors.white,
              padding: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    'All', 'pending', 'approve', 'reject', 'delivered'
                  ].map((s) {
                    final isActive = selectedStatus == s;
                    final label = s == 'All'
                        ? 'الكل'
                        : _statusLabel(s);
                    return GestureDetector(
                      onTap: () {
                        selectedStatus = s;
                        filterRequests();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isActive ? primary : Colors.grey[100],
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isActive ? primary : Colors.grey[300]!,
                          ),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: isActive ? Colors.white : Colors.grey[700],
                            fontWeight: isActive
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // List
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredRequests.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.inbox_outlined,
                                  size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'لا توجد طلبات',
                                style: TextStyle(
                                    fontSize: 18, color: Colors.grey[500]),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'اطلب تبرعًا من صفحة الطلبات',
                                style: TextStyle(
                                    fontSize: 14, color: Colors.grey[400]),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: loadRequests,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            physics: const BouncingScrollPhysics(),
                            itemCount: filteredRequests.length,
                            itemBuilder: (context, index) {
                              final req = filteredRequests[index];
                              final itemData = req['user_items'] as Map<String, dynamic>?;
                              final itemTitle = itemData?['title'] ?? 'تبرع';
                              final itemImages = itemData?['images'] as List<dynamic>? ?? [];
                              final itemImageUrl = itemImages.isNotEmpty ? itemImages.first as String? : null;

                              final reason = req['reason'] ?? '';
                              final timeAgo = formatTime(req['created_at']);
                              final status = req['status'] ?? 'pending';
                              final statusColor = _statusColor(status);
                              final statusLabel = _statusLabel(status);

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Image section (always shows item image or volunteer_activism icon placeholder)
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                      child: Stack(
                                        children: [
                                          itemImageUrl != null
                                              ? Image.network(
                                                  itemImageUrl,
                                                  height: 180,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => Container(
                                                    height: 100,
                                                    color: Colors.grey[200],
                                                    child: const Icon(
                                                      Icons.image_not_supported,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                )
                                              : Container(
                                                  height: 120,
                                                  color: Colors.grey[100],
                                                  child: Center(
                                                    child: Icon(
                                                      Icons.volunteer_activism_outlined,
                                                      size: 40,
                                                      color: Colors.grey[400],
                                                    ),
                                                  ),
                                                ),
                                          Positioned(
                                            top: 10,
                                            left: 10,
                                            child: GestureDetector(
                                              onTap: () => confirmDelete(req['id']),
                                              child: Container(
                                                width: 38,
                                                height: 38,
                                                decoration: const BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black26,
                                                      blurRadius: 4,
                                                    )
                                                  ],
                                                ),
                                                child: const Icon(
                                                  Icons.delete_outline,
                                                  color: Colors.red,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Content
                                    Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            itemTitle,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Cairo',
                                              color: Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              // Status badge
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                decoration: BoxDecoration(
                                                  color: statusColor.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(color: statusColor, width: 1),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      _statusIcon(status),
                                                      color: statusColor,
                                                      size: 14,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      statusLabel,
                                                      style: TextStyle(
                                                        color: statusColor,
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 12,
                                                        fontFamily: 'Cairo',
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const Spacer(),
                                              // Time badge
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                decoration: BoxDecoration(
                                                  color: primary,
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  timeAgo,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    fontFamily: 'Cairo',
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          RichText(
                                            text: TextSpan(
                                              style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.black87,
                                                fontFamily: 'Cairo',
                                                height: 1.4,
                                              ),
                                              children: [
                                                const TextSpan(
                                                  text: 'سبب الطلب: ',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                                TextSpan(text: reason),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
