# keychain

One owner for a generic password in the login keychain: Keychain.Item(service:account:), with read, write and remove.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/keychain", branch: "main")`
- `.product(name: "Keychain", package: "keychain")`
- `.product(name: "Keychain Security", package: "keychain")`
- `.product(name: "Keychain Process", package: "keychain")`, which needs `traits: ["Process"]` on the `.package` line

## Products

- `Keychain` (library)
- `Keychain Security` (library)
- `Keychain Process` (library)

## Traits

- `Process`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Keychain

- `Keychain` (enum)
- `Keychain.Error` (enum)
- `Keychain.Item` (struct)
