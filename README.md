<p align="center">
  <img src="assets/sample.svg" width="88" height="88" alt="A circular blood sample on a smartphone-shaped microscope slide">
</p>
<h1 align="center">Sample</h1>

<p align="center"><strong>A Blood Android Native UI Framework</strong></p>

**English** · [Português do Brasil](README.pt-BR.md) · [API](API.md) · [Roadmap](#roadmap) · [Build status](https://github.com/Werner1201/Sample/actions/workflows/android.yml)

Build Android apps in [Blood](https://github.com/anomalyco/blood) that work in airplane mode. Sample uses `NativeActivity` and Vulkan to draw the interface on ARM64, without a WebView, HTML, JavaScript or DEX.

<p align="center">
  <img src="assets/showcase.svg" width="100%" alt="Three screens from one app. Purple Focus, orange Today and teal Wallet.">
</p>

**Experimental · v0.6.0** · [Install](#create-build-and-run-from-the-terminal) · [Full example](example/showcase/main.blood) · [Roadmap](#roadmap)

## Explore the showcase

The bottom tabs switch screens and [color palettes](example/showcase/main.blood#L19). The SVGs recreate states tested on the emulator. Each Blood excerpt below shows how an interaction changes the screen.

<table>
<tr>
<td width="67%" valign="middle">

**Focus · Inspect a week**

Drag from Sunday to Thursday. The marker follows your finger and the readout changes from 128 to 118 minutes.

```blood
let minutes: [i64; 7] = [
    35, 87, 62, 118, 80, 96, 128
]
line_chart(
    mut v, "focus", width, minutes, day,
    t.accent, t.muted, |i| Msg.Day(i)
)
```

[View full function](example/showcase/main.blood#L58)

</td>
<td width="33%" align="center" valign="middle">
  <img src="assets/focus.svg" width="214" alt="Purple line chart with Thursday selected and 118 minutes of focus">
</td>
</tr>
<tr>
<td width="67%" valign="middle">

**Today · Check off a task**

Tap the third task. The orange ring moves from half to three quarters and the count updates to 3 of 4.

```blood
let done = completed(mask)
donut_chart(
    mut v, "tasks", 108.0,
    [done, 4u64 - done],
    [t.accent, rgb(238, 224, 202)]
)
```

[View full function](example/showcase/main.blood#L92)

</td>
<td width="33%" align="center" valign="middle">
  <img src="assets/today.svg" width="214" alt="Warm white checklist with three completed tasks and an orange progress ring">
</td>
</tr>
<tr>
<td width="67%" valign="middle">

**Wallet · Compare spending**

Tap June to switch to May. The bars keep a common scale and the remaining budget rises from R$ 580,00 to R$ 910,00.

```blood
let colors: [ui.Color; 3] = [
    t.accent,
    rgb(255, 192, 113),
    rgb(147, 178, 255)
]
for i in 0u64..3u64 {
    bar_chart(mut v, "spend-$i", width,
        values[i], 120000, colors[i])
}
```

[View full function](example/showcase/main.blood#L127)

</td>
<td width="33%" align="center" valign="middle">
  <img src="assets/wallet.svg" width="214" alt="Teal May budget with colored bars for home, food and travel">
</td>
</tr>
</table>

### Run the showcase

The [showcase](example/showcase/main.blood) is on `main` and works with the v0.6.0 CLI. After [installing the CLI](#create-build-and-run-from-the-terminal), run this in a fresh Windows Command Prompt directory. The download replaces the starter counter in `studio`.

```bat
sample new studio && cd studio && ^
  curl.exe -fL https://raw.githubusercontent.com/Werner1201/Sample/main/example/showcase/main.blood ^
  -o main.blood && sample run
```

## A screen in Blood

The [counter](example/counter.blood) starts at zero. Each tap sends a message to `update`, which you can test on the desktop without an emulator.

<table>
<tr>
<td valign="middle" width="70%">

```blood
namespace sample_app

@derive(Copy, Eq)
enum Msg { Add, Reset }

fn draw(count: u64, mut v: ui.View<Msg>) {
    page(mut v) { mut v =>
        heading(mut v, "title", "Sample")
        metric(mut v, "count", "$count")
        primary(mut v, "add", "Somar 1", .Add)
        secondary(mut v, "reset", "Zerar", .Reset)
    }
}

fn update(count: u64, msg: Msg) -> u64 {
    match msg {
        .Add => if count == std.u64.MAX { count } else { count + 1u64 }
        .Reset => 0u64
    }
}
```

</td>
<td align="center" valign="middle" width="30%">
  <img src="assets/counter.svg" width="220" alt="Android counter showing 2 after two taps on Somar 1, with a Zerar button below">
</td>
</tr>
</table>

Tap **Somar 1** twice to match the preview, then **Zerar** to return to zero. The preview is a vector recreation of the emulator screenshot.

## Create, build and run from the terminal

The CLI is written in Blood. Install it from the tagged source archive without cloning Sample or running a PowerShell script.

| Package | Responsibility |
| --- | --- |
| `sample` | Snapshots, money, calendar and chart geometry |
| `sample.charts` | Chart ranges, hit testing and proportions |
| `sample.android` | Project validation and Android manifest generation |
| `sample.storage` | Versioned JSON documents, atomic writes and migration |
| `sample.cli` | Project creation, compilation, signing and ADB launch |

**Prerequisites** — Windows x64 with [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26), the standard library, Clang, lld-link, MSVC and the Windows SDK to [build Blood programs on Windows](https://github.com/anomalyco/blood/blob/v0.0.26/docs/windows-bootstrap.md). Install JDK 21 on PATH, Android SDK Platform 35, Build Tools 35.0.0, platform-tools and NDK r28c. Set `ANDROID_HOME` and `ANDROID_NDK_HOME` for nonstandard paths.

Run these commands in a fresh folder using Windows Command Prompt (cmd.exe). For the last line, connect an ARM64 Android 9+ device with Vulkan 1.1 or a compatible emulator.

```bat
curl.exe -fL https://github.com/Werner1201/Sample/archive/refs/tags/v0.6.0.tar.gz -o sample-src.tar.gz
mkdir sample-sdk
tar.exe -xf sample-src.tar.gz -C sample-sdk --strip-components 1
cd sample-sdk
blood test --engine vm
blood build sample.cli.main -o sample.exe
set "PATH=%CD%;%PATH%"
sample setup
cd ..
sample new counter
cd counter
sample build
sample run
```

The PATH change lasts for this terminal. For permanent use, add the sample-sdk folder to PATH and keep sample.exe beside the sources. Setup downloads the official Blood packages once. To use an existing 0.0.26 source tree, set `BLOOD_SOURCE` and skip setup.

Edit `main.blood` and the two lines of `sample.txt` (application ID and display name). Build creates `build/app.apk` and a local debug key. Run rebuilds, installs and launches the app. Set `ANDROID_SERIAL` to select one of several devices. See the [API](API.md).

## Charts

```bat
sample new dashboard --charts
cd dashboard
sample run
```

Drag across the line to select a point. The marker and bar animate as the selection changes. The donut uses proportional segments and accepts zero values. See the [Blood example](example/charts/main.blood) and [API](API.md#charts-and-navigation).

## Forms with the Android keyboard

```bat
sample new contacts --forms
cd contacts
sample run
```

In the [example](example/forms/main.blood), tap **Edit name**, then tap the field. Type with the Android keyboard and confirm with **OK**. **Save** persists the name. System Back lets you leave the form without saving.

Blood draws the main screen through Vulkan. Editing opens a single-line Android dialog through a small C/JNI bridge. The APK ships without Java or Kotlin classes. The `--forms` template includes local storage. [Widgets and events](API.md#forms).

## Local data

```bat
sample new notes --storage
cd notes
sample run
```

In the [persistent example](example/persistent/main.blood), tap **Add 1**, close the app and open it again. The value stays on the device. To copy it to your computer, tap **Save backup** and run `sample export notes.backup.json`. To send a file back, run `sample import notes.backup.json --replace-backup`. The active state changes only after you confirm **Restore** in the app.

JSON has no application-level encryption. The backup lives in the app-specific external directory and is removed on uninstall. Keep a safe copy off the device. Documents are limited to 1 MiB and I/O is synchronous. See the [persistence contract](API.md#persistence).

## Use the core in a Blood project

Run the following in an existing Blood project. [Blood resolves third-party packages from Git tags](https://github.com/anomalyco/blood/blob/v0.0.26/docs/guide/packages.md). Commit the resulting `package.lock` with your project.

```sh
blood pkg add github:Werner1201/Sample@v0.6.0 --name sample
blood pkg add github:Werner1201/Sample@v0.6.0 --path android --name sample.android
blood pkg add github:Werner1201/Sample@v0.6.0 --path charts --name sample.charts
blood pkg add github:Werner1201/Sample@v0.6.0 --path storage --name sample.storage --caps Fs
```

```blood
test "map a value to pixels" {
    assert sample.position(25, 0, 100, 200) == 50
}
```

This imports the pure `sample` package for state snapshots, scaling and chart layout. For Android screens and APK packaging, install the CLI as shown above. The GitHub repository and [releases](https://github.com/Werner1201/Sample/releases) distribute source only. [CI](CI.md) builds and verifies the APK on a temporary runner.

## Roadmap

| Stage | Goal | How to verify |
| --- | --- | --- |
| Available · v0.6.0 | CLI, ARM64 apps, local JSON storage, backups and Android keyboard forms | Create an app, save a record and restore it after a restart |
| Available · v0.6.0 | Charts, navigation history and fixed-height virtual lists | Select points, open details and return to the previous position |
| Next | Reusable themes, inline editing and draft recovery | Change palettes and recreate the screen during an edit |
| Next | Transactional storage and writes off the UI thread | Measure latency and test recovery after interruption |
| Later | Variable-height rows, accessibility and physical device benchmarks | Test large fonts, screen readers and frame times on long lists |
| Exploring | Alternatives to Vulkan, Linux and macOS builds, additional ABIs | Publish a matrix of verified devices and toolchains |

Planned items have no target dates. Comparative performance benchmarks are still pending.

Sample is independent of Anomaly. [MIT license](LICENSE) · [Blood license](https://github.com/anomalyco/blood/blob/v0.0.26/LICENSE)
