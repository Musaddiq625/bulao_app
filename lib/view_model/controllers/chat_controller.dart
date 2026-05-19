import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/view_model/services/ai_service.dart';
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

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

  ChatController() {
    _initSurfaceController();
  }

  void _initSurfaceController() {
    final wrapItem = _buildWrapCatalogItem('Wrap');
    final rowItem = _buildWrapCatalogItem('Row');

    final basicCatalog = BasicCatalogItems.asCatalog();
    final customCatalog = basicCatalog.copyWith(
      newItems: [wrapItem, rowItem],
    );

    surfaceController = SurfaceController(
      catalogs: [customCatalog],
    );
  }

  CatalogItem _buildWrapCatalogItem(String componentName) {
    return CatalogItem(
      name: componentName,
      dataSchema: S.object(
        description: 'A layout widget that arranges its children in a wrapping flow.',
        properties: {
          'children': A2uiSchemas.componentArrayReference(
            description: 'Either an explicit list of widget IDs for the children, or a template with a data binding.',
          ),
          'spacing': S.number(description: 'Spacing between children in the main axis.'),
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
        final double runSpacing = (data['runSpacing'] as num?)?.toDouble() ?? 8.0;

        return ComponentChildrenBuilder(
          childrenData: childrenData,
          dataContext: itemContext.dataContext,
          buildChild: itemContext.buildChild,
          getComponent: itemContext.getComponent,
          explicitListBuilder: (childIds, buildChild, getComponent, dataContext) {
            return Wrap(
              spacing: spacing,
              runSpacing: runSpacing,
              children: childIds.map((componentId) {
                return buildChild(componentId, dataContext);
              }).toList(),
            );
          },
          templateListWidgetBuilder: (context, listData, componentId, dataBinding) {
            final List<Object?> values;
            final List<String> keys;
            if (listData is List) {
              values = listData;
              keys = List.generate(listData.length, (index) => index.toString());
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

  void resetChat() {
    _messages.clear();
    _messages.add({
      "text":
          "Hello! I am your AI service coordinator. How can I help you today?",
      "isUser": false,
    });
    _aiService.resetChat();
    surfaceController.dispose();
    _initSurfaceController();
    _status = ChatStatus.initial;
    _error = null;
    notifyListeners();
  }

  Future<void> handleUserMessage(String text) async {
    if (text.trim().isEmpty) return;

    debugPrint('User sent message: $text');
    _messages.add({"text": text, "isUser": true});

    // Add a placeholder message for the AI's response that we will stream text into
    final int responseIndex = _messages.length;
    _messages.add({"text": "", "isUser": false});

    _status = ChatStatus.processing;
    _statusMessage = "Thinking...";
    notifyListeners();

    try {
      final responseStream = _aiService.sendMessageStream(text);
      String accumulatedText = "";

      await for (final chunk in responseStream) {
        final chunkText = chunk.text;
        if (chunkText != null && chunkText.isNotEmpty) {
          accumulatedText += chunkText;
          _messages[responseIndex]["text"] = _getCleanDisplayText(accumulatedText);
          notifyListeners();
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
              final a2uiMsg = A2uiMessage.fromJson(Map<String, Object?>.from(block));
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
    } catch (e) {
      debugPrint('Error in ChatController: $e');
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

  @override
  void dispose() {
    surfaceController.dispose();
    super.dispose();
  }
}
