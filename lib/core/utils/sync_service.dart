import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ConnectivityStatus { online, offline }

final connectivityProvider =
    StreamProvider<ConnectivityStatus>((ref) {
  return Connectivity()
      .onConnectivityChanged
      .map((results) => results.contains(ConnectivityResult.none) || results.isEmpty
          ? ConnectivityStatus.offline
          : ConnectivityStatus.online);
});

final isOnlineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider).maybeWhen(
    data: (s) => s == ConnectivityStatus.online,
    orElse: () => true,
  );
});

/// SyncQueue – queues write operations when offline and retries on reconnect
class SyncQueueService {
  static final List<_SyncOperation> _queue = [];
  static StreamSubscription? _sub;

  static void init(ProviderContainer container) {
    _sub = Connectivity().onConnectivityChanged.listen((results) {
      final isOnline = !results.contains(ConnectivityResult.none);
      if (isOnline && _queue.isNotEmpty) {
        _flushQueue();
      }
    });
  }

  static void enqueue(_SyncOperation op) {
    _queue.add(op);
  }

  static Future<void> _flushQueue() async {
    final toProcess = List<_SyncOperation>.from(_queue);
    _queue.clear();
    for (final op in toProcess) {
      try {
        await op.execute();
      } catch (e) {
        // Re-queue failed ops if retries remain
        if (op.retryCount < 3) {
          _queue.add(op.withIncrementedRetry());
        }
      }
    }
  }

  static void dispose() {
    _sub?.cancel();
  }
}

class _SyncOperation {
  final String id;
  final Future<void> Function() execute;
  final int retryCount;
  final DateTime queuedAt;

  _SyncOperation({
    required this.id,
    required this.execute,
    this.retryCount = 0,
    DateTime? queuedAt,
  }) : queuedAt = queuedAt ?? DateTime.now();

  _SyncOperation withIncrementedRetry() {
    return _SyncOperation(
      id: id,
      execute: execute,
      retryCount: retryCount + 1,
      queuedAt: queuedAt,
    );
  }
}
