import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/used_dashboard/home/widgets/home_action_cards.dart';
import 'package:bulao_app/view/used_dashboard/home/widgets/home_greeting.dart';
import 'package:bulao_app/view/used_dashboard/home/widgets/home_top_bar.dart';
import 'package:bulao_app/view/used_dashboard/home/widgets/recent_bookings.dart';
import 'package:flutter/material.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () async {
      //     await ServiceProviderRepo().seedProviders();
      //     if (context.mounted) {
      //       ScaffoldMessenger.of(context).showSnackBar(
      //         const SnackBar(
      //           content: Text('Mock providers seeded successfully!'),
      //         ),
      //       );
      //     }
      //   },
      //   backgroundColor: AppColors.primary,
      //   child: const Icon(Icons.data_saver_on, color: Colors.white),
      // ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                HomeTopBar(),
                SizedBox(height: 40),
                HomeGreeting(),
                SizedBox(height: 36),
                HomeActionCards(),
                SizedBox(height: 48),
                RecentBookings(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
