import 'package:material_ui/material_ui.dart';

class FolderOption {
  const FolderOption({required this.path, required this.count});

  final String path;
  final int count;

  String get name {
    final parts = path.split('/').where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? path : parts.last;
  }
}

/// Shows an M3 modal bottom sheet letting the user pick an existing folder
/// or create a new one under `Pictures/<nama>/`.
Future<String?> showMoveFolderSheet(
  BuildContext context, {
  required List<FolderOption> folders,
  required int itemCount,
  String? currentFolder,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => _MoveFolderSheet(
      folders: folders,
      itemCount: itemCount,
      currentFolder: currentFolder,
    ),
  );
}

class _MoveFolderSheet extends StatelessWidget {
  const _MoveFolderSheet({
    required this.folders,
    required this.itemCount,
    this.currentFolder,
  });

  final List<FolderOption> folders;
  final int itemCount;
  final String? currentFolder;

  Future<void> _createFolder(BuildContext context) async {
    final controller = TextEditingController();
    String? error;
    final created = await showDialog<String>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (dCtx, setLocal) => AlertDialog(
          title: const Text('Buat folder baru'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Contoh: Liburan',
              prefixText: 'Pictures/',
              errorText: error,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setLocal(() => error = null),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty ||
                    name.startsWith('.') ||
                    name.contains('/') ||
                    name.contains('\\') ||
                    name.contains('..')) {
                  setLocal(() => error = 'Nama folder tidak valid');
                  return;
                }
                Navigator.pop(dCtx, 'Pictures/$name/');
              },
              child: const Text('Buat & pindah'),
            ),
          ],
        ),
      ),
    );
    if (created != null && context.mounted) {
      Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final available = folders
        .where((f) => f.path != currentFolder && f.path != 'Lainnya/')
        .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.56,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pindahkan $itemCount item',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  'Pilih folder tujuan di penyimpanan perangkat',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: scheme.primaryContainer.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(
                Icons.create_new_folder_outlined,
                color: scheme.onPrimaryContainer,
              ),
              title: Text(
                'Buat folder baru…',
                style: TextStyle(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'Tersimpan di dalam Pictures/',
                style: TextStyle(color: scheme.onPrimaryContainer),
              ),
              onTap: () => _createFolder(context),
            ),
          ),
          const SizedBox(height: 14),
          if (available.isNotEmpty)
            Material(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < available.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 56,
                        endIndent: 16,
                        color: scheme.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ListTile(
                      leading: Icon(
                        Icons.folder_outlined,
                        color: scheme.primary,
                      ),
                      title: Text(available[i].name),
                      subtitle: Text(available[i].path),
                      trailing: Text(
                        '${available[i].count}',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      onTap: () => Navigator.of(context).pop(available[i].path),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
