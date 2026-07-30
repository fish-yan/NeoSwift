# ONTO NeoSwiftSDK integration

This directory is a source snapshot of
[`r3e-network/neo-swift-sdk`](https://github.com/r3e-network/neo-swift-sdk)
`v4.0.1` at commit `212add589c35a20abe3a00a3b5ca06eeb028a9cb`.

The upstream SDK vendors an internal package and module named `BigInt`. ONTO
already depends on `attaswift/BigInt`, whose `BigUInt` API is used throughout
the app. SwiftPM treats both packages as the same `bigint` identity and selects
only one of them, which makes either the SDK's `BInt` or ONTO's `BigUInt`
unavailable.

For this repository, the vendored SDK-only module is renamed to
`NeoSDKBigInt`. The changes are limited to package manifests, the internal
module directory, and `import NeoSDKBigInt` statements inside the upstream snapshot.

The snapshot also reverses contract parameters before Neo VM `PACK`. The VM
builds the argument array by popping the stack, so pushing parameters in their
original order made the last argument become the first. For NEP-17 transfers,
the trailing `data = nil` was therefore received as `from = null`. The local
regression test preserves the required reverse-stack ordering.

NeoVM `PUSHINT` operands use fixed-width, little-endian two's-complement
encoding. The upstream `padNumber` implementation left exact-width values in
`BInt`'s big-endian order. For example, 0.1 GAS (`10_000_000` smallest units)
was emitted as `00 98 96 80` and interpreted as negative. The local snapshot
always converts to little-endian before sign extension, with boundary-value
regression coverage.

`swift-scrypt` `1.0.2` and its `libscrypt` `v1.22` submodule are also kept
under `Vendor/SwiftScrypt`. This avoids requiring a new remote dependency
during ONTO's locked/offline Xcode builds. Their upstream license files are
preserved in the vendored directories.

When updating the snapshot, apply the same module isolation and validate both:

1. `NeoSwiftSDK` can build and derive the known v4.0.1 test account.
2. ONTO source files can still import `BigInt` and use `BigUInt`.
3. Contract parameters are pushed in reverse and packed into their original order.
4. Fixed-width integers remain little-endian and correctly sign-extended.
