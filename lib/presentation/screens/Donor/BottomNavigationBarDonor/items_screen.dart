import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/Donor/GetCurrentUserData/get_current_user_data.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/Donor/items_services/items_services.dart';
import 'package:giver_receiver/logic/services/sized_config.dart';
import 'package:giver_receiver/presentation/screens/Donor/add_items_screen.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  final ItemsServices _controller = ItemsServices();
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
    await _controller.loadCategories();
    await _controller.loadItems();
    _categories = [
      {'name': 'الكل', 'id': ''},
      ..._controller.categoriesList,
    ];
    setState(() => _isLoading = false);
  }

  void _applyCategory(String name, String id) {
    setState(() {
      _selectedCategory = name;
      _selectedCategoryId = id;
      if (name == 'الكل') {
        _controller.filteredItems = List.from(_controller.allItems);
      } else {
        _controller.applyFilters(categoryId: id);
      }
      if (_searchController.text.isNotEmpty) {
        _controller.searchItems(_searchController.text);
      }
    });
  }

  void _applySearch(String query) {
    if (query.isEmpty) {
      if (_selectedCategory == 'الكل') {
        _controller.filteredItems = List.from(_controller.allItems);
      } else {
        _controller.applyFilters(categoryId: _selectedCategoryId);
      }
    } else {
      _controller.searchItems(query);
    }
    setState(() {});
  }

  void _goAddItem() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddItemsScreen(onTipAdded: _loadData),
      ),
    );
  }

  Color get _primary => AppColors().primaryColor;

  // ─────────────────────── Build ───────────────────────
  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goAddItem,
        backgroundColor: _primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'إضافة تبرع',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: RefreshIndicator(
            onRefresh: _loadData,
            color: _primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(child: _buildAppHeader()),
                SliverToBoxAdapter(child: _buildPromoBanner()),
                SliverToBoxAdapter(child: _buildSearchBar()),
                SliverToBoxAdapter(child: _buildSectionTitle()),
                SliverToBoxAdapter(child: _buildCategoryChips()),
                _buildItemsGrid(),
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────── Header ───────────────────────
  Widget _buildAppHeader() {
    return FutureBuilder<Map<String, dynamic>?>(
      future: CurrentUserData().getCurrentUserData(),
      builder: (context, snapshot) {
        final username = snapshot.data?['username'] ?? 'واهب';
        final userImage = snapshot.data?['image'] as String?;

        return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFFE8F5EE),
                backgroundImage:
                    userImage != null ? NetworkImage(userImage) : null,
                child: userImage == null
                    ? Icon(Icons.person_rounded,
                        color: _primary, size: 22)
                    : null,
              ),
              const SizedBox(width: 10),
              // Greeting
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'مرحباً 👋',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      username,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              // Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5EE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.volunteer_activism_rounded,
                        color: _primary, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'واهب',
                      style: TextStyle(
                        color: _primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────── Banner ───────────────────────
  Widget _buildPromoBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      height: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background image
            Positioned.fill(
              child: Image.asset(
                'assets/images/donation_banner.png',
                fit: BoxFit.cover,
              ),
            ),
            // Gradient
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xCC000000), Color(0x00000000)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
            ),
            // Text content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'تبرعك يصنع فرقاً حقيقياً',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'شارك ما لديك وساعد من يحتاج في بيئة آمنة وموثوقة',
                    style: TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _goAddItem,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: _primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'تبرع الآن ←',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────── Search ───────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      child: TextFormField(
        controller: _searchController,
        cursorColor: _primary,
        onChanged: _applySearch,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          hintText: 'ابحث عن تبرع...',
          hintStyle: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 13),
          prefixIcon:
              Icon(Icons.search_rounded, color: _primary, size: 22),
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
            borderRadius: BorderRadius.circular(30),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
            borderRadius: BorderRadius.circular(30),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: _primary, width: 1.3),
            borderRadius: BorderRadius.circular(30),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        ),
      ),
    );
  }

  // ─────────────────────── Section Title ───────────────────────
  Widget _buildSectionTitle() {
    final count = _controller.filteredItems.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          const Text(
            'التبرعات المتاحة',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 8),
          if (!_isLoading)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5EE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _primary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─────────────────────── Category Chips ───────────────────────
  Widget _buildCategoryChips() {
    return SizedBox(
      height: 46,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final name = cat['name'] as String;
          final id = (cat['id'] ?? '') as String;
          final isActive = _selectedCategory == name;

          return GestureDetector(
            onTap: () => _applyCategory(name, id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isActive ? _primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? _primary : const Color(0xFFE0E0E0),
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: _primary.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: Text(
                name,
                style: TextStyle(
                  color: isActive ? Colors.white : const Color(0xFF777777),
                  fontWeight:
                      isActive ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────── Grid ───────────────────────
  Widget _buildItemsGrid() {
    if (_isLoading) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator(color: _primary)),
      );
    }

    if (_controller.filteredItems.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 56, color: Colors.grey[300]),
            const SizedBox(height: 14),
            const Text(
              'لا توجد تبرعات متاحة حالياً',
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 6),
            const Text(
              'كن الأول وأضف تبرعك الآن!',
              style: TextStyle(fontSize: 12, color: Color(0xFFAAAAAA)),
            ),
          ],
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.68,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = _controller.filteredItems[index];
            return _buildItemCard(item);
          },
          childCount: _controller.filteredItems.length,
        ),
      ),
    );
  }

  // ─────────────────────── Card ───────────────────────
  Widget _buildItemCard(Map<String, dynamic> item) {
    final images = (item['images'] as List?)?.cast<String>() ?? [];
    final title = item['title'] ?? '';
    final description = item['description'] ?? '';
    final isAvailable = item['is_available'] == true;
    final category = item['category_name'] ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image + badges ──
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
                child: images.isNotEmpty
                    ? Image.network(
                        images.first,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(),
                      )
                    : _placeholder(),
              ),
              // Availability badge
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isAvailable ? _primary : Colors.grey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isAvailable ? 'متاح' : 'غير متاح',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),

          // ── Content ──
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category label
                  if (category.isNotEmpty) ...[
                    Text(
                      category,
                      style: TextStyle(
                        fontSize: 9,
                        color: _primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                  ],
                  // Title
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Description
                  Expanded(
                    child: Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF888888),
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Donate similar button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isAvailable ? _goAddItem : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        disabledBackgroundColor: Colors.grey[300],
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'تبرع بمثله',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

  Widget _placeholder() {
    return Container(
      height: 120,
      width: double.infinity,
      color: const Color(0xFFF0F4F2),
      child: Icon(Icons.volunteer_activism_outlined,
          color: Colors.grey[400], size: 32),
    );
  }
}
