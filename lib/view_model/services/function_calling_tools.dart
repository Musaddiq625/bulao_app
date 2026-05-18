import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/models/dispute_model.dart';
import 'package:bulao_app/repo/booking_repo.dart';
import 'package:bulao_app/repo/dispute_repo.dart';
import 'package:bulao_app/repo/service_provider_repo.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

class FunctionCallingTools {
  static int cancellationWindowMinutes = 120;
  static final _providerRepo = ServiceProviderRepo();
  static final _bookingRepo = BookingRepo();
  static final _disputeRepo = DisputeRepo();

  static Future<List<Map<String, dynamic>>> _detectConflicts(
    String userId,
    DateTime proposedTime,
  ) async {
    final bookings = await _bookingRepo.getUserBookings(userId);
    final activeBookings = bookings.where((b) =>
        b.status == BookingStatus.confirmed ||
        b.status == BookingStatus.disputed);

    final conflicts = <Map<String, dynamic>>[];
    for (final b in activeBookings) {
      final differenceMins = b.scheduledAt.difference(proposedTime).inMinutes.abs();
      if (differenceMins < 60) {
        final now = DateTime.now();
        final minsUntilBooking = b.scheduledAt.difference(now).inMinutes;
        final canCancel = minsUntilBooking >= cancellationWindowMinutes;
        conflicts.add({
          'bookingId': b.bookingId,
          'serviceName': b.serviceName,
          'scheduledTime': b.scheduledAt.toIso8601String(),
          'providerId': b.providerId,
          'canCancel': canCancel,
          'lockInMinutes': cancellationWindowMinutes,
        });
      }
    }
    return conflicts;
  }

  // ---------------------------------------------------------------------------
  // 1. Tool Declarations
  // ---------------------------------------------------------------------------

  static final findProvidersTool = FunctionDeclaration(
    'find_providers',
    'Search for nearby service providers based on a category and user location.',
    parameters: {
      'category': Schema.string(
        description:
            'The category of service (e.g., plumber, electrician, acTechnician, mechanic, cleaner).',
      ),
      'latitude': Schema.number(description: 'User latitude.'),
      'longitude': Schema.number(description: 'User longitude.'),
      'maxDistanceKm': Schema.number(
        description: 'Maximum distance in kilometers to search.',
      ),
    },
  );

  static final calculatePriceQuoteTool = FunctionDeclaration(
    'calculate_price_quote',
    'Calculate a dynamic price quote for a service based on provider rates and complexity.',
    parameters: {
      'providerId': Schema.string(
        description: 'The UID of the service provider.',
      ),
      'complexity': Schema.enumString(
        enumValues: ['basic', 'intermediate', 'complex'],
        description: 'The complexity of the job.',
      ),
      'urgency': Schema.enumString(
        enumValues: ['normal', 'high'],
        description: 'How urgent the request is.',
      ),
    },
  );

  static final bookServiceTool = FunctionDeclaration(
    'book_service',
    'Simulate booking a service provider for a specific time and location.',
    parameters: {
      'userId': Schema.string(description: 'The UID of the user.'),
      'providerId': Schema.string(
        description: 'The UID of the service provider.',
      ),
      'serviceName': Schema.string(
        description: 'A short name describing the service requested.',
      ),
      'scheduledTime': Schema.string(
        description: 'The scheduled time in ISO8601 format.',
      ),
      'address': Schema.string(
        description: 'The physical address for the service.',
      ),
      'ignoreConflicts': Schema.boolean(
        description: 'Set to true to bypass conflict checking and double-book if requested by the user.',
      ),
    },
  );

  static final checkBookingConflictsTool = FunctionDeclaration(
    'check_booking_conflicts',
    'Check if the user already has active bookings scheduled around the proposed time. Returns a list of conflicts.',
    parameters: {
      'scheduledTime': Schema.string(
        description: 'The proposed scheduled time in ISO8601 format.',
      ),
    },
  );

  static final switchBookingTool = FunctionDeclaration(
    'switch_booking',
    'Switch an existing conflicting booking to a new service and provider, and cancel the previous one.',
    parameters: {
      'oldBookingId': Schema.string(
        description: 'The UID of the existing booking to cancel.',
      ),
      'providerId': Schema.string(
        description: 'The UID of the new service provider to book.',
      ),
      'serviceName': Schema.string(
        description: 'A short name describing the new service requested.',
      ),
      'scheduledTime': Schema.string(
        description: 'The new scheduled time in ISO8601 format.',
      ),
      'address': Schema.string(
        description: 'The physical address for the service.',
      ),
    },
  );

  static final cancelBookingTool = FunctionDeclaration(
    'cancel_booking',
    'Cancel an existing booking and free up the provider.',
    parameters: {
      'bookingId': Schema.string(
        description: 'The UID of the booking to cancel.',
      ),
    },
  );

  static final completeServiceAndRateTool = FunctionDeclaration(
    'complete_service_and_rate',
    'Simulate service completion, checkout, and rating the provider.',
    parameters: {
      'bookingId': Schema.string(description: 'The UID of the booking.'),
      'providerId': Schema.string(
        description: 'The UID of the service provider.',
      ),
      'rating': Schema.number(description: 'The rating out of 5.0.'),
    },
  );

  static final raiseDisputeTool = FunctionDeclaration(
    'raise_dispute',
    'Raise a dispute or escalation for a booking issue (e.g., no-show, quality complaint).',
    parameters: {
      'bookingId': Schema.string(description: 'The UID of the booking.'),
      'userId': Schema.string(
        description: 'The UID of the user raising the dispute.',
      ),
      'providerId': Schema.string(
        description: 'The UID of the service provider.',
      ),
      'type': Schema.enumString(
        enumValues: [
          'noShow',
          'cancellation',
          'lateArrival',
          'badService',
          'overcharging',
          'other',
        ],
      ),
      'title': Schema.string(description: 'Short title for the dispute.'),
      'description': Schema.string(
        description: 'Detailed description of the problem.',
      ),
    },
  );

  static final getRecentBookingsTool = FunctionDeclaration(
    'get_recent_bookings',
    'Fetch the user\'s most recent bookings. Use this to automatically find the booking ID and service details when a user wants to raise a dispute or inquire about a past service. NEVER ask the user for a Booking ID.',
    parameters: {},
  );

  static final recordSwitchFeedbackTool = FunctionDeclaration(
    'record_switch_feedback',
    'Record customer feedback explaining why they cancelled/switched to a new service provider. MUST only be used when they complete a service and the agent asks them can we ask why you switched to another provider.',
    parameters: {
      'reason': Schema.enumString(
        enumValues: ['lowerPrice', 'higherRating', 'somethingElse'],
        description: 'Selected reason for switching providers.',
      ),
      'explanation': Schema.string(
        description: 'A brief text explanation from the user if reason is "somethingElse".',
      ),
    },
  );

  /// Group all tools to pass to the GenerativeModel
  static List<Tool> get allTools => [
    Tool.functionDeclarations([
      findProvidersTool,
      calculatePriceQuoteTool,
      bookServiceTool,
      cancelBookingTool,
      completeServiceAndRateTool,
      raiseDisputeTool,
      getRecentBookingsTool,
      checkBookingConflictsTool,
      switchBookingTool,
      recordSwitchFeedbackTool,
    ]),
  ];

  // ---------------------------------------------------------------------------
  // 2. Tool Executor
  // ---------------------------------------------------------------------------

  static Future<Map<String, dynamic>> executeFunction(FunctionCall call) async {
    debugPrint(
      'AI Agent is calling function: ${call.name} with args: ${call.args}',
    );
    try {
      switch (call.name) {
        case 'find_providers':
          final category = call.args['category'] as String?;
          final lat = (call.args['latitude'] as num?)?.toDouble() ?? 0.0;
          final lon = (call.args['longitude'] as num?)?.toDouble() ?? 0.0;
          final maxDist =
              (call.args['maxDistanceKm'] as num?)?.toDouble() ?? 20.0;

          final results = await _providerRepo.getNearbyServiceProviders(
            latitude: lat,
            longitude: lon,
            maxDistanceKm: maxDist,
            category: category,
          );

          return {
            'status': 'success',
            'providers': results.map((r) {
              final p = r['provider'] as dynamic;
              return {
                'id': p.uid,
                'name': p.name,
                'rating': p.rating,
                'reliabilityScore': p.reliabilityScore,
                'cancellationRate': p.cancellationRate,
                'basePrice': p.basePrice,
                'skills': p.skills,
                'distance_km': r['distance_km'],
                'estimated_travel_time_mins': r['estimated_travel_time_mins'],
              };
            }).toList(),
          };

        case 'calculate_price_quote':
          final providerId = call.args['providerId'] as String;
          final complexity = call.args['complexity'] as String? ?? 'basic';
          final urgency = call.args['urgency'] as String? ?? 'normal';

          final provider = await _providerRepo.getServiceProviderById(
            providerId,
          );
          if (provider == null) return {'error': 'Provider not found.'};

          double multiplier = 1.0;
          if (complexity == 'intermediate') multiplier += 0.5;
          if (complexity == 'complex') multiplier += 1.0;
          if (urgency == 'high') multiplier += 0.3; // Surge/Urgency

          final estimatedTotal =
              (provider.basePrice + provider.hourlyRate) * multiplier;

          return {
            'status': 'success',
            'providerName': provider.name,
            'basePrice': provider.basePrice,
            'hourlyRate': provider.hourlyRate,
            'complexityMultiplier': multiplier,
            'estimatedTotal': estimatedTotal.round(),
            'currency': 'PKR',
          };

        case 'book_service':
          final userId = SessionController().userModel.uid.isNotEmpty
              ? SessionController().userModel.uid
              : SessionController.sessionUid;
          final providerId = call.args['providerId'] as String;
          final serviceName = call.args['serviceName'] as String;
          final timeStr = call.args['scheduledTime'] as String;
          final address = call.args['address'] as String? ?? '';
          final ignoreConflicts = call.args['ignoreConflicts'] as bool? ?? false;

          final scheduledAt = _parseDateTime(timeStr);

          if (!ignoreConflicts) {
            final conflicts = await _detectConflicts(userId, scheduledAt);
            if (conflicts.isNotEmpty) {
              return {
                'status': 'conflict',
                'message': 'A booking conflict was detected around this time.',
                'conflicts': conflicts,
              };
            }
          }

          final booking = await _bookingRepo.createBooking(
            userId: userId,
            providerId: providerId,
            serviceName: serviceName,
            scheduledAt: scheduledAt,
            address: address,
          );

          return {
            'status': 'success',
            'bookingId': booking.bookingId,
            'message': 'Booking confirmed and scheduled. Note: You can cancel or update your booking up to $cancellationWindowMinutes minutes before the scheduled time.',
          };

        case 'check_booking_conflicts':
          final userId = SessionController().userModel.uid.isNotEmpty
              ? SessionController().userModel.uid
              : SessionController.sessionUid;
          final timeStr = call.args['scheduledTime'] as String;
          final proposedTime = _parseDateTime(timeStr);

          final conflicts = await _detectConflicts(userId, proposedTime);

          return {
            'status': 'success',
            'hasConflict': conflicts.isNotEmpty,
            'conflicts': conflicts,
          };

        case 'switch_booking':
          final userId = SessionController().userModel.uid.isNotEmpty
              ? SessionController().userModel.uid
              : SessionController.sessionUid;
          final oldBookingId = call.args['oldBookingId'] as String;
          final providerId = call.args['providerId'] as String;
          final serviceName = call.args['serviceName'] as String;
          final timeStr = call.args['scheduledTime'] as String;
          final address = call.args['address'] as String? ?? '';

          final scheduledAt = _parseDateTime(timeStr);

          final oldBooking = await _bookingRepo.getBookingById(oldBookingId);
          if (oldBooking == null) {
            return {
              'status': 'error',
              'message': 'The booking to switch ($oldBookingId) was not found.',
            };
          }

          if (oldBooking.status == BookingStatus.cancelled) {
            return {
              'status': 'error',
              'message': 'The booking is already cancelled.',
            };
          }

          // Check cancel window
          final now = DateTime.now();
          final minsUntilBooking = oldBooking.scheduledAt.difference(now).inMinutes;
          if (minsUntilBooking < cancellationWindowMinutes) {
            return {
              'status': 'error',
              'message': 'Cannot switch booking because the existing service starts in less than $cancellationWindowMinutes minutes.',
            };
          }

          // Cancel the old booking
          await _bookingRepo.updateBookingStatus(
            oldBookingId,
            BookingStatus.cancelled,
          );

          // Create the new booking
          final newBooking = await _bookingRepo.createBooking(
            userId: userId,
            providerId: providerId,
            serviceName: serviceName,
            scheduledAt: scheduledAt,
            address: address,
          );

          return {
            'status': 'success',
            'cancelledBookingId': oldBookingId,
            'newBookingId': newBooking.bookingId,
            'message': 'Successfully switched booking! Cancelled the old booking and confirmed the new one. Note: You can cancel or update your new booking up to $cancellationWindowMinutes minutes before the scheduled time.',
          };

        case 'cancel_booking':
          final bookingId = call.args['bookingId'] as String;
          await _bookingRepo.updateBookingStatus(
            bookingId,
            BookingStatus.cancelled,
          );
          return {
            'status': 'success',
            'message': 'Booking $bookingId cancelled successfully.',
          };

        case 'complete_service_and_rate':
          final bookingId = call.args['bookingId'] as String;
          final providerId = call.args['providerId'] as String;
          final rating = (call.args['rating'] as num?)?.toDouble() ?? 5.0;

          await _bookingRepo.updateBookingStatus(
            bookingId,
            BookingStatus.completed,
          );

          final provider = await _providerRepo.getServiceProviderById(
            providerId,
          );
          if (provider != null) {
            final newTotal = provider.totalReviews + 1;
            final newRating =
                ((provider.rating * provider.totalReviews) + rating) / newTotal;
            await _providerRepo.updateProviderStats(
              providerId,
              rating: newRating,
              totalReviews: newTotal,
            );
          }

          final userId = SessionController().userModel.uid.isNotEmpty
              ? SessionController().userModel.uid
              : SessionController.sessionUid;
          final hadPastSwitchOrCancellation = await _bookingRepo.hasUserCancelledAndSwitched(userId);

          return {
            'status': 'success',
            'hadPastSwitchOrCancellation': hadPastSwitchOrCancellation,
            'message': 'Service completed. Rating applied to provider. ${hadPastSwitchOrCancellation ? "User has past cancellations/switches." : ""}',
          };

        case 'record_switch_feedback':
          final userId = SessionController().userModel.uid.isNotEmpty
              ? SessionController().userModel.uid
              : SessionController.sessionUid;
          final reason = call.args['reason'] as String;
          final explanation = call.args['explanation'] as String?;

          await _bookingRepo.recordSwitchFeedback(
            userId: userId,
            reason: reason,
            explanation: explanation,
          );

          return {
            'status': 'success',
            'message': 'Thank you! Your switch feedback has been successfully recorded silently.',
          };

        case 'raise_dispute':
          final bookingId = call.args['bookingId'] as String;
          final userId = SessionController().userModel.uid.isNotEmpty
              ? SessionController().userModel.uid
              : SessionController.sessionUid;
          final providerId = call.args['providerId'] as String;
          final typeStr = call.args['type'] as String;
          final title = call.args['title'] as String;
          final description = call.args['description'] as String;

          final type = DisputeType.values.firstWhere(
            (e) => e.name == typeStr,
            orElse: () => DisputeType.other,
          );

          final dispute = DisputeModel(
            bookingId: bookingId,
            userId: userId,
            providerId: providerId,
            type: type,
            title: title,
            description: description,
            status: DisputeStatus.open,
          );

          await _disputeRepo.createDispute(dispute);
          await _bookingRepo.updateBookingDispute(bookingId, hasDispute: true);

          return {
            'status': 'success',
            'message': 'Dispute raised and assigned to resolution team.',
          };

        case 'get_recent_bookings':
          final userId = SessionController().userModel.uid.isNotEmpty
              ? SessionController().userModel.uid
              : SessionController.sessionUid;
          
          final bookings = await _bookingRepo.getUserBookings(userId);

          return {
            'status': 'success',
            'bookings': bookings.take(5).map((b) {
              return {
                'bookingId': b.bookingId,
                'serviceName': b.serviceName,
                'scheduledTime': b.scheduledAt.toIso8601String(),
                'status': b.status.name,
                'providerId': b.providerId,
              };
            }).toList(),
          };

        default:
          return {'error': 'Function ${call.name} is not implemented.'};
      }
    } catch (e) {
      debugPrint('Error executing tool ${call.name}: $e');
      return {'error': 'Execution failed: ${e.toString()}'};
    }
  }

  static DateTime _parseDateTime(String timeStr) {
    try {
      final parsed = DateTime.tryParse(timeStr);
      if (parsed != null) {
        return parsed.isUtc ? parsed.toLocal() : parsed;
      }
    } catch (_) {}
    return DateTime.now().add(const Duration(hours: 2));
  }
}
