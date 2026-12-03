# Release signing (R40, R43)

The upload key is `~/upload-keystore.jks` (alias `upload`), generated with `keytool -genkey … -alias upload` **outside** the
repository. `android/key.properties` points to it. Both are gitignored, and
`git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing.

`keytool -printcert -jarfile app-arm64-v8a-release.apk` prints "Not a signed jar file": with minSdk ≥ 24 Gradle signs
only with APK Signature Scheme v2/v3, and keytool reads v1 (JAR) signatures. The same check with `apksigner`:

```
$ apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk

Signer #1 certificate DN: CN=Magzum, OU=Mobile Development, O=KBTU, L=Almaty, C=KZ
```

Build: `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json`.
`app-arm64-v8a-release.apk` is 18.1 MB. It is archived with its `symbols/` in `releases/1.0.1+2/`, which is gitignored. Decode a crash with
`flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols`.
