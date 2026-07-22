import 'package:flutter/material.dart';
import 'package:offline_notes/core/services/sync_service.dart';

class NoteSyncIndicator extends StatelessWidget {
  final SyncStatus status;
  final double size;

  const NoteSyncIndicator({Key? key, this.status = SyncStatus.synced, this.size = 16}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (status == SyncStatus.synced) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green.shade400),
        child: Icon(Icons.check, size: size * 0.7, color: Colors.white),
      );
    }

    if (status == SyncStatus.pending || status == SyncStatus.syncing) {
      return SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary)),
      );
    }

    if (status == SyncStatus.conflict) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.red.shade400),
        child: Icon(Icons.warning, size: size * 0.7, color: Colors.white),
      );
    }

    if (status == SyncStatus.offline) {
      return Icon(Icons.wifi_off, size: size, color: Colors.grey.shade500);
    }

    if (status == SyncStatus.error) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.orange.shade400),
        child: Icon(Icons.error, size: size * 0.7, color: Colors.white),
      );
    }

    return const SizedBox.shrink();
  }
}
