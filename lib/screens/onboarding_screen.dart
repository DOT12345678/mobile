import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../state/onboarding.dart';
import '../theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;

  static const _pages = [
    (
      Icons.location_on_outlined,
      'Ойрхон засварын газрыг олно',
      'Байршлынхаа дагуу ойрхон автомашины засварын газруудыг харуулна.',
    ),
    (
      Icons.inventory_2_outlined,
      'Сэлбэгийн үлдэгдэл харах',
      'Хайлж буй сэлбэг яг одоо байгаа эсэхийг бодит үлдэгдлээр шалгана.',
    ),
    (
      Icons.event_available_outlined,
      'Цаг захиалах',
      'Засварын төрөл, өдөр, цагаа сонгоод захиалгаа баталгаажуулна.',
    ),
  ];

  void _finish() {
    hasSeenOnboarding.value = true;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: TextButton(
              onPressed: _finish,
              child: const Text('Алгасах', style: TextStyle(color: AppColors.textSecondary)),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _page,
              onPageChanged: (i) => setState(() => _index = i),
              children: [
                for (final p in _pages)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(p.$1, size: 60, color: AppColors.primaryBlue),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          p.$2,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          p.$3,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _pages.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _index == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _index == i ? AppColors.primaryBlue : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_index < _pages.length - 1) {
                    _page.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    _finish();
                  }
                },
                child: Text(_index < _pages.length - 1 ? 'Дараах' : 'Эхлэх'),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
