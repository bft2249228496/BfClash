import 'dart:io';

import 'package:flutter/foundation.dart';

import 'proxy_command.dart';

const _networksetup = '/usr/sbin/networksetup';

class MacosProxy {
  final ProxyCommandRunner _commandRunner;
  final Map<String, _ProxyLease> _leases = {};
  Future<void> _pending = Future.value();

  MacosProxy({required ProxyCommandRunner commandRunner})
    : _commandRunner = commandRunner;

  Future<bool> start(int port, List<String> bypassDomain) =>
      _enqueue(() => _start(port, bypassDomain));

  Future<bool> stop() => _enqueue(_stop);

  Future<bool> _enqueue(Future<bool> Function() action) {
    final operation = _pending.then((_) => action());
    _pending = operation.then<void>((_) {}, onError: (_, _) {});
    return operation;
  }

  Future<bool> _start(int port, List<String> bypassDomain) async {
    final services = await _networkServices();
    if (services.isEmpty || (_leases.isEmpty && !await _systemProxyIsIdle())) {
      return false;
    }
    final leases = <String, _ProxyLease>{};
    for (final service in services) {
      final previous = _leases[service];
      final states = await _readProxyStates(service);
      if (states == null ||
          states.any((state) => state.enabled && !state.matches(previous))) {
        return false;
      }
      final bypass = await _readBypassDomains(service);
      if (bypass == null) return false;
      leases[service] = _ProxyLease(
        port,
        previous != null && listEquals(bypass, previous.appliedBypass)
            ? previous.originalBypass
            : bypass,
        List.unmodifiable(bypassDomain),
      );
    }
    for (final entry in leases.entries) {
      final oldLease = _leases[entry.key];
      // A port change can fail after networksetup updates only one protocol.
      if (oldLease != null && oldLease.port != port) {
        if (!await _release(entry.key, oldLease)) return false;
        _leases.remove(entry.key);
      }
      _leases[entry.key] = entry.value;
      final applied = await _commandRunner.run(
        MacosProxyCommands.buildStart(entry.key, port, bypassDomain),
      );
      if (!applied) {
        await _stop();
        return false;
      }
    }
    return true;
  }

  Future<bool> _stop() async {
    for (final entry in _leases.entries.toList()) {
      if (await _release(entry.key, entry.value)) {
        _leases.remove(entry.key);
      }
    }
    return _leases.isEmpty;
  }

  Future<bool> _release(String service, _ProxyLease lease) async {
    final states = await _readProxyStates(service);
    if (states == null) return false;
    final commands = [
      for (final state in states)
        if (state.enabled && state.matches(lease))
          ProxyCommand(_networksetup, [state.kind.stop, service, 'off']),
    ];
    final bypass = await _readBypassDomains(service);
    if (bypass == null) return false;
    if (listEquals(bypass, lease.appliedBypass) &&
        !listEquals(bypass, lease.originalBypass) &&
        !states.any((state) => state.enabled && !state.matches(lease))) {
      commands.add(
        MacosProxyCommands.buildProxyBypass(service, lease.originalBypass),
      );
    }
    return commands.isEmpty || await _commandRunner.run(commands);
  }

  Future<List<_ProxyState>?> _readProxyStates(String service) async {
    final states = <_ProxyState>[];
    for (final kind in _ProxyKind.values) {
      final output = await _read(kind.query, service);
      final enabled = RegExp(
        r'^Enabled: (Yes|No)$',
        multiLine: true,
      ).firstMatch(output ?? '');
      if (output == null || enabled == null) return null;
      final server = RegExp(
        r'^Server: (.*)$',
        multiLine: true,
      ).firstMatch(output);
      final port = RegExp(r'^Port: (.*)$', multiLine: true).firstMatch(output);
      states.add(
        _ProxyState(
          kind,
          enabled.group(1) == 'Yes',
          server?.group(1),
          int.tryParse(port?.group(1) ?? ''),
        ),
      );
    }
    return states;
  }

  Future<List<String>?> _readBypassDomains(String service) async {
    final output = await _read('-getproxybypassdomains', service);
    if (output == null) return null;
    if (output.startsWith("There aren't any ") || output.isEmpty) return [];
    return output
        .split('\n')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
  }

  Future<String?> _read(String command, String service) async {
    try {
      final result = await _commandRunner.process(_networksetup, [
        command,
        service,
      ]);
      return result.exitCode == 0 ? result.stdout.toString().trim() : null;
    } on ProcessException {
      return null;
    }
  }

  Future<bool> _systemProxyIsIdle() async {
    try {
      final result = await _commandRunner.process('/usr/sbin/scutil', [
        '--proxy',
      ]);
      if (result.exitCode != 0) return false;
      final enabled = RegExp(
        r'^\s*(HTTP|HTTPS|SOCKS|ProxyAutoConfig|ProxyAutoDiscovery)Enable\s*:\s*1\s*$',
        multiLine: true,
      );
      return !enabled.hasMatch(result.stdout.toString());
    } on ProcessException {
      return false;
    }
  }

  Future<List<String>> _networkServices() async {
    try {
      final result = await _commandRunner.process(_networksetup, [
        '-listallnetworkservices',
      ]);
      if (result.exitCode != 0) {
        return [];
      }
      return MacosProxyCommands.parseNetworkServices(result.stdout.toString());
    } on ProcessException {
      return [];
    }
  }
}

class MacosProxyCommands {
  static List<ProxyCommand> buildStart(
    String service,
    int port,
    List<String> bypassDomain,
  ) {
    return [
      ProxyCommand(_networksetup, [
        '-setwebproxy',
        service,
        proxyHost,
        '$port',
      ]),
      ProxyCommand(_networksetup, [
        '-setsecurewebproxy',
        service,
        proxyHost,
        '$port',
      ]),
      ProxyCommand(_networksetup, [
        '-setsocksfirewallproxy',
        service,
        proxyHost,
        '$port',
      ]),
      buildProxyBypass(service, bypassDomain),
      ProxyCommand(_networksetup, ['-setwebproxystate', service, 'on']),
      ProxyCommand(_networksetup, ['-setsecurewebproxystate', service, 'on']),
      ProxyCommand(_networksetup, [
        '-setsocksfirewallproxystate',
        service,
        'on',
      ]),
    ];
  }

  static ProxyCommand buildProxyBypass(
    String service,
    List<String> bypassDomain,
  ) {
    return ProxyCommand(_networksetup, [
      '-setproxybypassdomains',
      service,
      if (bypassDomain.isEmpty) 'Empty' else ...bypassDomain,
    ]);
  }

  static List<String> parseNetworkServices(String stdout) {
    return stdout
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .where((line) => !line.startsWith('*'))
        .where((line) => !line.startsWith('An asterisk '))
        .toList();
  }
}

enum _ProxyKind {
  web('-getwebproxy', '-setwebproxystate'),
  secureWeb('-getsecurewebproxy', '-setsecurewebproxystate'),
  socks('-getsocksfirewallproxy', '-setsocksfirewallproxystate'),
  pac('-getautoproxyurl', '');

  const _ProxyKind(this.query, this.stop);

  final String query;
  final String stop;
}

class _ProxyState {
  const _ProxyState(this.kind, this.enabled, this.server, this.port);

  final _ProxyKind kind;
  final bool enabled;
  final String? server;
  final int? port;

  bool matches(_ProxyLease? lease) =>
      lease != null &&
      kind.stop.isNotEmpty &&
      server == proxyHost &&
      port == lease.port;
}

class _ProxyLease {
  const _ProxyLease(this.port, this.originalBypass, this.appliedBypass);

  final int port;
  final List<String> originalBypass;
  final List<String> appliedBypass;
}
