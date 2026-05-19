// import 'package:bulao_app/config/theme/app_theme.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// class ModelSelectionSheet extends StatelessWidget {
//   final String selectedModel;
//   final Function(String) onModelSelected;

//   const ModelSelectionSheet({
//     super.key,
//     required this.selectedModel,
//     required this.onModelSelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Center(
//             child: Container(
//               width: 40,
//               height: 4,
//               decoration: BoxDecoration(
//                 color: Colors.grey[300],
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text(
//             'Select AI Model',
//             style: GoogleFonts.outfit(
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 24),
//           _ModelItem(
//             name: 'Gemini 3.1 Pro',
//             desc: 'Advanced intelligence & coding',
//             icon: Icons.bolt_rounded,
//             color: AppColors.primary,
//             isSelected: selectedModel == 'Gemini 3.1 Pro',
//             onTap: () => onModelSelected('Gemini 3.1 Pro'),
//           ),
//           const SizedBox(height: 12),
//           _ModelItem(
//             name: 'Gemini 3 Flash',
//             desc: 'Frontier-class performance',
//             icon: Icons.flash_on_rounded,
//             color: AppColors.secondary,
//             isSelected: selectedModel == 'Gemini 3 Flash',
//             onTap: () => onModelSelected('Gemini 3 Flash'),
//           ),
//           const SizedBox(height: 12),
//           _ModelItem(
//             name: 'Gemini 3.1 Flash-Lite',
//             desc: 'Ultra fast performance',
//             icon: Icons.auto_awesome_rounded,
//             color: AppColors.textPrimary,
//             isSelected: selectedModel == 'Gemini 3.1 Flash-Lite',
//             isDark: true,
//             onTap: () => onModelSelected('Gemini 3.1 Flash-Lite'),
//           ),
//           const SizedBox(height: 32),
//         ],
//       ),
//     );
//   }
// }

// class _ModelItem extends StatelessWidget {
//   final String name;
//   final String desc;
//   final IconData icon;
//   final Color color;
//   final bool isSelected;
//   final bool isDark;
//   final VoidCallback onTap;

//   const _ModelItem({
//     required this.name,
//     required this.desc,
//     required this.icon,
//     required this.color,
//     required this.isSelected,
//     this.isDark = false,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         onTap();
//         Navigator.pop(context);
//       },
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: isSelected
//               ? color.withValues(alpha: isDark ? 0.9 : 1.0)
//               : Colors.white,
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: isSelected ? Colors.transparent : Colors.grey[200]!,
//             width: 1,
//           ),
//           boxShadow: isSelected
//               ? [
//                   BoxShadow(
//                     color: color.withValues(alpha: 0.2),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ]
//               : [],
//         ),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: isDark
//                     ? Colors.white.withValues(alpha: 0.2)
//                     : Colors.white.withValues(alpha: 0.5),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 icon,
//                 color: isDark ? Colors.white : Colors.black87,
//                 size: 20,
//               ),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     name,
//                     style: GoogleFonts.outfit(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: isDark && isSelected
//                           ? AppColors.surface
//                           : AppColors.textPrimary,
//                     ),
//                   ),
//                   Text(
//                     desc,
//                     style: GoogleFonts.outfit(
//                       fontSize: 13,
//                       color: isDark && isSelected
//                           ? Colors.white70
//                           : Colors.black54,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             if (isSelected)
//               Icon(
//                 Icons.check_circle_rounded,
//                 color: isDark ? Colors.white : Colors.black87,
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
