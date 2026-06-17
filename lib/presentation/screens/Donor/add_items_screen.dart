import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/Donor/my_items_services/add_items_services/add_items_services.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/logic/services/sized_config.dart';
import 'package:giver_receiver/presentation/widgets/app_dialog/app_dialog.dart';

class AddItemsScreen extends StatefulWidget {
  final VoidCallback onTipAdded;
  const AddItemsScreen({super.key, required this.onTipAdded});

  @override
  State<AddItemsScreen> createState() => _AddItemsScreenState();
}

class _AddItemsScreenState extends State<AddItemsScreen> {
  late AddItemsController controller;
  int _descLength = 0;

  @override
  void initState() {
    super.initState();
    controller = AddItemsController();
    controller.addListener(() {
      if (mounted) setState(() {});
    });
    controller.fetchCategories();
    
    // Listen to description controller to update length counter
    addItemsDescription.addListener(_updateDescLength);
  }

  @override
  void dispose() {
    addItemsDescription.removeListener(_updateDescLength);
    super.dispose();
  }

  void _updateDescLength() {
    setState(() {
      _descLength = addItemsDescription.text.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final primaryColor = AppColors().primaryColor;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Page Header
                        Text(
                          'أضف تبرعك',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'اعرض القطعة اللي حابب تتبرع بيها علشان يستفيد منها غيرك.',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 30),

                        // 1. Item Name (اسم القطعة)
                        _buildLabel('اسم القطعة'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: addItemsTitle,
                          focusNode: addItemsTitleFocus,
                          validator: validated,
                          textDirection: TextDirection.rtl,
                          cursorColor: primaryColor,
                          decoration: _inputDecoration(hint: 'مثال: بطانية شتوية، حليب أطفال'),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'ⓘ مثال: بطاطين شتوية - حليب أطفال - كتب مدرسية',
                          style: TextStyle(color: Colors.grey[500], fontSize: 11),
                        ),
                        const SizedBox(height: 20),

                        // 2. Category (الفئة)
                        _buildLabel('الفئة'),
                        const SizedBox(height: 8),
                        _buildCategoryDropdown(primaryColor),
                        const SizedBox(height: 20),

                        // 3. Description (الوصف)
                        _buildLabel('الوصف'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: addItemsDescription,
                          focusNode: addItemsDescriptionFocus,
                          validator: validated,
                          maxLines: 4,
                          maxLength: 150,
                          textDirection: TextDirection.rtl,
                          cursorColor: primaryColor,
                          buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                          decoration: _inputDecoration(hint: 'اكتب وصفاً للقطعة وحالتها...'),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ⓘ اكتب وصف بسيط للحاجة المطلوبة (حتى 150 حرف)',
                              style: TextStyle(color: Colors.grey[500], fontSize: 11),
                            ),
                            Text(
                              '$_descLength/150',
                              style: TextStyle(color: Colors.grey[500], fontSize: 11),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // 4. Image Upload (رفع صورة)
                        _buildLabel('رفع صورة'),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            await controller.pickImages();
                          },
                          child: Container(
                            width: double.infinity,
                            height: 160,
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.grey[200]!,
                                width: 1.5,
                              ),
                            ),
                            child: controller.selectedImages.isEmpty
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: primaryColor.withOpacity(0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.file_upload_outlined,
                                          color: primaryColor,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'انقر لرفع صورة',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'PNG أو JPG',
                                        style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  )
                                : Stack(
                                    children: [
                                      Positioned.fill(
                                        child: controller.buildImagesPreview(),
                                      ),
                                      Positioned(
                                        top: 8,
                                        left: 8,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              controller.selectedImages.clear();
                                            });
                                          },
                                          child: CircleAvatar(
                                            radius: 16,
                                            backgroundColor: Colors.black.withOpacity(0.6),
                                            child: const Icon(
                                              Icons.close,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 35),

                        // 5. Submit Button (إضافة تبرع)
                        ElevatedButton(
                          onPressed: () async {
                            if (!controller.formKey.currentState!.validate()) return;

                            // Pre-fill quantity and condition programmatically
                            addItemsQuantity.text = '1';
                            if (controller.selectedCondition == null) {
                              controller.selectedCondition = 'مستخدم - جيد';
                            }

                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => const Center(child: CircularProgressIndicator()),
                            );

                            final success = await controller.submitItem(context);
                            Navigator.pop(context); // Close loading dialog

                            if (success) {
                              controller.clearFields();
                              if (!mounted) return;
                              showAppDialog(context, const AppDialogData(
                                message: 'تم إضافة التبرع بنجاح!',
                                type: AppDialogType.success,
                              ));
                              await Future.delayed(const Duration(seconds: 2));
                              if (!mounted) return;
                              Navigator.pop(context, true);
                              widget.onTipAdded();
                            } else {
                              if (!mounted) return;
                              showAppDialog(context, const AppDialogData(
                                message: 'فشل إضافة التبرع، يرجى المحاولة لاحقاً',
                                type: AppDialogType.error,
                              ));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 2,
                          ),
                          child: const Text(
                            'إضافة تبرع',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey[200]!, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey[200]!, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppColors().primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  Widget _buildCategoryDropdown(Color primaryColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!, width: 1.2),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.selectedCategoryName,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: primaryColor, size: 24),
          hint: Text(
            'اختر الفئة',
            style: TextStyle(fontSize: 13, color: Colors.grey[400]),
          ),
          isExpanded: true,
          items: controller.categories
              .map(
                (item) => DropdownMenuItem(
                  value: item['name'] as String,
                  child: Text(
                    item['name'] as String,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            controller.selectCategory(value);
            setState(() {});
          },
        ),
      ),
    );
  }
}

