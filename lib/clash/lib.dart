import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';

import 'generated/clash_ffi.dart';
import 'interface.dart';

class ClashLib extends ClashHandlerInterface with AndroidClashInterface {
  static ClashLib? _instance;
  final ClashFFI _clashFFI;
  final _receiverPort = ReceivePort();

  ClashLib._internal()
    : _clashFFI = ClashFFI(DynamicLibrary.open('libmeta.so')) {
    _clashFFI.initNativeApiBridge(NativeApi.initializeApiDLData);
    _receiverPort.listen((message) {
      if (message is String) {
        handleResultMessage(message);
      }
    });
    if (!globalState.isService) {
      _clashFFI.attachMessagePort(_receiverPort.sendPort.nativePort);
    }
  }

  factory ClashLib() => _instance ??= ClashLib._internal();

  @override
  Future<bool> preload() async => true;

  @override
  bool destroy() => true;

  @override
  void reStart() {}

  @override
  Object? sendMessage(String message) {
    final messageChar = message.toNativeUtf8().cast<Char>();
    try {
      _clashFFI.invokeAction(messageChar, _receiverPort.sendPort.nativePort);
    } finally {
      malloc.free(messageChar);
    }
    return null;
  }

  // @override
  // Future<bool> stopTun() {
  //   return invoke<bool>(
  //     method: ActionMethod.stopTun,
  //   );
  // }

  @override
  Future<AndroidVpnOptions?> getAndroidVpnOptions() async {
    final res = await invoke<String>(method: ActionMethod.getAndroidVpnOptions);
    if (res.isEmpty) return null;
    return AndroidVpnOptions.fromJson(json.decode(res) as Map<String, Object?>);
  }

  @override
  Future<bool> updateDns(String value) {
    return invoke<bool>(method: ActionMethod.updateDns, data: value);
  }

  @override
  Future<DateTime?> getRunTime() async {
    final runTimeString = await invoke<String>(method: ActionMethod.getRunTime);
    if (runTimeString.isEmpty) return null;
    return DateTime.fromMillisecondsSinceEpoch(int.parse(runTimeString));
  }

  @override
  Future<String> getCurrentProfileName() {
    return invoke<String>(method: ActionMethod.getCurrentProfileName);
  }
}

class ClashLibHandler {
  static ClashLibHandler? _instance;

  late final ClashFFI clashFFI;

  late final DynamicLibrary lib;

  ClashLibHandler._internal() {
    lib = DynamicLibrary.open('libmeta.so');
    clashFFI = ClashFFI(lib);
    clashFFI.initNativeApiBridge(NativeApi.initializeApiDLData);
  }

  factory ClashLibHandler() {
    _instance ??= ClashLibHandler._internal();
    return _instance!;
  }

  Future<String> invokeAction(String actionParams) {
    final completer = Completer<String>();
    final receiver = ReceivePort();
    receiver.listen((message) {
      if (!completer.isCompleted) {
        completer.complete(message as String);
        receiver.close();
      }
    });
    final actionParamsChar = actionParams.toNativeUtf8().cast<Char>();
    clashFFI.invokeAction(actionParamsChar, receiver.sendPort.nativePort);
    malloc.free(actionParamsChar);
    return completer.future;
  }

  Future<void> freeOSMemory() async {
    final action = Action(
      id: '${ActionMethod.forceGc.name}#${utils.id}',
      method: ActionMethod.forceGc,
      data: 'true',
    );
    await invokeAction(json.encode(action));
  }

  Future<void> exportConfig(
    String id,
    String output, {
    String? ageSecretKey,
    String? providersPath,
  }) async {
    final action = Action(
      id: '${ActionMethod.exportConfig.name}#${utils.id}',
      method: ActionMethod.exportConfig,
      data: json.encode({
        'path': await appPath.getProfilePath(id),
        'age-secret-key': ageSecretKey ?? '',
        'output': output,
        'expand-providers': providersPath != null,
        'providers-path': providersPath ?? '',
      }),
    );
    final result = decodeActionResult(await invokeAction(json.encode(action)))
        ?.toResult;
    if (result == null) {
      throw 'Invalid core result';
    }
    if (result.isError) {
      throw result.message;
    }
  }

  void attachMessagePort(int messagePort) {
    clashFFI.attachMessagePort(messagePort);
  }

  void updateDns(String dns) {
    final dnsChar = dns.toNativeUtf8().cast<Char>();
    clashFFI.updateDns(dnsChar);
    malloc.free(dnsChar);
  }

  void setState(CoreState state) {
    final stateChar = json.encode(state).toNativeUtf8().cast<Char>();
    clashFFI.setState(stateChar);
    malloc.free(stateChar);
  }

  String getCurrentProfileName() {
    final currentProfileRaw = clashFFI.getCurrentProfileName();
    final currentProfile = currentProfileRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(currentProfileRaw);
    return currentProfile;
  }

  AndroidVpnOptions getAndroidVpnOptions() {
    final vpnOptionsRaw = clashFFI.getAndroidVpnOptions();
    final vpnOptions = json.decode(vpnOptionsRaw.cast<Utf8>().toDartString());
    clashFFI.freeCString(vpnOptionsRaw);
    return AndroidVpnOptions.fromJson(vpnOptions as Map<String, Object?>);
  }

  Traffic getTraffic() {
    final trafficRaw = clashFFI.getTraffic();
    final trafficString = trafficRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(trafficRaw);
    if (trafficString.isEmpty) return Traffic();
    return Traffic.fromMap(json.decode(trafficString) as Map<String, dynamic>);
  }

  Traffic getTotalTraffic(bool value) {
    final trafficRaw = clashFFI.getTotalTraffic();
    final trafficString = trafficRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(trafficRaw);
    if (trafficString.isEmpty) return Traffic();
    return Traffic.fromMap(json.decode(trafficString) as Map<String, dynamic>);
  }

  Future<bool> startListener() async {
    clashFFI.startListener();
    return true;
  }

  Future<bool> stopListener() async {
    clashFFI.stopListener();
    return true;
  }

  DateTime? getRunTime() {
    final runTimeRaw = clashFFI.getRunTime();
    final runTimeString = runTimeRaw.cast<Utf8>().toDartString();
    clashFFI.freeCString(runTimeRaw);
    if (runTimeString.isEmpty) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(int.parse(runTimeString));
  }

  bool startTun(int fd) {
    return clashFFI.startTUN(fd, nullptr) != 0;
  }

  void stopTun() {
    clashFFI.stopTun();
  }

  int listenTunBridge(String sockPath) {
    try {
      final listenPtr = lib.lookup<NativeFunction<Int Function(Pointer<Utf8>)>>(
        'listenTunBridge',
      );
      final listenFn = listenPtr.asFunction<int Function(Pointer<Utf8>)>();
      return using((arena) {
        final pathChar = sockPath.toNativeUtf8(allocator: arena);
        return listenFn(pathChar);
      });
    } catch (e) {
      commonPrint.log('listenTunBridge error: $e');
      return -1;
    }
  }

  Future<Map<String, dynamic>> getConfig(
    String id, {
    String? ageSecretKey,
    List<String> disabledGroups = const [],
    bool snippet = false,
  }) async {
    final path = await appPath.getProfilePath(id);
    final params = {
      'path': path,
      'age-secret-key': ageSecretKey ?? '',
      'disabled-groups': disabledGroups,
      'snippet': snippet,
    };
    return using((arena) {
      final pathChar = json
          .encode(params)
          .toNativeUtf8(allocator: arena)
          .cast<Char>();
      final configRaw = clashFFI.getConfig(pathChar);
      if (configRaw == nullptr) return <String, dynamic>{};
      try {
        final configString = configRaw.cast<Utf8>().toDartString();
        final decoded = json.decode(configString);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
        return <String, dynamic>{};
      } finally {
        clashFFI.freeCString(configRaw);
      }
    });
  }

}

ClashLib? get clashLib => system.isAndroid ? ClashLib() : null;

ClashLibHandler? get clashLibHandler =>
    system.isAndroid && globalState.isService ? ClashLibHandler() : null;
