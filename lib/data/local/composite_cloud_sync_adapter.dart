import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_sync_hub/pyro_sync_hub.dart';
import 'package:pyro_sync_protocol/pyro_sync_protocol.dart';

/// Shared [SyncHub] instance for registering sync adapters and provider entities.
final syncHubProvider = Provider<SyncHub>((ref) => SyncHub());

/// Composite [SyncDataAdapter] aggregating multiple local [SyncDataAdapter]s.
class CompositeCloudSyncAdapter
    implements SyncDataAdapter<Map<String, dynamic>> {
  final List<SyncDataAdapter<Map<String, dynamic>>> adapters;

  CompositeCloudSyncAdapter(this.adapters);

  @override
  SyncModuleToken get moduleToken =>
      const SyncModuleToken('composite_local_sync');

  @override
  String get moduleId => moduleToken.id;

  @override
  String get providerId => moduleId;

  @override
  Future<List<Map<String, dynamic>>> readAll() async {
    final all = <Map<String, dynamic>>[];
    for (final adapter in adapters) {
      final items = await adapter.readAll();
      for (final item in items) {
        all.add(<String, dynamic>{
          '_module': adapter.moduleId,
          'data': adapter.toJson(item),
        });
      }
    }
    return all;
  }

  @override
  Future<void> overwriteAll(List<dynamic> items) async {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final raw in items) {
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      final module = map['_module'] as String?;
      final data = map['data'];
      if (module != null && data is Map) {
        grouped
            .putIfAbsent(module, () => <Map<String, dynamic>>[])
            .add(Map<String, dynamic>.from(data));
      }
    }

    for (final adapter in adapters) {
      final moduleItems = grouped[adapter.moduleId];
      if (moduleItems != null) {
        await adapter.overwriteAll(moduleItems);
      }
    }
  }

  @override
  Stream<Map<String, dynamic>> watchChanges() {
    final subscriptions = <StreamSubscription<Map<String, dynamic>>>[];
    late final StreamController<Map<String, dynamic>> controller;

    controller = StreamController<Map<String, dynamic>>.broadcast(
      onListen: () {
        for (final adapter in adapters) {
          subscriptions.add(
            adapter.watchChanges().listen(
              (event) {
                controller.add(<String, dynamic>{
                  '_module': adapter.moduleId,
                  'data': adapter.toJson(event),
                });
              },
              onError: (Object error, StackTrace stackTrace) {
                debugPrint(
                  '[CompositeCloudSyncAdapter] Stream error (${adapter.moduleId}): $error',
                );
                controller.addError(error, stackTrace);
              },
            ),
          );
        }
      },
      onCancel: () async {
        for (final sub in subscriptions) {
          await sub.cancel();
        }
        subscriptions.clear();
      },
    );

    return controller.stream;
  }

  @override
  Future<void> upsert(Map<String, dynamic> item) async {
    final module = item['_module'] as String?;
    final data = item['data'];
    final payload =
        data is Map ? Map<String, dynamic>.from(data) : Map<String, dynamic>.from(item);

    for (final adapter in adapters) {
      if (module == null || adapter.moduleId == module) {
        await adapter.upsert(adapter.fromJson(payload));
      }
    }
  }

  @override
  Map<String, dynamic> toJson(Map<String, dynamic> item) =>
      Map<String, dynamic>.from(item);

  @override
  Map<String, dynamic> fromJson(Map<String, dynamic> json) =>
      Map<String, dynamic>.from(json);
}
