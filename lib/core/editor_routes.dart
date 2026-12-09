import 'package:flutter/material.dart';

// A popped route can still paint its exit animation. Keep controllers alive
// until Flutter has removed its overlay entries and disposed the route.
Future<T?> showEditorSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool showDragHandle = false,
  bool useSafeArea = false,
}) async {
  ModalRoute<dynamic>? route;
  final result = await showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    showDragHandle: showDragHandle,
    useSafeArea: useSafeArea,
    builder: (sheetContext) {
      route = ModalRoute.of(sheetContext);
      return builder(sheetContext);
    },
  );
  await route?.completed;
  return result;
}

Future<T?> showEditorDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) async {
  ModalRoute<dynamic>? route;
  final result = await showDialog<T>(
    context: context,
    builder: (dialogContext) {
      route = ModalRoute.of(dialogContext);
      return builder(dialogContext);
    },
  );
  await route?.completed;
  return result;
}
