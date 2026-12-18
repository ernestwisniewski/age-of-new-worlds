import 'dart:ffi' show Abi;

/// These fixtures were captured with the same archived painter on both hosts.
String archivedGolden(String name) => Abi.current() == Abi.macosArm64
    ? 'goldens/macos_arm64/$name'
    : 'goldens/$name';
