import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/Donor/GetCurrentUserData/get_current_user_data.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/presentation/widgets/CustomHeader/custom_header.dart';

class AllRequestsOnMyItemsScreen extends StatefulWidget {
  const AllRequestsOnMyItemsScreen({super.key});

  @override
  State<AllRequestsOnMyItemsScreen> createState() => _AllRequestsOnMyItemsScreenState();
}

class _AllRequestsOnMyItemsScreenState extends State<AllRequestsOnMyItemsScreen> {
  final _data = CurrentUserData();
  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    _requests = await _data.getAllRequestsOnMyItems();
    setState(() => _isLoading = false);
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'approve': return 'مقبول';
      case 'reject': return 'مرفوض';
      case 'delivered': return 'تم التسليم';
      default: return 'قيد الانتظار';
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'approve': return Colors.green;
      case 'reject': return Colors.red;
      case 'delivered': return Colors.blue;
      default: return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            const CustomHeader(icon: Icons.volunteer_activism_outlined, title: 'الطلبات على تبرعاتي'),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _requests.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text('لا توجد طلبات', style: TextStyle(fontSize: 18, color: Colors.grey[500])),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _requests.length,
                            itemBuilder: (_, i) {
                              final req = _requests[i];
                              final item = req['item'] as Map<String, dynamic>?;
                              final requester = req['requester'] as Map<String, dynamic>?;
                              final itemTitle = item?['title'] ?? 'تبرع';
                              final images = item?['images'] as List? ?? [];
                              final imageUrl = images.isNotEmpty ? images.first as String? : null;
                              final status = req['status'] ?? 'pending';
                              final timeAgo = formatTime(req['created_at']);
                              final requesterName = requester?['full_name'] ?? 'مجهول';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (imageUrl != null)
                                      ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                        child: Image.network(imageUrl, height: 160, width: double.infinity, fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(height: 100, color: Colors.grey[200], child: const Icon(Icons.image_not_supported, color: Colors.grey)),
                                        ),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(itemTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                decoration: BoxDecoration(
                                                  color: _statusColor(status).withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(color: _statusColor(status)),
                                                ),
                                                child: Text(
                                                  _statusLabel(status),
                                                  style: TextStyle(color: _statusColor(status), fontWeight: FontWeight.bold, fontSize: 12),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(children: [
                                            Icon(Icons.person_outline, size: 14, color: Colors.grey[500]),
                                            const SizedBox(width: 4),
                                            Text(requesterName, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                                            const Spacer(),
                                            Text(timeAgo, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
                                          ]),
                                          if (req['reason'] != null && (req['reason'] as String).isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            Text(req['reason'], style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                                          ],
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
