import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/view_model/services/ai_service.dart';
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';

enum ChatStatus {
  initial,
  processing,
  intentExtracted,
  providersDiscovered,
  failure,
}

class ChatController extends ChangeNotifier {
  final _aiService = AiService();
  late SurfaceController surfaceController;
  late final ConfettiController confettiController;

  ChatController() {
    _initSurfaceController();
    confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
  }

  void _initSurfaceController() {
    final wrapItem = _buildWrapCatalogItem('Wrap');
    final rowItem = _buildWrapCatalogItem('Row');
    final providerCardItem = _buildProviderCardCatalogItem();
    final receiptCardItem = _buildReceiptCardCatalogItem();

    final basicCatalog = BasicCatalogItems.asCatalog();
    final customCatalog = basicCatalog.copyWith(
      newItems: [wrapItem, rowItem, providerCardItem, receiptCardItem],
    );

    surfaceController = SurfaceController(catalogs: [customCatalog]);
  }

  CatalogItem _buildWrapCatalogItem(String componentName) {
    return CatalogItem(
      name: componentName,
      dataSchema: S.object(
        description:
            'A layout widget that arranges its children in a wrapping flow.',
        properties: {
          'children': A2uiSchemas.componentArrayReference(
            description:
                'Either an explicit list of widget IDs for the children, or a template with a data binding.',
          ),
          'spacing': S.number(
            description: 'Spacing between children in the main axis.',
          ),
          'runSpacing': S.number(description: 'Spacing between runs.'),
        },
        required: ['children'],
      ),
      widgetBuilder: (itemContext) {
        final Map<String, dynamic> data;
        if (itemContext.data is Map) {
          data = Map<String, dynamic>.from(itemContext.data as Map);
        } else {
          data = const {};
        }
        final childrenData = data['children'];
        final double spacing = (data['spacing'] as num?)?.toDouble() ?? 8.0;
        final double runSpacing =
            (data['runSpacing'] as num?)?.toDouble() ?? 8.0;

        return ComponentChildrenBuilder(
          childrenData: childrenData,
          dataContext: itemContext.dataContext,
          buildChild: itemContext.buildChild,
          getComponent: itemContext.getComponent,
          explicitListBuilder:
              (childIds, buildChild, getComponent, dataContext) {
                return Wrap(
                  spacing: spacing,
                  runSpacing: runSpacing,
                  children: childIds.map((componentId) {
                    return buildChild(componentId, dataContext);
                  }).toList(),
                );
              },
          templateListWidgetBuilder:
              (context, listData, componentId, dataBinding) {
                final List<Object?> values;
                final List<String> keys;
                if (listData is List) {
                  values = listData;
                  keys = List.generate(
                    listData.length,
                    (index) => index.toString(),
                  );
                } else if (listData is Map) {
                  values = listData.values.toList();
                  keys = listData.keys.map((k) => k.toString()).toList();
                } else {
                  return const SizedBox.shrink();
                }
                return Wrap(
                  spacing: spacing,
                  runSpacing: runSpacing,
                  children: [
                    for (var i = 0; i < values.length; i++) ...[
                      KeyedSubtree(
                        key: ValueKey(keys[i]),
                        child: itemContext.buildChild(
                          componentId,
                          itemContext.dataContext.nested(
                            DataPath('$dataBinding/${keys[i]}'),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
        );
      },
    );
  }

  CatalogItem _buildProviderCardCatalogItem() {
    return CatalogItem(
      name: 'ProviderCard',
      dataSchema: S.object(
        description:
            'A custom card showing a service provider details and a button to select/book them.',
        properties: {
          'providerId': S.string(
            description: 'The unique ID of the service provider.',
          ),
          'name': S.string(description: 'Name of the provider.'),
          'rating': S.number(description: 'Rating of the provider.'),
          'totalReviews': S.integer(description: 'Total reviews count.'),
          'basePrice': S.number(description: 'Base pricing for the service.'),
          'category': S.string(
            description: 'The category of service (e.g. plumber, electrician).',
          ),
          'distance': S.number(
            description: 'Distance in kilometers (optional).',
          ),
          'actionText': S.string(
            description:
                'The text displayed on the action button (e.g., "Book Now").',
          ),
          'actionEventName': S.string(
            description:
                'The custom event name when tapped (defaults to user input).',
          ),
        },
        required: ['providerId', 'name', 'rating'],
      ),
      widgetBuilder: (itemContext) {
        final Map<String, dynamic> data;
        if (itemContext.data is Map) {
          data = Map<String, dynamic>.from(itemContext.data as Map);
        } else {
          data = const {};
        }

        final providerId = data['providerId']?.toString() ?? '';
        final name = data['name']?.toString() ?? '';
        final double rating = (data['rating'] as num?)?.toDouble() ?? 0.0;
        final int totalReviews = (data['totalReviews'] as num?)?.toInt() ?? 0;
        final double basePrice = (data['basePrice'] as num?)?.toDouble() ?? 0.0;
        final category = data['category']?.toString() ?? '';
        final actionText = data['actionText']?.toString() ?? 'Book';
        final actionEventName = data['actionEventName']?.toString();

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.person, color: Color(0xFF9CA3AF), size: 28),
                ),
              ),
              const SizedBox(width: 16),
              // Provider Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Rating under name
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFBBF24),
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF4B5563),
                          ),
                        ),
                        if (totalReviews > 0) ...[
                          const SizedBox(width: 4),
                          Text(
                            '($totalReviews)',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              color: const Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (category.isNotEmpty || basePrice > 0) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (category.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE2DFFF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                category.toUpperCase(),
                                style: GoogleFonts.outfit(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF6C63FF),
                                ),
                              ),
                            ),
                          if (category.isNotEmpty && basePrice > 0)
                            const SizedBox(width: 8),
                          if (basePrice > 0)
                            Text(
                              'PKR ${basePrice.toStringAsFixed(0)}',
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF10B981),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Action Button
              ElevatedButton(
                onPressed: () {
                  final textToSend = actionEventName ?? 'Book $name';
                  final event = UserActionEvent(
                    name: textToSend,
                    sourceComponentId: itemContext.id,
                    context: {'text': textToSend, 'providerId': providerId},
                  );
                  itemContext.dispatchEvent(event);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                child: Text(
                  actionText,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  CatalogItem _buildReceiptCardCatalogItem() {
    return CatalogItem(
      name: 'ReceiptCard',
      dataSchema: S.object(
        description:
            'A custom card showing a detailed price breakdown like a receipt.',
        properties: {
          'baseFee': S.number(description: 'The base fee.'),
          'complexityCharge': S.number(
            description: 'Extra charge for complexity.',
          ),
          'surgePricing': S.number(description: 'Surge pricing amount.'),
          'distanceSurcharge': S.number(
            description: 'Distance surcharge amount.',
          ),
          'loyaltyDiscount': S.number(description: 'Discount amount.'),
          'estimatedTotal': S.number(description: 'Total estimated price.'),
          'currency': S.string(description: 'Currency code, defaults to PKR.'),
        },
        required: ['estimatedTotal'],
      ),
      widgetBuilder: (itemContext) {
        final Map<String, dynamic> data;
        if (itemContext.data is Map) {
          data = Map<String, dynamic>.from(itemContext.data as Map);
        } else {
          data = const {};
        }

        final double baseFee = (data['baseFee'] as num?)?.toDouble() ?? 0.0;
        final double complexityCharge =
            (data['complexityCharge'] as num?)?.toDouble() ?? 0.0;
        final double surgePricing =
            (data['surgePricing'] as num?)?.toDouble() ?? 0.0;
        final double distanceSurcharge =
            (data['distanceSurcharge'] as num?)?.toDouble() ?? 0.0;
        final double loyaltyDiscount =
            (data['loyaltyDiscount'] as num?)?.toDouble() ?? 0.0;
        final double estimatedTotal =
            (data['estimatedTotal'] as num?)?.toDouble() ?? 0.0;
        final String currency = data['currency']?.toString() ?? 'PKR';

        Widget buildRow(
          String label,
          double amount, {
          bool isDiscount = false,
          bool isTotal = false,
        }) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: GoogleFonts.outfit(
                    fontSize: isTotal ? 16 : 14,
                    fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
                    color: isTotal
                        ? const Color(0xFF1F2937)
                        : const Color(0xFF4B5563),
                  ),
                ),
                Text(
                  isDiscount
                      ? '- $currency ${amount.toStringAsFixed(0)}'
                      : '$currency ${amount.toStringAsFixed(0)}',
                  style: GoogleFonts.outfit(
                    fontSize: isTotal ? 16 : 14,
                    fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
                    color: isDiscount
                        ? const Color(0xFF10B981)
                        : const Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Price Estimate Breakdown',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF6B7280),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              if (baseFee > 0) buildRow('Base Fee', baseFee),
              if (complexityCharge > 0)
                buildRow('Complexity Charge', complexityCharge),
              if (surgePricing > 0) buildRow('Surge Pricing', surgePricing),
              if (distanceSurcharge > 0)
                buildRow('Distance Surcharge', distanceSurcharge),
              if (loyaltyDiscount > 0)
                buildRow('Loyalty Discount', loyaltyDiscount, isDiscount: true),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Divider(
                  color: Color(0xFFE5E7EB),
                  thickness: 1,
                  height: 1,
                ),
              ),
              buildRow('Estimated Total', estimatedTotal, isTotal: true),
            ],
          ),
        );
      },
    );
  }

  ChatStatus _status = ChatStatus.initial;
  ChatStatus get status => _status;

  String _statusMessage = "";
  String get statusMessage => _statusMessage;

  String? _error;
  String? get error => _error;

  String _selectedModel = 'Gemini 3.1 Flash-Lite';
  String get selectedModel => _selectedModel;

  // Keep an empty providers list to satisfy UI expectations if referenced
  final List<ServiceProviderModel> _providers = [];
  List<ServiceProviderModel> get providers => List.unmodifiable(_providers);

  final List<Map<String, dynamic>> _messages = [
    {
      "text":
          "Hello! I am your AI service coordinator. How can I help you today?",
      "isUser": false,
    },
  ];

  List<Map<String, dynamic>> get messages => List.unmodifiable(_messages);

  void updateModel(String modelDisplay) {
    _selectedModel = modelDisplay;

    // Map friendly UI names to technical model names in firebase_ai
    String technicalModelName;
    switch (modelDisplay) {
      case 'Gemini 3.1 Pro':
        technicalModelName = 'gemini-3.1-pro-preview';
        break;
      case 'Gemini 3 Flash':
        technicalModelName = 'gemini-3-flash-preview';
        break;
      case 'Gemini 3.1 Flash-Lite':
      default:
        technicalModelName = 'gemini-3.1-flash-lite';
        break;
    }

    _aiService.setModel(technicalModelName);
    notifyListeners();
  }

  void resetStatus() {
    _status = ChatStatus.initial;
    _statusMessage = "";
    _error = null;
  }

  void clearError() {
    _error = null;
    if (_status == ChatStatus.failure) {
      _status = ChatStatus.initial;
    }
    notifyListeners();
  }

  void resetChat() {
    _messages.clear();
    _messages.add({
      "text":
          "Hello! I am your AI service coordinator. How can I help you today?",
      "isUser": false,
    });
    _aiService.resetChat();
    _aiService.activityController.clear();
    surfaceController.dispose();
    _initSurfaceController();
    _status = ChatStatus.initial;
    _error = null;
    notifyListeners();
  }

  Future<void> handleUserMessage(String text) async {
    if (text.trim().isEmpty) return;

    String processedText = text.trim();

    // Normalize input (e.g. convert Hindi script to Urdu script)
    processedText = await _aiService.normalizeInput(processedText);

    debugPrint('User sent message: $processedText');
    _messages.add({"text": processedText, "isUser": true});

    // Add a placeholder message for the AI's response that we will stream text into
    final int responseIndex = _messages.length;
    _messages.add({"text": "", "isUser": false});

    _status = ChatStatus.processing;
    _statusMessage = "Checking query...";
    notifyListeners();

    try {
      // 1. Semantic Router Guardrail Check
      // Pass the history excluding the newly added empty AI response placeholder
      final historyContext = _messages.sublist(0, responseIndex);
      final isValid = await _aiService.isQueryValid(
        processedText,
        history: historyContext,
      );
      if (!isValid) {
        _messages[responseIndex]["text"] =
            "I am Bulao's AI booking assistant. I can only help you with home services like plumbing, electrical work, or cleaning. How can I assist you with your home today?";
        _status = ChatStatus.initial;
        notifyListeners();
        return;
      }

      _statusMessage = "Thinking...";
      notifyListeners();

      final responseStream = _aiService.sendMessageStream(processedText);
      String accumulatedText = "";
      int lastHapticLength = 0;
      DateTime lastHapticTime = DateTime.fromMillisecondsSinceEpoch(0);

      await for (final chunk in responseStream) {
        final chunkText = chunk.text;
        if (chunkText != null && chunkText.isNotEmpty) {
          accumulatedText += chunkText;
          final cleanDisplayText = _getCleanDisplayText(accumulatedText);
          _messages[responseIndex]["text"] = cleanDisplayText;
          notifyListeners();

          // Sync haptics to the text actually showing on UI
          if (cleanDisplayText.length > lastHapticLength) {
            final now = DateTime.now();
            final timeDiff = now.difference(lastHapticTime).inMilliseconds;
            final charDiff = cleanDisplayText.length - lastHapticLength;

            // Trigger light haptic when:
            // 1. Minimum 60ms has passed since last haptic (to prevent constant buzzing)
            // AND (3+ characters have been added OR we ended on a space/punctuation boundary OR 120ms has passed)
            if (timeDiff >= 60 &&
                (charDiff >= 3 ||
                    cleanDisplayText.endsWith(' ') ||
                    cleanDisplayText.endsWith('.') ||
                    timeDiff >= 120)) {
              HapticsUtils.lightImpact();
              lastHapticTime = now;
              lastHapticLength = cleanDisplayText.length;
            }
          }
        }
      }

      // Extract and process GenUI blocks once response finishes
      final String fullText = accumulatedText;
      final jsonBlocks = JsonBlockParser.parseJsonBlocks(fullText);
      if (jsonBlocks.isNotEmpty) {
        final cleanText = JsonBlockParser.stripJsonBlock(fullText);
        _messages[responseIndex]["text"] = cleanText;

        for (final block in jsonBlocks) {
          if (block is Map) {
            try {
              final a2uiMsg = A2uiMessage.fromJson(
                Map<String, Object?>.from(block),
              );
              surfaceController.handleMessage(a2uiMsg);

              if (a2uiMsg is CreateSurface) {
                _messages[responseIndex]["surfaceId"] = a2uiMsg.surfaceId;
              } else if (a2uiMsg is UpdateComponents) {
                _messages[responseIndex]["surfaceId"] = a2uiMsg.surfaceId;
              }
            } catch (e) {
              debugPrint("Failed to parse/handle GenUI message: $e");
            }
          }
        }
      } else {
        // Fallback: if no JSON blocks were parsed, keep fullText (in case of normal code blocks)
        _messages[responseIndex]["text"] = fullText;
      }

      _status = ChatStatus.initial;
      notifyListeners();
    } catch (e, s) {
      debugPrint('Error in ChatController: $e');
      debugPrint('Stack trace:\n$s');
      _messages[responseIndex]["text"] =
          "Sorry, I encountered an error while communicating with the AI. Please try again.";
      _error = e.toString();
      _status = ChatStatus.failure;
      notifyListeners();
    }
  }

  String _getCleanDisplayText(String text) {
    String remaining = text;
    String result = "";

    while (true) {
      int openIndex = remaining.toLowerCase().indexOf("```json");
      int openLength = 7;

      if (openIndex == -1) {
        openIndex = remaining.indexOf("```");
        openLength = 3;
      }

      if (openIndex == -1) {
        result += remaining;
        break;
      }

      result += remaining.substring(0, openIndex);

      final int closeIndex = remaining.indexOf("```", openIndex + openLength);
      if (closeIndex == -1) {
        break;
      }

      remaining = remaining.substring(closeIndex + 3);
    }

    return result;
  }

  void triggerConfetti() {
    confettiController.play();
  }

  @override
  void dispose() {
    confettiController.dispose();
    surfaceController.dispose();
    super.dispose();
  }
}
