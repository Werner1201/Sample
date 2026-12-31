# API reference

Sample targets Android apps whose screens and state are written in Blood. It builds on the official ui, ui.kit, and ui.android packages and builds an ARM64 NativeActivity with Vulkan. There is no Java or Kotlin code in a Sample app.

## Add the package to a Blood app

From Blood 0.0.26, add the tagged package to the consumer workspace:

~~~sh
blood pkg add github:Werner1201/Sample@v0.6.0 --name sample
~~~

The pure package is independent of Android. To compile an APK, install the CLI as shown in the [README](README.md).

## Write a screen

The NativeActivity adapter expects one Blood app file in namespace sample_app. Define a copyable message enum, a draw function, and an update function. The included [counter example](example/counter.blood) is the smallest complete screen.

~~~blood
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
~~~

Each control carries a Msg value. The host routes pointer events through ui.android.route_with and redraws the scene after an action. Stable view keys preserve scene identity between frames. The included page, heading, metric, primary, and secondary functions are examples from platform/android/widgets.blood. They remain in the app namespace and can be extended with the standard ui.View APIs.

## State and Android lifecycle

The surface is `ui.android.Surface<Msg>`. Sample creates it from blood_android_open, delivers Android host events through blood_android_event, and closes its generational handle through blood_android_close. The current demo stores one u64 state value in an eight-byte little-endian snapshot. Android may provide that snapshot when recreating the Activity. It is saved instance state, not durable application storage.

Persistent mode uses a typed model and retains data across processes.

## Pure package helpers

The tag also exposes the pure Blood package named sample.

| Function | Result |
| --- | --- |
| sample.position(value, low, high, extent) | Clamps a signed value and maps it to an integer extent. A flat range or nonpositive extent returns zero. |
| sample.selected_point(touch, width, count) | Maps a touch position to the nearest point index. A negative touch selects the latest point. |
| sample.chart(values, width, trend, touch) | Returns numeric drawing operations for shared-baseline bars or a signed line plot. Empty input returns [-1]. |
| sample.save(value, out) and sample.restore(data) | Write and restore the eight-byte little-endian u64 demo state. Invalid snapshot sizes restore zero. |

Chart values are integer units such as cents. Formatting, database access, and domain rules belong to the app. The chart string is a lightweight geometry protocol for consumers that need numeric drawing operations. The official ui.android Sample demo renders its controls through ui.View and Vulkan.

## CLI project

Use `sample new myapp` in a writable directory. Names begin with a lowercase letter and accept lowercase ASCII letters, numbers and underscores. The CLI refuses existing directories. Edit main.blood and sample.txt in the new directory. The first configuration line is an application ID such as dev.sample.myapp. The second is the display name.

`sample build` tests the app and creates build/app.apk. `sample run` also installs with adb install -r and starts the NativeActivity. Keep build/debug.keystore to update the same test installation. Never distribute the key. Production signing requires a separate setup.

## Persistence

Run `sample new notes --storage` for a [complete example](example/persistent/main.blood). The third line of sample.txt selects `storage=json`. Two-line projects keep the u64 interface. Persistent screens use a typed `Model` and a copyable `Msg`.

| Function | Contract |
| --- | --- |
| `initial() -> Model` | Start an empty model. |
| `draw(state: Model, mut v: ui.View<Msg>)` | Render the current model. |
| `update(mut state: Model, msg: Msg)` | Apply a normal action. |
| `encode(state: Model) -> str` | Return deterministic JSON for durable fields only. |
| `decode(payload: str) -> Option<Model>` | Check types, application versions and bounds. Return .None on invalid data. |
| `storage_action(msg: Msg) -> u8` | 0 updates the model, 1 saves a backup and 2 restores it. Ask for confirmation before sending 2. |
| `storage_notice(mut state: Model, code: u8)` | 1 means backup saved, 2 restored, 3 read or write error and 4 restore failed. |

The `sample.storage` package handles UTF-8 documents up to 1 MiB. Format 2 contains version, app and data. Format 1 stored JSON text in payload. The reader upgrades format 1 after checking the app ID and validating the payload. Each app owns its inner schema. Existing SQLite databases and 0.3 activity snapshots are not automatically imported.

NativeActivity supplies both directories. Sample replaces private sample.json atomically after a validated durable change. A failed initial read blocks ordinary writes until recovery. Confirmed restore can recover the app. A manual backup uses a separate sample-backup.json file. Export copies the last saved backup, which can be older than the live data. Import replaces only that backup. Both commands use ADB and respect ANDROID_SERIAL.

The initial and decode functions may request `needs { std.sys.Clock }`. The CLI adapts the staged Blood 0.0.26 NativeActivity host during the build. This SDK does not enable bsqlite. An isolated ARM64 build compiled, but its write failed under Android ARM translation. Physical device validation is still needed.

## Forms

`sample new contacts --forms` generates the [editing example](example/forms/main.blood). To adapt a persistent app, keep `storage=json` on the third line, add `forms=native` on the fourth line of sample.txt and implement these functions in namespace sample_app.

| Function | Contract |
| --- | --- |
| `editor(state: Model, msg: Msg) -> Option<Editor>` | Return .None or an Editor with a positive id, title, value, numeric and limit. The default limit is 80 UTF-16 units and the maximum is 512. |
| `edited(mut state: Model, field: u32, value: Option<str>)` | Receive the UTF-8 draft when the screen regains focus. .None signals an editor or read failure. |
| `back(mut state: Model) -> bool` | Return true when the app handled Back. At the root return false to let Android handle it. |

Closing the keyboard or dialog only changes a draft. Return 3 from storage_action for transient messages to skip serialization. Use 0 for save, 1 for backup and 2 for confirmed restore. Keep drafts separate from the data that encode saves. The host opts into traditional Back events without predictive animations.

The [widgets](platform/android/forms.blood) include form_field, choice, form_error, numeric_pad and month_grid. The grid takes seven weekday labels starting on Sunday and returns the chosen day. Use sample.month_days and sample.first_weekday for Gregorian calendar calculations.

`sample.money_cents("12.34", 9999)` returns .Some(1234u64). It accepts a period or comma and up to two fractional digits, without signs or grouping. The limit is in cents. Use sample.money_label for Brazilian Real display and sample.append_cent_digit for the cents keypad.

## Charts and navigation

The pure `sample.charts` package provides signed domains, hit testing and proportions. The CLI stages the [Android widgets](platform/android/charts.blood) in sample_app. See the [working example](example/charts/main.blood).

- `line_chart(mut v, key, width, data, selected, positive, negative, pick)` takes up to 24 signed i64 samples, a valid selected index and a u64 to Msg callback. Scrubbing captures the gesture. Provide text controls for selection as well.
- `bar_chart(mut v, key, width, value, largest, ink)` animates a ratio of u64 values. Use a shared maximum for comparable bars.
- `donut_chart(mut v, key, size, data, colors)` accepts up to 32 u64 weights with one color each. Supply a labeled legend in the app.
- `sample.RouteStack {}` holds the latest 16 u8 pages. Push before navigating, pop on Back, clear at the root. History is transient.
- With forms=native, add `lists=virtual` on line five of sample.txt and implement `sync_list(mut state: Model, scene: ui.Scene<Msg>) -> bool`. Divide `scene.eph.scroll_at(id, scene.now_ns).x` by row height and return true only when the index changes. Call `virtual_rows(mut v, key, count, anchor, height, row)` inside a scroll. The row callback takes a mutable view and a u64 index. All rows must have equal height.
