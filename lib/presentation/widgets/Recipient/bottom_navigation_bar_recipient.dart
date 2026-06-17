import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/presentation/screens/Recipient/BottomNavigationBarRecipient/chats_screen.dart';
import 'package:giver_receiver/presentation/screens/Recipient/BottomNavigationBarRecipient/recipient_settings_screen.dart';
import 'package:giver_receiver/presentation/screens/Recipient/BottomNavigationBarRecipient/request_screen/request_screen.dart';
import 'package:motion_tab_bar/MotionTabBar.dart';

class MainBottomNavRecipient extends StatefulWidget {
  const MainBottomNavRecipient({super.key});

  @override
  State<MainBottomNavRecipient> createState() =>
      _MainBottomNavRecipientState();
}

class _MainBottomNavRecipientState extends State<MainBottomNavRecipient>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    const MyRequestsScreen(),
    const ChatRecipientScreen(),
    const RecipientSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: MotionTabBar(
        initialSelectedTab: 'التبرعات',
        labels: const ['التبرعات', 'المحادثات', 'الإعدادات'],
        icons: const [
          Icons.volunteer_activism_outlined,
          Icons.chat_bubble_outline_rounded,
          Icons.settings_outlined,
        ],
        tabIconColor: Colors.grey,
        tabIconSelectedColor: Colors.white,
        tabSelectedColor: AppColors().primaryColor,
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 11,
          fontFamily: 'Cairo',
        ),
        onTabItemSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}
