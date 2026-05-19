class ToolUiDefinition {
  final String loadingTitle;
  final String completedTitle;

  const ToolUiDefinition({
    required this.loadingTitle,
    required this.completedTitle,
  });
}

final toolUiMapper = {
  'findProvidersTool': ToolUiDefinition(
    loadingTitle: 'Searching nearby providers...',
    completedTitle: 'Providers found',
  ),
  'calculatePriceQuoteTool': ToolUiDefinition(
    loadingTitle: 'Calculating service pricing...',
    completedTitle: 'Pricing calculated',
  ),
  'bookServiceTool': ToolUiDefinition(
    loadingTitle: 'Booking your appointment...',
    completedTitle: 'Booking confirmed',
  ),
  'cancelBookingTool': ToolUiDefinition(
    loadingTitle: 'Cancelling booking...',
    completedTitle: 'Booking cancelled',
  ),
  'completeServiceAndRateTool': ToolUiDefinition(
    loadingTitle: 'Completing service...',
    completedTitle: 'Service completed',
  ),
  'raiseDisputeTool': ToolUiDefinition(
    loadingTitle: 'Submitting dispute...',
    completedTitle: 'Dispute submitted',
  ),
  'getRecentBookingsTool': ToolUiDefinition(
    loadingTitle: 'Fetching recent bookings...',
    completedTitle: 'Bookings loaded',
  ),
  'requestUserLocationTool': ToolUiDefinition(
    loadingTitle: 'Requesting your location...',
    completedTitle: 'Location received',
  ),
  'checkBookingConflictsTool': ToolUiDefinition(
    loadingTitle: 'Checking schedule conflicts...',
    completedTitle: 'Schedule verified',
  ),
  'switchBookingTool': ToolUiDefinition(
    loadingTitle: 'Switching booking...',
    completedTitle: 'Booking switched',
  ),
  'verifyQuery': ToolUiDefinition(
    loadingTitle: 'Verifying request...',
    completedTitle: 'Request verified',
  ),
  'understandingRequest': ToolUiDefinition(
    loadingTitle: 'Understanding request...',
    completedTitle: 'Request understood',
  ),
};
