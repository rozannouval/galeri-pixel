import 'dart:async';

import 'glass.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';

class ShareBottomSheet extends StatelessWidget {
  const ShareBottomSheet({
    super.key,
    required this.session,
    required this.editMode,
    required this.starting,
    this.plannedAddress = '',
    required this.onEditChanged,
    required this.onStart,
    required this.onStop,
  });

  final ShareSession session;
  final bool editMode;
  final bool starting;
  final String plannedAddress;
  final ValueChanged<bool> onEditChanged;
  final VoidCallback onStart;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GlassPanel(
      sheet: true,
      radius: 30,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            GlassMode.of(context) ? 20 : 0,
            24,
            28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      session.isOnline ? 'Share Live aktif' : 'Share Live',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (session.isOnline) ...[
                if (session.mode.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      avatar: Icon(
                        session.mode == 'hotspot'
                            ? Icons.wifi_tethering_rounded
                            : Icons.wifi_rounded,
                        size: 18,
                        color: scheme.onSecondaryContainer,
                      ),
                      label: Text(
                        session.mode == 'hotspot'
                            ? 'Hotspot HP'
                            : 'Wi-Fi lokal',
                      ),
                      backgroundColor: scheme.secondaryContainer,
                      side: BorderSide.none,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          session.url,
                          style: textTheme.titleLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Salin alamat',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: session.url));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Alamat berhasil disalin.'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded),
                      ),
                    ],
                  ),
                ),
                if (session.direct.isNotEmpty &&
                    session.direct != session.url) ...[
                  const SizedBox(height: 10),
                  SelectableText(
                    'Alternatif: ${session.direct}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (session.qrBytes != null) ...[
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Image.memory(
                        session.qrBytes!,
                        width: 176,
                        height: 176,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  'PIN ${session.pin}',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium?.copyWith(
                    letterSpacing: 6,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 12),
                if (session.startedAtMs > 0) ...[
                  Center(
                    child: _LiveSessionTimer(
                      startedAtMs: session.startedAtMs,
                      durationMs: session.durationMs,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  '${session.write ? "Mode kelola. Buka Gapix untuk menyetujui perubahan." : "Hanya lihat dan unduh."} '
                  '${session.durationMs > 0 ? "Sesi berakhir otomatis setelah ${_fmtDurationLabel(session.durationMs)}." : "Sesi berakhir otomatis sesuai durasi pengaturan."}',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.tertiary,
                    foregroundColor: scheme.onTertiary,
                  ),
                  onPressed: onStop,
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Hentikan Share Live'),
                ),
              ] else ...[
                Text(
                  'Semua foto dan video yang diizinkan akan terlihat oleh siapa pun yang memasukkan PIN, termasuk tangkapan layar.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                if (plannedAddress.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.language_rounded,
                          color: scheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Alamat: $plannedAddress',
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                GlassPanel(
                  fallback: scheme.surfaceContainerHigh,
                  radius: 20,
                  child: SwitchListTile(
                    value: editMode,
                    onChanged: onEditChanged,
                    title: const Text('Izinkan kelola file'),
                    subtitle: const Text(
                      'Unggah, salin, pindah, ubah nama, atau hapus dari browser',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: scheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Gunakan Wi-Fi pribadi. Foto dan PIN dikirim lewat HTTP tanpa enkripsi.',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onTertiaryContainer,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (session.hasError) ...[
                  const SizedBox(height: 14),
                  Text(
                    session.url,
                    style: textTheme.bodyMedium?.copyWith(color: scheme.error),
                  ),
                ],
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: starting ? null : onStart,
                  icon: starting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: scheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.wifi_tethering_rounded),
                  label: Text(starting ? 'Memulai…' : 'Mulai Share Live'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _fmtDurationLabel(int ms) {
  final mins = (ms / 60000).round();
  if (mins < 60) return '$mins menit';
  final h = mins ~/ 60;
  final m = mins % 60;
  return m == 0 ? '$h jam' : '$h jam $m menit';
}

String _fmtClock(Duration d) {
  final safe = d.isNegative ? Duration.zero : d;
  final h = safe.inHours;
  final m = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

class _LiveSessionTimer extends StatefulWidget {
  const _LiveSessionTimer({
    required this.startedAtMs,
    required this.durationMs,
  });

  final int startedAtMs;
  final int durationMs;

  @override
  State<_LiveSessionTimer> createState() => _LiveSessionTimerState();
}

class _LiveSessionTimerState extends State<_LiveSessionTimer> {
  Timer? _timer;
  late int _nowMs = DateTime.now().millisecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _nowMs = DateTime.now().millisecondsSinceEpoch);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final elapsed = Duration(
      milliseconds: (_nowMs - widget.startedAtMs).clamp(0, 86400000 * 7),
    );
    final remaining = widget.durationMs > 0
        ? Duration(
            milliseconds:
                (widget.durationMs - elapsed.inMilliseconds).clamp(
                  0,
                  widget.durationMs,
                ),
          )
        : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule_rounded,
            size: 16,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              remaining != null
                  ? 'Aktif ${_fmtClock(elapsed)} · Sisa ${_fmtClock(remaining)}'
                  : 'Aktif ${_fmtClock(elapsed)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
