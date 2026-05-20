import 'package:bulao_app/components/network_image_widget.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/view/used_dashboard/home/widgets/location_selection_sheet.dart';
import 'package:bulao_app/view_model/controllers/location_controller.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Consumer<LocationController>(
          builder: (context, locationController, child) {
            final city = locationController.currentCity;
            final isLoading = locationController.isLoading;

            return GestureDetector(
              onTap: isLoading
                  ? null
                  : () {
                      HapticsUtils.lightImpact();
                      LocationSelectionSheet.show(context);
                    },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.grey.withValues(alpha: 0.05),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      locationController.weatherIcon,
                      size: 16,
                      color: locationController.weatherIconColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      city,
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    isLoading
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.grey,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.refresh,
                            size: 14,
                            color: Colors.grey[400],
                          ),
                  ],
                ),
              ),
            );
          },
        ),
        Consumer<SessionController>(
          builder: (context, sessionController, child) {
            final user = sessionController.userModel;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () {
                    HapticsUtils.lightImpact();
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
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    HapticsUtils.heavyImpact();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      RouteConstants.roleSelection,
                      (route) => false,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
