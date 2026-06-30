import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:instagram_clone/colors.dart';
import 'package:instagram_clone/screens/home_screen.dart';
import 'package:instagram_clone/screens/profile_screen.dart';

class BottomNavigationHandler extends StatefulWidget {
  const BottomNavigationHandler({super.key});

  @override
  State<BottomNavigationHandler> createState() =>
      _BottomNavigationHandlerState();
}

class _BottomNavigationHandlerState extends State<BottomNavigationHandler> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  final List<Widget> _pages = [
    HomeScreen(),
    Center(child: Text('Reels')),
    Center(child: Text('Send/DM')),
    Center(child: Text('Search')),
    ProfileScreen(),
  ];
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey, width: 0.3)),
        ),
        child: BottomNavigationBar(
          backgroundColor: mobileBackgroundColor,
          currentIndex: _currentIndex,
          onTap: (index) {
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
            );
          },
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white,
          items: [
            BottomNavigationBarItem(
              icon: Icon(
                _currentIndex == 0
                    ? CupertinoIcons.house_fill
                    : CupertinoIcons.house,
              ),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _currentIndex == 1
                    ? CupertinoIcons.play_rectangle_fill
                    : CupertinoIcons.play_rectangle,
              ),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _currentIndex == 2
                    ? CupertinoIcons.paperplane_fill
                    : CupertinoIcons.paperplane,
              ),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.search),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _currentIndex == 4
                    ? CupertinoIcons.person_circle_fill
                    : CupertinoIcons.person_circle,
              ),
              label: '',
            ),
          ],
        ),
      ),
    );
  }
}
