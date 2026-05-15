import 'package:bulao_app/view_model/cubits/chat/chat_cubit.dart';
import 'package:bulao_app/view_model/cubits/chat/chat_state.dart';
import 'package:bulao_app/view_model/di/locator.dart';
import 'package:bulao_app/models/provider_model.dart';
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/view_model/services/mock_data_service.dart';
import 'package:bulao_app/utils/navigation_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChatCubit>(),
      child: const _ChatScreenView(),
    );
  }
}

class _ChatScreenView extends StatefulWidget {
  const _ChatScreenView();

  @override
  State<_ChatScreenView> createState() => _ChatScreenViewState();
}

class _ChatScreenViewState extends State<_ChatScreenView> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bulao Service Agent')),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 60),
        child: FloatingActionButton(
          mini: true,
          backgroundColor: Colors.orangeAccent,
          onPressed: () async {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Populating mock data...')),
            );
            await getIt<MockDataService>().populateMockProviders();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mock data populated successfully!'),
                ),
              );
            }
          },
          child: const Icon(Icons.data_saver_on, color: Colors.white),
        ),
      ),
      body: BlocConsumer<ChatCubit, ChatState>(
        listener: (context, state) {
          if (state is ChatFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<ChatCubit>();
          return Column(
            children: [
              if (state is ChatProcessing)
                LinearProgressIndicator(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount:
                      cubit.messages.length +
                      (state is ChatProvidersDiscovered ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index < cubit.messages.length) {
                      final msg = cubit.messages[index];
                      return _buildMessageBubble(
                        msg['text'],
                        isUser: msg['isUser'],
                        isTrace: msg['isTrace'] ?? false,
                      );
                    } else if (state is ChatProvidersDiscovered) {
                      return _buildProviderCards(state.providers);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              _buildInputArea(cubit),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProviderCards(List<ProviderModel> providers) {
    return Column(
      children: providers.map((p) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            leading: CircleAvatar(child: Text(p.rating.toString())),
            title: Text(p.name),
            subtitle: Text(
              '${p.category} • ${p.distanceKm} km away\nCompleted: ${p.completedJobs} jobs',
            ),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () {
                NavigationUtil.push(
                  context,
                  RouteConstants.booking,
                  previousScreen: RouteConstants.chat,
                  args: {
                    'provider': p,
                    'time': p.availableSlots.isNotEmpty
                        ? p.availableSlots.first
                        : 'Now',
                    'service_type': p.category,
                  },
                );
              },
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMessageBubble(
    String text, {
    required bool isUser,
    bool isTrace = false,
  }) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: isTrace
              ? Colors.black87
              : (isUser ? Theme.of(context).primaryColor : Colors.grey[300]),
          borderRadius: BorderRadius.circular(16.0).copyWith(
            bottomRight: isUser ? const Radius.circular(0) : null,
            bottomLeft: !isUser ? const Radius.circular(0) : null,
          ),
          border: isTrace
              ? Border.all(color: Colors.greenAccent, width: 1.5)
              : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: (isUser || isTrace) ? Colors.white : Colors.black87,
            fontFamily: isTrace ? 'monospace' : null,
            fontSize: isTrace ? 13.0 : 15.0,
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea(ChatCubit cubit) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Type your request...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Theme.of(context).primaryColor,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: () {
                if (_controller.text.trim().isNotEmpty) {
                  cubit.handleUserMessage(_controller.text.trim());
                  _controller.clear();
                  FocusManager.instance.primaryFocus?.unfocus();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
