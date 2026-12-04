import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/widgets/widgets.dart';
import 'room_controller.dart';

Future<void> showJoinCodeSheet(
  BuildContext context,
  WidgetRef ref, {
  String? initialCode,
}) {
  final controller = TextEditingController(text: initialCode ?? '');
  ref.read(roomControllerProvider.notifier).clearError();

  return showAppBottomSheet<void>(
    context: context,
    title: 'Join with code',
    child: Consumer(
      builder: (sheetContext, ref, _) {
        final roomFlow = ref.watch(roomControllerProvider);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCodeInput(
              controller: controller,
              errorText: roomFlow.errorMessage,
              enabled: !roomFlow.isLoading,
              onChanged: (_) =>
                  ref.read(roomControllerProvider.notifier).clearError(),
              onSubmitted: (_) =>
                  _submitJoin(sheetContext, ref, controller.text),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Join room',
              isLoading: roomFlow.isLoading,
              expanded: true,
              onPressed: () => _submitJoin(sheetContext, ref, controller.text),
            ),
          ],
        );
      },
    ),
  ).whenComplete(controller.dispose);
}

Future<void> _submitJoin(
  BuildContext context,
  WidgetRef ref,
  String rawCode,
) async {
  final room = await ref
      .read(roomControllerProvider.notifier)
      .joinRoom(rawCode);
  if (room != null && context.mounted) {
    Navigator.of(context).pop();
    context.go('${AppRoutes.gameBase}/${room.code}');
  }
}
