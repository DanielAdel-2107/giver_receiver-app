import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/Donor/items_services/items_services.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/sized_config.dart';
import 'package:giver_receiver/presentation/screens/Recipient/BottomNavigationBarRecipient/request_screen/my_requests_history_screen.dart';
import 'package:giver_receiver/presentation/widgets/Recipient/items_screen/order_button_bottom_sheet.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  final ItemsServices _service = ItemsServices();
  bool _isLoading = true;
  String _selectedCategory = 'الكل';
  String _selectedCategoryId = '';
  List<Map<String, dynamic>> _categories = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await _service.loadCategories();
    await _service.loadItems();
    _categories = [
      {'name': 'الكل', 'id': ''},
      ..._service.categoriesList,
    ];
    setState(() => _isLoading = false);
  }

  void _applyCategory(String name, String id) {
    setState(() {
      _selectedCategory = name;
      _selectedCategoryId = id;
      if (name == 'الكل') {
        _service.filteredItems = List.from(_service.allItems);
      } else {
        _service.applyFilters(categoryId: id);
      }
      if (_searchController.text.isNotEmpty) {
        _service.searchItems(_searchController.text);
      }
    });
  }

  void _applySearch(String query) {
    if (query.isEmpty) {
      if (_selectedCategory == 'الكل') {
        _service.filteredItems = List.from(_service.allItems);
      } else {
        _service.applyFilters(categoryId: _selectedCategoryId);
      }
    } else {
      _service.searchItems(query);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final primary = AppColors().primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      body: Column(
        children: [
          _buildHeader(primary),
          _buildCategoryChips(primary),
          _buildSearchBar(primary),
          Expanded(child: _buildGrid(primary)),
        ],
      ),
    );
  }

  // ─────────────────────── Header ───────────────────────
  Widget _buildHeader(Color primary) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        bottom: 20,
        right: 20,
        left: 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, primary.withOpacity(0.75)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اختر ما تحتاجه',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: SizeConfig.width * 0.056,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'هنا هتلقي التبرعات المتاحة',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: SizeConfig.width * 0.034,
                  ),
                ),
              ],
            ),
            // My Requests history button
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyRequestsHistoryScreen(),
                ),
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white30, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.history_rounded,
                        color: Colors.white, size: 18),
                    const SizedBox(width: 5),
                    Text(
                      'طلباتي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: SizeConfig.width * 0.032,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────── Category chips ───────────────────────
  Widget _buildCategoryChips(Color primary) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: _categories.map((cat) {
              final name = cat['name'] as String;
              final id = (cat['id'] ?? '') as String;
              final isActive = _selectedCategory == name;
              return GestureDetector(
                onTap: () => _applyCategory(name, id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive ? primary : Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isActive ? primary : Colors.grey[300]!,
                    ),
                  ),
                  child: Text(
                    name,
                    style: TextStyle(
                      color:
                          isActive ? Colors.white : Colors.grey[700],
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
    );
  }

  // ─────────────────────── Search bar ───────────────────────
  Widget _buildSearchBar(Color primary) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: TextFormField(
          controller: _searchController,
          cursorColor: primary,
          onChanged: _applySearch,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[100],
            hintText: 'ابحث عن احتياجاتك...',
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: Icon(Icons.search_rounded, color: primary),
            border: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.circular(30),
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          ),
        ),
      ),
    );
  }

  // ─────────────────────── Grid ───────────────────────
  Widget _buildGrid(Color primary) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: primary),
      );
    }

    if (_service.filteredItems.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadData,
        color: primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.2),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد تبرعات متاحة حالياً',
                    style: TextStyle(
                        fontSize: 17, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'حاول تغيير الفئة أو كلمة البحث',
                    style: TextStyle(
                        fontSize: 13, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: primary,
      child: GridView.builder(
        padding: const EdgeInsets.all(14),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.53,
        ),
        itemCount: _service.filteredItems.length,
        itemBuilder: (context, index) {
          final item = _service.filteredItems[index];
          return _buildItemCard(item, primary);
        },
      ),
    );
  }

  // ─────────────────────── Item card ───────────────────────
  Widget _buildItemCard(Map<String, dynamic> item, Color primary) {
    final images = (item['images'] as List?)?.cast<String>() ?? [];
    final title = item['title'] ?? '';
    final description = item['description'] ?? '';
    final isAvailable = item['is_available'] == true;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image + badge
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: images.isNotEmpty
                    ? Image.network(
                        images.first,
                        height: 90,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),
              ),
              // Availability badge
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: isAvailable ? primary : Colors.grey[500],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isAvailable ? 'متاح' : 'غير متاح',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Content
          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Expanded(
                      child: Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          color: Colors.grey[600],
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Order button
                    GestureDetector(
                      onTap: isAvailable
                          ? () => showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.white,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(28),
                                  ),
                                ),
                                builder: (_) => OrderRequestBottomSheet(
                                  itemId: item['id'],
                                ),
                              )
                          : null,
                      child: Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? primary
                              : Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          isAvailable ? 'اطلب الآن' : 'غير متاح',
                          style: TextStyle(
                            color: isAvailable
                                ? Colors.white
                                : Colors.grey[600],
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 90,
      width: double.infinity,
      color: Colors.grey[200],
      child: Icon(Icons.volunteer_activism_outlined,
          color: Colors.grey[400], size: 28),
    );
  }
}
