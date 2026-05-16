import 'package:bulao_app/components/network_image_widget.dart';
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    const cityName = 'San Francisco';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.05)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.wb_sunny_rounded,
                size: 16,
                color: Colors.orangeAccent,
              ),
              const SizedBox(width: 8),
              Text(
                cityName,
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.refresh, size: 14, color: Colors.grey[300]),
            ],
          ),
        ),
        Consumer<SessionController>(
          builder: (context, sessionController, child) {
            final user = sessionController.userModel;
            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, RouteConstants.profile);
              },
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: NetworkImageWidget(
                  imageUrl: user.profileImage,
                  width: 36,
                  height: 36,
                  isCircle: true,
                  errorWidget: const Icon(Icons.person, size: 20),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
