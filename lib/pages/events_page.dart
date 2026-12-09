import '../core/locale.dart';
import '../core/device_files.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../widgets/common.dart';
import '../widgets/editors.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({required this.store, super.key});
  final AppStore store;
  @override State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  String filter = 'all';
  @override Widget build(BuildContext context) => AnimatedBuilder(animation: widget.store, builder: (context, _) {
    final events = widget.store.events.where((e) => filter == 'all' || e.kind == filter).toList()
      ..sort((a,b) { final dates = a.date.compareTo(b.date); return dates == 0 ? a.start.compareTo(b.start) : dates; });
    return Scaffold(
      appBar: AppBar(title: Text(tr('رویدادها', "Events"))),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => showEventEditor(context, widget.store), icon: const Icon(Icons.add), label: Text(tr('رویداد جدید', "New event"))),
      body: Column(children: [
        SizedBox(height: 62, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(20, 6, 20, 6), children: [
          for (final option in [('all', tr('همه', "All")), ...eventKinds.entries.map((e)=>(e.key,e.value))])
            Padding(padding: const EdgeInsets.only(left: 8), child: ChoiceChip(label: Text(option.$2), selected: filter == option.$1, onSelected: (_) => setState(() => filter = option.$1))),
        ])),
        Expanded(child: events.isEmpty ? EmptyState(title: tr('رویدادی ثبت نشده است', "No events yet"), icon: Icons.event_busy) : ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          itemCount: events.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final e = events[i];
            return ContentCard(onTap: () => showEventEditor(context, widget.store, existing: e), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.indigo.withValues(alpha: .09), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.event_note, color: AppColors.indigo)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e.title, style: Theme.of(context).textTheme.titleMedium), Text(eventKinds[e.kind] ?? e.kind, style: Theme.of(context).textTheme.bodySmall)])),
                PopupMenuButton<String>(onSelected: (v) async {
                  if (v == 'edit') showEventEditor(context, widget.store, existing: e);
                  if (v == 'delete' && await confirmDelete(context, e.title)) widget.store.removeEvent(e.id);
                }, itemBuilder: (_) => [PopupMenuItem(value: 'edit', child: Text(tr('ویرایش', "Edit"))), PopupMenuItem(value: 'delete', child: Text(tr('حذف', "Delete")))]),
              ]),
              if(DeviceFiles.imageBytes(e.poster)!=null) Padding(padding:const EdgeInsets.only(top:12), child:ClipRRect(borderRadius:BorderRadius.circular(12),child:Image.memory(DeviceFiles.imageBytes(e.poster)!,height:120,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image)))),
              const SizedBox(height: 14),
              Wrap(spacing: 14, runSpacing: 6, children: [
                _Detail(icon: Icons.calendar_today, value: dateText(e.date)),
                _Detail(icon: Icons.access_time, value: '${clockTime(e.start)} – ${clockTime(e.end)}'),
                if (e.location.isNotEmpty) _Detail(icon: Icons.location_on_outlined, value: e.location),
              ]),
              if(e.organizer.isNotEmpty) Text(tr('برگزارکننده: ${e.organizer}', "Organizer: ${e.organizer}")),
              if (e.notes.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(e.notes, style: Theme.of(context).textTheme.bodySmall)),
            ]));
          },
        )),
      ]),
    );
  });
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.value});
  final IconData icon;
  final String value;
  @override Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 16, color: AppColors.muted), const SizedBox(width: 4), Text(value, style: Theme.of(context).textTheme.bodySmall)]);
}
