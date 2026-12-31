# Source distribution and CI

Sample ships source only. GitHub creates a source archive from each tag. The CLI is compiled locally with `blood build sample.cli.main -o sample.exe`. There are no release binaries or uploaded APKs.

The Windows workflow checks that every tracked file is UTF-8 text of an expected type. It installs Android SDK 35, NDK r28c and JDK 21, and verifies the Blood 0.0.26 compiler archive with SHA-256. It extracts a clean Git archive without a checkout, runs package tests, compiles the CLI and executes setup, new and build. The job verifies the ARM64 library, NativeActivity entry point, package ID, APK signature, alignment and absence of DEX.

On push, a separate consumer imports the core, charts, Android and storage packages at the pushed SHA or tag. A version tag must match all five package manifests. Only a passing tag build can create a release, with notes in English and Portuguese. CI does not run an emulator.

For a manual smoke test use `sample run` in a generated project. Tap Somar 1 twice and then Zerar. Check the visible values 2 and 0 on the Vulkan surface.

CI also builds `sample new saved --storage`. On a device, save a backup, change the counter, force-stop the app and verify the count after reopening. Confirm restore. Test rejection with a document from a different application and verify the active data is unchanged.

CI builds a third project with `sample new contacts --forms`. On a device, verify the keyboard opens, Back discards an unsaved draft and a saved name survives a process restart.

CI builds the --charts template as well. Push main and its release tag together with git push --atomic. When the matching tag points to the same commit, only the tag workflow runs the Windows build. Pull requests and manual dispatches keep full validation.
