import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProviderAvailabilityView extends StatefulWidget {
  const ProviderAvailabilityView({super.key});

  @override
  State<ProviderAvailabilityView> createState() =>
      _ProviderAvailabilityViewState();
}

class _ProviderAvailabilityViewState extends State<ProviderAvailabilityView> {
  final List<String> _daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Weekly Availability')),
      body: Consumer<SessionController>(
        builder: (context, session, child) {
          final provider = session.providerModel;

          if (provider == null) {
            return const Center(child: Text('Provider not loaded.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: AppColors.accent.withValues(alpha: 0.1),
                    ),
                  ),
                  color: AppColors.accent.withValues(alpha: 0.01),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.accent,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Define your working days and time slots. Customers will only be able to book your services during these active windows.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Weekly Schedule',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            if (session.isLoading)
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                          ],
                        ),
                        const Divider(height: 24),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _daysOfWeek.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final day = _daysOfWeek[index];
                            final slotIndex = provider.availability.indexWhere(
                              (s) => s['day'] == day,
                            );
                            final isAvailable = slotIndex != -1;
                            final slot = isAvailable
                                ? provider.availability[slotIndex]
                                : null;
                            final fromTime = slot?['from'] ?? '09:00';
                            final toTime = slot?['to'] ?? '17:00';

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12.0,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      day,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: isAvailable
                                            ? Colors.black87
                                            : Colors.grey[500],
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 5,
                                    child: isAvailable
                                        ? InkWell(
                                            onTap: () {
                                              HapticsUtils.lightImpact();
                                              _editTimeSlot(
                                                context,
                                                session,
                                                provider,
                                                day,
                                                fromTime,
                                                toTime,
                                              );
                                            },
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: AppColors.accent
                                                      .withValues(alpha: 0.3),
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                color: AppColors.accent
                                                    .withValues(alpha: 0.05),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.access_time_rounded,
                                                    size: 14,
                                                    color: AppColors.accent,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '${_formatTimeStr12h(fromTime)} - ${_formatTimeStr12h(toTime)}',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: AppColors.accent,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Icon(
                                                    Icons.edit,
                                                    size: 12,
                                                    color: AppColors.accent,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          )
                                        : Text(
                                            'Unavailable',
                                            style: TextStyle(
                                              color: Colors.grey[400],
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                  ),
                                  Switch.adaptive(
                                    value: isAvailable,
                                    activeTrackColor: AppColors.accent,
                                    onChanged: (bool val) {
                                      HapticsUtils.selectionClick();
                                      _toggleAvailability(
                                        context,
                                        session,
                                        provider,
                                        day,
                                        val,
                                        fromTime,
                                        toTime,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _toggleAvailability(
    BuildContext context,
    SessionController session,
    ServiceProviderModel provider,
    String day,
    bool enable,
    String defaultFrom,
    String defaultTo,
  ) async {
    final newAvailability = List<Map<String, dynamic>>.from(
      provider.availability,
    );
    if (enable) {
      newAvailability.add({'day': day, 'from': defaultFrom, 'to': defaultTo});
    } else {
      newAvailability.removeWhere((element) => element['day'] == day);
    }

    final daysOrder = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    newAvailability.sort((a, b) {
      return daysOrder.indexOf(a['day']).compareTo(daysOrder.indexOf(b['day']));
    });

    await session.updateProviderAvailability(newAvailability);
  }

  Future<void> _editTimeSlot(
    BuildContext context,
    SessionController session,
    ServiceProviderModel provider,
    String day,
    String currentFrom,
    String currentTo,
  ) async {
    TimeOfDay fromTod = _parseTime(currentFrom);
    TimeOfDay toTod = _parseTime(currentTo);

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            final fromStr = _formatTimeOfDay(fromTod);
            final toStr = _formatTimeOfDay(toTod);

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Edit Hours - $day',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('Start Time'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _formatTimeStr12h(fromStr),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    onTap: () async {
                      final selected = await showTimePicker(
                        context: context,
                        initialTime: fromTod,
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: Theme.of(context).colorScheme
                                  .copyWith(
                                    primary: AppColors.accent,
                                    onPrimary: Colors.white,
                                  ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (selected != null) {
                        setStateDialog(() {
                          fromTod = selected;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    title: const Text('End Time'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _formatTimeStr12h(toStr),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    onTap: () async {
                      final selected = await showTimePicker(
                        context: context,
                        initialTime: toTod,
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: Theme.of(context).colorScheme
                                  .copyWith(
                                    primary: AppColors.accent,
                                    onPrimary: Colors.white,
                                  ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (selected != null) {
                        setStateDialog(() {
                          toTod = selected;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () async {
                    final newAvailability = List<Map<String, dynamic>>.from(
                      provider.availability,
                    );
                    final index = newAvailability.indexWhere(
                      (element) => element['day'] == day,
                    );

                    final newSlot = {
                      'day': day,
                      'from': _formatTimeOfDay(fromTod),
                      'to': _formatTimeOfDay(toTod),
                    };

                    if (index != -1) {
                      newAvailability[index] = newSlot;
                    } else {
                      newAvailability.add(newSlot);
                    }

                    Navigator.pop(context);
                    await session.updateProviderAvailability(newAvailability);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  TimeOfDay _parseTime(String timeStr) {
    try {
      final parts = timeStr.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (e) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final hour = tod.hour.toString().padLeft(2, '0');
    final minute = tod.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatTimeStr12h(String timeStr) {
    try {
      final parts = timeStr.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final period = hour >= 12 ? 'PM' : 'AM';
      final h12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      final mStr = minute.toString().padLeft(2, '0');
      return '$h12:$mStr $period';
    } catch (e) {
      return timeStr;
    }
  }
}
