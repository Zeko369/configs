# Helium Work on macOS

Helium Work is a separately signed copy of vendor Helium. macOS and Raycast
can target each browser by its bundle ID. Each uses its own data directory
and Keychain storage service.

| | Personal | Work |
|---|---|---|
| App | `/Applications/Helium.app` | `/Applications/Helium Work.app` |
| Bundle ID | `net.imput.helium` | `local.fran.helium.work` |
| Data root under `~/Library/Application Support` | `net.imput.helium` | `Helium Work App` |
| Keychain service | `Helium Storage Key` | `Helium Work OS Key` |

In Raycast, bind each entry under **Applications** and use **Toggle Visibility**
to hide the browser when it is in front. The initial setup used Caps Lock + W
for Personal and Caps Lock + ] for the Work test. Keep the Work bundle ID and
data root stable across rebuilds so the shortcut and existing profile carry over.

## Rebuild and sign

Start with an official [Helium macOS release](https://github.com/imputnet/helium-macos/releases).
The commands use the installed vendor app by default. Use `prepare --source`
to select another copy of the official app. The Work build requires a fresh
rebuild when you update the vendor version.

For signing, install an Apple **Developer ID Application** certificate and its
matching private key in the login Keychain. See Apple’s
[certificate setup](https://developer.apple.com/help/account/certificates/create-developer-id-certificates/).
Apple Development signing was enough to run the early local build, but its
1Password integration stalled at browser authorization. The notarized Developer
ID build connected after approval. A new signature does not carry over the
original vendor’s entitlement for macOS platform passkeys.

From the root of `configs`, with Python 3.9+ and Xcode command-line tools:

```sh
stage="$(mktemp -d /private/tmp/helium-work.XXXXXXXX)"
./bin/macos-helium-work prepare "$stage"
security find-identity -v -p codesigning
./bin/macos-helium-work sign "$stage" --identity DEVELOPER_ID_CERTIFICATE_FINGERPRINT
```

`prepare` verifies and copies vendor Helium, sets the Work identity and data
directory, isolates the Keychain service name, and embeds the Work icon before
signing. It stops if the upstream Keychain string or helper layout changes.
`sign` signs the nested code first and checks the completed bundle with strict
verification. macOS may ask you to allow `codesign` to use your signing key.

## Notarize and install

Use Apple’s [notary service](https://developer.apple.com/documentation/security/customizing-the-notarization-workflow)
to submit only the staged `.app`. Give `notarytool` an app-specific password
in its secure terminal prompt. Keep signing keys, notarization credentials,
archives, and browser data out of Git.

```sh
staged_app="$stage/Helium Work.app"
archive="$stage/Helium Work.zip"
ditto -c -k --norsrc --keepParent "$staged_app" "$archive"
xcrun notarytool submit "$archive" --apple-id YOUR_APPLE_ACCOUNT --team-id YOUR_TEAM_ID --wait
```

After Apple reports `Accepted`, staple the ticket and verify the staged app.

```sh
xcrun stapler staple "$staged_app"
codesign --verify --deep --strict "$staged_app"
spctl --assess --type execute --verbose=2 "$staged_app"
```

Gatekeeper should report `source=Notarized Developer ID`. Quit Helium Work
fully. Move the previous app to a backup location outside `/Applications`, then
move the staged app to `/Applications/Helium Work.app`. Leave the Work data
directory in place. Keep the previous app until you have verified its
replacement. If macOS prompts for Keychain access on first launch, check that
the prompt names Helium Work and its storage service. In `helium://version`,
check that **Profile Path** is under `Helium Work App`.

The [icon repair helper](../bin/macos-helium-icons) can reapply Finder icon
metadata after installation. Finder metadata can make `codesign --strict` report
extra resources on an installed app even when Gatekeeper still accepts it.
For an installed copy, check both the stapled ticket and Gatekeeper assessment.
For a new notarization submission, perform strict verification on the clean
staged bundle before the Finder icon helper can run. [Apple’s metadata guidance](https://developer.apple.com/library/archive/qa/qa1940/_index.html)

```sh
xcrun stapler validate '/Applications/Helium Work.app'
spctl --assess --type execute --verbose=2 '/Applications/Helium Work.app'
```

## Connect 1Password

1. Open and unlock the 1Password desktop app. Go to **Settings → Browser** and
   enable **Connect with 1Password in the browser**.
2. If a previous Work approval exists and the extension cannot connect, remove
   that entry. Choose **Add Browser**, select `/Applications/Helium Work.app`,
   and complete the authorization prompt. A prior approval can remain listed
   even when it refers to an older signing identity.
3. In the Work profile’s 1Password extension, enable **Integrate this extension
   with the 1Password desktop app**. Check for **Connected to 1Password 8**.

If the extension still says **Connection problem**, check recent files in
`~/Library/Group Containers/2BUA8C4S2C.com.1password/Library/Application Support/1Password/Data/logs/BrowserSupport/`.
Find the attempt for the exact Work executable. `Connected to BrowserHelper`
confirms the desktop handshake. If the log shows browser verification, the
extension already found the native messaging host. Helium also searches the
[Chrome native messaging directory](https://github.com/imputnet/helium/blob/main/patches/helium/core/scan-chrome-native-messaging-hosts.patch),
so the Work profile may have no local 1Password manifest. Keep diagnostics
local and inspect 1Password’s Settings window with any vault details hidden.
See [1Password’s additional browser setup](https://support.1password.com/additional-browsers/).
