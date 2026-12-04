# keychain

One owner for a generic password in the login keychain: `Keychain.Item(service:account:)`, with `read`, `write` and `remove`. The product `Keychain` holds the item and `Keychain.Error` on every platform. The product `Keychain Security` adds `read`, `write` and `remove` where Apple's Security framework exists, and re-exports `Keychain`; Security stays behind it. `Keychain.Item.Tool` reads through `/usr/bin/security` instead, for an item that tool created and so already trusts: no process reading it this way is asked for access, however often it is rebuilt.
