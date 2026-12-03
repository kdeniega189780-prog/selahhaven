import 'package:flutter/material.dart';

import 'models/room.dart';
import 'services/room_service.dart';
import 'theme.dart';

class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  // The page needs search/filter state, so the screen lives in _RoomsView.
  @override
  Widget build(BuildContext context) => const _RoomsView();
}

class _RoomsView extends StatefulWidget {
  const _RoomsView();

  @override
  State<_RoomsView> createState() => _RoomsViewState();
}

class _RoomsViewState extends State<_RoomsView> {
  static const _roomImages = <int, String>{
    1: 'assets/rooms/room1.jpg',
    2: 'assets/rooms/room2.jpg',
    3: 'assets/rooms/room3.jpg',
    4: 'assets/rooms/room4.webp',
    5: 'assets/rooms/room5.jpg',
  };

  final _service = RoomService.instance;
  late final Stream<List<Room>> _stream = _service.watchRooms();

  String _query = '';
  int _filter = 0; // 0 All, 1 Occupied, 2 Available
  List<Room> _rooms = []; // latest rooms from Firestore (for duplicate check)

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // -------------------------------------------------------------------------
  // CREATE + UPDATE: one bottom sheet used for both
  // -------------------------------------------------------------------------
  Future<void> _openForm({Room? room}) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: room?.name ?? '');
    final rate = TextEditingController(text: room?.rate.toString() ?? '');
    final editing = room != null;
    bool occupied = room?.occupied ?? false;
    bool saving = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Future<void> save() async {
            if (!formKey.currentState!.validate()) return;
            setSheet(() {
              saving = true;
              error = null;
            });

            final data = Room(
              id: room?.id ?? '',
              name: name.text.trim(),
              rate: int.parse(rate.text.replaceAll(',', '').trim()),
              occupied: occupied,
            );

            try {
              if (editing) {
                await _service.updateRoom(data);
              } else {
                await _service.addRoom(data);
              }
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              _snack(editing ? 'Room updated' : 'Room added');
            } catch (e) {
              if (!ctx.mounted) return;
              setSheet(() {
                saving = false;
                error = roomErrorMessage(e);
              });
            }
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: SH.line,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                editing ? 'Edit room' : 'Add room',
                                style: SH.serif(24, weight: FontWeight.w900),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Set the name, monthly rate and status.',
                                style: TextStyle(fontSize: 12, color: SH.muted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: saving ? null : () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    SHField(
                      label: 'Room name',
                      hint: 'e.g. Room 6',
                      controller: name,
                      capitalization: TextCapitalization.words,
                      validator: (v) {
                        final value = v?.trim() ?? '';
                        if (value.isEmpty) return 'Enter a room name';
                        if (value.length > 30) return 'Max 30 characters';
                        final duplicate = _rooms.any(
                          (r) =>
                              r.id != room?.id &&
                              r.name.toLowerCase() == value.toLowerCase(),
                        );
                        if (duplicate) return 'This room already exists';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    SHField(
                      label: 'Monthly rate (₱)',
                      hint: 'e.g. 3500',
                      controller: rate,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final value = (v ?? '').replaceAll(',', '').trim();
                        if (value.isEmpty) return 'Enter the monthly rate';
                        final n = int.tryParse(value);
                        if (n == null) return 'Numbers only';
                        if (n <= 0) return 'Rate must be more than 0';
                        if (n > 1000000) return 'Rate is too high';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: occupied,
                      onChanged: saving
                          ? null
                          : (v) => setSheet(() => occupied = v),
                      activeThumbColor: SH.primary,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Occupied',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        occupied ? 'A tenant is staying here' : 'Open for rent',
                        style: const TextStyle(fontSize: 11, color: SH.muted),
                      ),
                    ),

                    if (error != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: SH.errBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 16,
                              color: SH.errFg,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                error!,
                                style: const TextStyle(
                                  color: SH.errFg,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SHButton(
                            label: 'Cancel',
                            soft: true,
                            onPressed: saving ? null : () => Navigator.pop(ctx),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SHButton(
                            label: saving ? 'Saving...' : 'Save',
                            icon: saving ? null : Icons.check,
                            onPressed: saving ? null : save,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    name.dispose();
    rate.dispose();
  }

  // -------------------------------------------------------------------------
  // DELETE (with confirmation)
  // -------------------------------------------------------------------------
  Future<void> _delete(Room room) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete room?'),
        content: Text(
          '${room.name} will be permanently removed. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: SH.errFg),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _service.deleteRoom(room.id);
      _snack('${room.name} deleted');
    } catch (e) {
      _snack(roomErrorMessage(e));
    }
  }

  Future<void> _seed() async {
    try {
      await _service.seedSamples();
      _snack('Sample rooms added');
    } catch (e) {
      _snack(roomErrorMessage(e));
    }
  }

  // -------------------------------------------------------------------------
  // One room card
  // -------------------------------------------------------------------------
  Widget _roomCard(Room room) {
    final number = RegExp(r'\d+').firstMatch(room.name)?.group(0);
    final image = number == null ? null : _roomImages[int.tryParse(number)];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SHCard(
        padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
        onTap: () => _openForm(room: room),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: image == null
                  ? Container(
                      width: 52,
                      height: 52,
                      color: SH.soft,
                      child: const Icon(Icons.bed, color: SH.primary),
                    )
                  : Image.asset(
                      image,
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 52,
                        height: 52,
                        color: SH.soft,
                        child: const Icon(Icons.bed, color: SH.primary),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      text: SH.peso(room.rate),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: SH.primary,
                      ),
                      children: const [
                        TextSpan(
                          text: ' / month',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            color: SH.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SHPill(
              room.occupied ? 'Occupied' : 'Available',
              kind: room.occupied ? PillKind.neutral : PillKind.good,
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 20, color: SH.muted),
              onSelected: (v) {
                if (v == 'edit') _openForm(room: room);
                if (v == 'delete') _delete(room);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: SH.errFg)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // READ: live list from Firestore
  // -------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return SHScaffold(
      title: 'Rooms',
      subtitle: 'A space for every restful stay.',
      navKey: 'rooms',
      action: IconButton(
        icon: const Icon(Icons.add, color: SH.ink),
        tooltip: 'Add room',
        onPressed: () => _openForm(),
      ),
      body: StreamBuilder<List<Room>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  roomErrorMessage(snap.error!),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: SH.errFg),
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: SH.primary),
            );
          }

          final all = snap.data!;
          _rooms = all;

          final list = all.where((r) {
            final matchesText = r.name.toLowerCase().contains(
              _query.toLowerCase(),
            );
            final matchesFilter =
                _filter == 0 || (_filter == 1 ? r.occupied : !r.occupied);
            return matchesText && matchesFilter;
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SHSearch(
                hint: 'Search rooms',
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              SHFilters(
                options: const ['All rooms', 'Occupied', 'Available'],
                selected: _filter,
                onSelected: (i) => setState(() => _filter = i),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Room listings',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    '${all.length} rooms',
                    style: const TextStyle(fontSize: 10, color: SH.muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (all.isEmpty) ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 24, 24, 12),
                  child: Center(
                    child: Text('No rooms yet. Add your first room.'),
                  ),
                ),
                SHButton(
                  label: 'Add sample rooms',
                  icon: Icons.auto_awesome,
                  soft: true,
                  onPressed: _seed,
                ),
              ] else if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No rooms found')),
                ),

              for (final room in list) _roomCard(room),

              const SizedBox(height: 6),
              const Center(
                child: Text(
                  'Tap a room to edit. Use ⋮ to delete.',
                  style: TextStyle(fontSize: 10, color: SH.muted),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
