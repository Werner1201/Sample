# Continuous integration and releases

The GitHub Actions workflow uses Windows because the current Android SDK build script targets a Windows x64 host. It verifies Blood 0.0.26 against its SHA-256, checks out the matching Blood source revision, installs Android SDK 35, Build Tools 35.0.0, NDK 28.2.13676358, and JDK 21.

## Pushes and pull requests

Pushes to main, pull requests, and manual dispatch run the Blood VM tests and compile the Android ARM64 sample. CI prepares an SDK copy in the runner's temporary directory, builds the signed sample APK there, and checks the NativeActivity entry point, APK signature, 16 KB alignment, and lack of DEX.

On a push, CI also creates a temporary consumer project and runs blood pkg add against the pushed commit SHA. This verifies that the package source can be resolved and imported from GitHub. Pull requests run the local tests and native APK build without trying to fetch an unpublished pull request revision as a package.

The workflow uploads no APK, SDK archive, native library, key, or other binary. A test APK stays on the runner and is discarded when the job ends.

## Version tags

A tag must match the package version. For the current package, the intended tag is v0.2.0. CI uses the tag to run a second consumer test:

~~~powershell
blood pkg add github:Werner1201/Sample@v0.2.0 --name sample
~~~

The consumer test must pass before the release job runs. The release contains English and Portuguese notes and no uploaded assets. GitHub provides its normal source archives for the tag. Those source archives do not contain the locally generated Android SDK toolchain, APK, signing key, or build output.

## Local package

To create a source archive on Windows, run:

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\package.ps1
~~~

This generates dist/Sample.zip and dist/SHA256SUMS.txt locally. The CI workflow does not upload either file.

## Manual device check

Install the local build on an ARM64 Android device with Vulkan 1.1. Open Sample, press Somar 1 twice to see 2, and press Zerar to see 0. Controls are rendered by Vulkan. Confirm behavior on the actual device rather than relying on an Android Views hierarchy.
