import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:flutter_rust_bridge_hooks/flutter_rust_bridge_hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    final workspaceDefines = input.userDefines['workspace_pubspec'];
    final workspaceBuildAssets = workspaceDefines is Map
        ? (workspaceDefines['defines'] is Map
              ? workspaceDefines['defines']['build_assets']
              : null)
        : null;
    final lookupCmd = Platform.isWindows ? 'where' : 'which';
    final hasRustup = () {
      try {
        return Process.runSync(lookupCmd, ['rustup']).exitCode == 0;
      } catch (_) {
        return false;
      }
    }();
    if (input.userDefines['build_assets'] == false ||
        workspaceBuildAssets == false ||
        !hasRustup) {
      stdout.writeln(
        'Skipping the Rust build: rustup unavailable or build_assets=false',
      );
      return;
    }
    await FlutterRustBridgeNativeAssetsBuilder(
      cratePath: 'rust',
      extraCargoEnvironmentVariables: _cargoEnvironment(input),
    ).run(input: input, output: output);
  });
}

Map<String, String> _cargoEnvironment(BuildInput input) {
  if (!input.config.buildCodeAssets) return const {};
  final target = input.config.code.targetOS;
  // Rust stripping can leave the dylib string table misaligned on macOS 27.
  if (target == OS.macOS) return const {'CARGO_PROFILE_RELEASE_STRIP': 'none'};
  if (target != OS.android) {
    return const {};
  }
  // rquickjs bindgen needs libclang; older Linux NDKs put it under lib64.
  final compiler = input.config.code.cCompiler?.compiler;
  if (compiler == null) {
    return const {};
  }
  final llvmRoot = File.fromUri(compiler).parent.parent;
  for (final name in const ['lib', 'lib64']) {
    final directory = Directory(
      '${llvmRoot.path}${Platform.pathSeparator}$name',
    );
    if (directory.existsSync() && directory.listSync().any(_isLibclang)) {
      return {'LIBCLANG_PATH': directory.path};
    }
  }
  throw StateError(
    'No libclang under ${llvmRoot.path} (lib or lib64); the NDK Flutter '
    'passed cannot run bindgen for rquickjs',
  );
}

bool _isLibclang(FileSystemEntity entity) {
  return entity.path.split(Platform.pathSeparator).last.startsWith('libclang.');
}
