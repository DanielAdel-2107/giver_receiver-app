import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/Recipient/request_screen_services.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/presentation/widgets/app_dialog/app_dialog.dart';

class OrderRequestBottomSheet extends StatefulWidget {
  final String itemId;

  const OrderRequestBottomSheet({super.key, required this.itemId});

  @override
  State<OrderRequestBottomSheet> createState() =>
      _OrderRequestBottomSheetState();
}

class _OrderRequestBottomSheetState extends State<OrderRequestBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final requestService = RequestServices();

  @override
  Widget build(BuildContext context) {
    final primary = AppColors().primaryColor;

    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 25,
        ),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ▬▬▬▬ السحب ▬▬▬▬
            Center(
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ▬▬▬▬ عنوان + أيقونة ▬▬▬▬
            Row(
              children: [
                Icon(
                  Icons.volunteer_activism_outlined,
                  size: 26,
                  color: primary,
                ),
                const SizedBox(width: 10),
                const Text(
                  "طلب هذا التبرع",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ▬▬▬▬ سبب الطلب ▬▬▬▬
            const Text(
              "سبب الطلب",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 8),

            Form(
              key: _formKey,
              child: TextFormField(
                cursorColor: Colors.black,
                validator: validated,
                controller: reasonController,
                maxLines: 3,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color.fromARGB(162, 224, 224, 224),
                  hintText: "اكتب لماذا تحتاج هذا التبرع...",
                  hintTextDirection: TextDirection.rtl,
                  hintStyle: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                    fontFamily: 'Cairo',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ▬▬▬▬ زر إرسال ▬▬▬▬
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final reason = reasonController.text.trim();

                final success = await requestService.sendRequest(
                  itemId: widget.itemId,
                  reason: reason,
                );

                if (success) {
                  Navigator.pop(context);
                  showAppDialog(context, const AppDialogData(
                    message: 'تم إرسال الطلب بنجاح!',
                    type: AppDialogType.success,
                  ));
                } else {
                  showAppDialog(context, const AppDialogData(
                    message: 'فشل إرسال الطلب',
                    type: AppDialogType.error,
                  ));
                }
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                "إرسال الطلب",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Cairo',
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
