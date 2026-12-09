import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/social_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';

final FutureProviderFamily<Result<List<ChatMessage>>, String>
_messagesProvider = FutureProvider.autoDispose
    .family<Result<List<ChatMessage>>, String>(
      (ref, id) => ref.watch(socialServiceProvider).messages(id),
    );

/// Chat with a friend (P7), in German with Papo's calm corrections. Adults
/// only, with report and block always one tap away («أمان الرسايل»).
class ChatScreen extends ConsumerStatefulWidget {
  const new({required this.friendId, super.key});

  final String friendId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _draft = TextEditingController();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _draft.text.trim();
    if (text.isEmpty) return;
    _draft.clear();
    final r = await ref.read(socialServiceProvider).send(widget.friendId, text);
    if (!mounted) return;
    if (r is Err<ChatMessage>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failureMessage(AppLocalizations.of(context), r.failure),
          ),
        ),
      );
    }
    ref.invalidate(_messagesProvider(widget.friendId));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final adult =
        ref.watch(profileControllerProvider).value?.adultConfirmed ?? false;
    final social = ref.read(socialServiceProvider);
    return Scaffold(
      appBar: PapoTopBar(
        title: l.socialChat,
        onBack: () => context.pop(),
        actions: [
          PopupMenuButton<String>(
            tooltip: l.chatMore,
            onSelected: (v) async {
              if (v == 'report') await social.report(widget.friendId);
              if (v == 'block') await social.block(widget.friendId);
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l.chatThanks)));
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'report', child: Text(l.chatReport)),
              PopupMenuItem(value: 'block', child: Text(l.chatBlock)),
            ],
          ),
        ],
      ),
      body: !adult
          ? Padding(
              padding: EdgeInsetsDirectional.all(m.space5),
              child: Column(
                children: [
                  Text(l.chatAdultOnly, style: text.bodyLarge),
                  SizedBox(height: m.space3),
                  PapoButton(
                    label: l.chatIamAdult,
                    onPressed: () => ref
                        .read(profileControllerProvider.notifier)
                        .change((p) => p.copyWith(adultConfirmed: true)),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.all(m.space3),
                  child: Text(
                    l.chatRules,
                    style: text.bodySmall?.copyWith(color: c.inkMuted),
                  ),
                ),
                Expanded(
                  child: switch (ref.watch(
                    _messagesProvider(widget.friendId),
                  )) {
                    AsyncValue(value: Ok(value: final list)) =>
                      ListView.builder(
                        reverse: true,
                        padding: EdgeInsetsDirectional.all(m.space3),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final msg = list[list.length - 1 - i];
                          return Align(
                            alignment: msg.fromMe
                                ? AlignmentDirectional.centerStart
                                : AlignmentDirectional.centerEnd,
                            child: Container(
                              margin: EdgeInsetsDirectional.only(
                                bottom: m.space2,
                              ),
                              padding: EdgeInsetsDirectional.all(m.space3),
                              decoration: BoxDecoration(
                                color: msg.fromMe ? c.brandSoft : c.card,
                                borderRadius: BorderRadius.circular(
                                  m.radiusSmall,
                                ),
                                border: Border.all(color: c.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GermanText(msg.text, style: text.bodyLarge),
                                  if (msg.correction case final fix?)
                                    Text(
                                      l.chatPapoFix(fix),
                                      style: text.bodySmall?.copyWith(
                                        color: c.correctInk,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    AsyncValue(value: Err(:final failure)) => Center(
                      child: Text(
                        failureMessage(l, failure),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsetsDirectional.all(m.space2),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _draft,
                            textDirection: TextDirection.ltr,
                            decoration: InputDecoration(
                              labelText: l.chatWriteGerman,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _send,
                          tooltip: l.chatSend,
                          icon: PapoIcon(PapoIcons.send, color: c.brand),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
