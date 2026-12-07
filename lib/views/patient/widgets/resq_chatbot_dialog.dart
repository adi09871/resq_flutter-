import 'package:material_ui/material_ui.dart';

class ResQChatbotDialog extends StatefulWidget {
  const ResQChatbotDialog({super.key});

  @override
  State<ResQChatbotDialog> createState() => _ResQChatbotDialogState();
}

class _ResQChatbotDialogState extends State<ResQChatbotDialog> {
  final _messageController = TextEditingController();
  final List<(bool, String)> _messages = [
    (false, 'Hi! Ask about ambulance, police, fire, or basic first aid.'),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    final normalized = message.toLowerCase();
    final reply = _replyFor(normalized);
    setState(() {
      _messages
        ..add((true, message))
        ..add((false, reply));
      _messageController.clear();
    });
  }

  String _replyFor(String message) {
    if (message.contains('ambulance')) {
      return 'Call your local emergency number for an ambulance now.';
    }
    if (message.contains('police')) {
      return 'Contact your local emergency number for police assistance.';
    }
    if (message.contains('fire')) {
      return 'Move to a safe location and contact your local fire service.';
    }
    if (message.contains('first aid') || message.contains('first-aid')) {
      return 'For immediate danger, call emergency services. Follow dispatcher instructions.';
    }
    return 'For immediate danger, contact your local emergency services.';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ResQ assistant'),
      content: SizedBox(
        width: 420,
        height: 360,
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final (fromUser, text) = _messages[index];
                  return Align(
                    alignment:
                        fromUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 280),
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: fromUser
                            ? const Color(0xFFFFEBEE)
                            : const Color(0xFFF2F3F5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(text),
                    ),
                  );
                },
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: const InputDecoration(
                      hintText: 'Ask for emergency guidance',
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _sendMessage,
                  tooltip: 'Send',
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
