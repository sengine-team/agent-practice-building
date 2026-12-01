# Mobile apps and microcontrollers: which language and framework

Researched on 2026-11-24 by parallel research agents; versions checked against release feeds and package registries that day.

**For a sideloaded Android utility, use Kotlin with Jetpack Compose. For logic shared between the phone and the desktop, write a Rust core and generate Kotlin bindings with UniFFI. For one UI on phone and desktop, use Flutter, but only if that need is real, because it adds Dart. For an ESP32 sensor, start with ESPHome's YAML, and drop to embedded Rust with esp-hal or embassy only when ESPHome has no component for the job. For a new Home Assistant device, write a Python integration, usually with the device code in a separate Python library; whether Home Assistant requires that split was not verified.**

Agents do well on plain Android Kotlin and on Arduino-style C++. They do much worse on vendor C SDKs. In one study, Claude Sonnet 4.5 solved 37 of 42 Arduino tasks without help, but only 26 of 42 ESP-IDF tasks and 24 of 42 Zephyr tasks. Given expert-written notes, it solved 41, 40 and 39. Most first-attempt failures were firmware that compiled but behaved wrongly on the board. A firmware gate therefore needs a step that flashes the board and checks its behaviour; no compiler replaces it, and a line on the serial port cannot by itself verify a physical output.

The shared web-search budget ran out partway through the research. Several mobile claims, mostly APK sizes, come from memory and are marked "(unverified)".

## Mobile apps, Android first

The owner installs only verified APKs over USB, so two things matter more than store features. First, the app must build from the command line on Arch. Second, each APK must be verifiable by an expected checksum or signing certificate. A byte-for-byte rebuild is a separate, stronger goal: it lets a published APK be checked against its source. F-Droid's reproducible-build rules are the practical test of that goal; require them when source-to-binary matching or F-Droid distribution is wanted.

| Option | Language | License | Version, date | APK size | F-Droid reproducible | Agent notes |
|---|---|---|---|---|---|---|
| Jetpack Compose, native | Kotlin | Apache-2.0 (unverified) | Compose BOM 2026.11.01; Kotlin 2.4.21 (Oct 2026); AGP 9.5.2 | About 1–3 MB with R8 shrinking (unverified) | Yes. F-Droid's Gradle advice targets this stack, and most F-Droid apps use it | Strong Kotlin evidence from a vendor benchmark, but no matched comparison with other mobile stacks. Agents mix up Material 2 and 3 and old and new Navigation APIs (unverified). Pin the Compose BOM |
| Kotlin Multiplatform + Compose Multiplatform | Kotlin | Apache-2.0 (unverified) | CMP 1.12.2, 2026-10-15; 1.13.0-rc01 on Maven Central, 2026-11-18 | Not checked | Same Gradle path as native Compose (unverified) | Same Kotlin strengths, fewer examples. The `expect`/`actual` source-set layout is the usual stumble (unverified) |
| Flutter | Dart | BSD-3-Clause | 3.50.1, 2026-11-20; 3.51 in beta | About 5–8 MB per ABI (unverified) | Yes. F-Droid's guide has a Flutter section, and about 10% of F-Droid apps are Flutter (unverified) | Agents write it well (unverified). Churn is in state-management packages. Dart is a sixth language here |
| React Native + Expo | TypeScript | MIT | react-native 0.88.1, 2026-10-27, 0.89 at RC3; expo 58.0.26, 2026-11-17 | About 7–15 MB per ABI (unverified) | No guide section. Prebuilt Hermes and Maven native parts make builds harder to audit (unverified) | Many TypeScript examples, but agents still write old-architecture bridge modules and outdated Expo config (unverified) |
| Tauri 2 mobile | Rust + web UI | MIT or Apache-2.0 | 2.12.7, 2026-11-18 | Not checked | No guide section; the Rust and NDK rules apply (unverified) | Agents confuse Tauri 1 and 2 config. Mobile examples are scarce |
| .NET MAUI | C# | MIT | 11.0.10, 2026-11-11; 11.0 GA 2026-11-10 | About 10–25 MB (unverified) | Not checked | API churn from Xamarin confuses agents (unverified). No Linux desktop target |
| Capacitor, or a PWA | TypeScript | MIT | @capacitor/core 8.6.2, 2026-11-12; 9.0.0-rc.0 | A few MB (unverified); a PWA has no APK | Not checked | Agents write the web part well. Native plugins are the weak spot |
| Rust core through UniFFI | Rust → Kotlin, Swift | MPL-2.0 | uniffi 0.32.2, 2026-09-23 | Adds the Rust library per ABI | Yes. F-Droid's guide has a Rust section | Rust side as in other notes. Agents mix up the UDL and proc-macro styles and the 0.2x to 0.3x changes (unverified). Pin it |

**Jetpack Compose has the shortest path and strong agent evidence.** It builds with `./gradlew assembleRelease` and the command-line SDK from `sdkmanager`; Android Studio is not needed. Gradle is slow and heavy, but every other option except a PWA needs it too.

The agent evidence comes from JetBrains' Kotlin Benchmark, a vendor benchmark of 100 tasks with 30 kept private. On its leaderboard, Claude Code with Opus 5.5 leads at 75.3%, as of 2026-11-20. JetBrains' July 2026 launch post reported Claude Code with Opus 4.7 resolving 90 of 105 tasks, 85.7%, on the first version. That benchmark compares agents on Kotlin tasks, not stacks. MobileDev-Bench covers native Android, React Native and Flutter, but on different repositories, so neither shows that Compose beats another stack on the same task.

**Compose Multiplatform shares one Kotlin UI across Android, iOS and desktop.** Its UI is stable on Android, iOS and desktop. On the Linux desktop it runs on the JVM through XWayland, so fractional scaling blurs. A 1.13.0 tag appeared on GitHub on 2026-11-23, but Maven Central's release field still read 1.13.0-rc01 that day.

**Flutter is the strongest choice for one UI everywhere.** It builds with the command-line SDK and `flutter build apk --split-per-abi`. An F-Droid maintainer told Invoice Ninja that "Flutter apps are easily repro". Canonical has led Flutter's Linux desktop work since May 2026. The cost is Dart, a language the owner uses nowhere else. Material 3 became the default in 3.16 (unverified).

**React Native, Tauri mobile, MAUI and Capacitor each add cost with little gain here.** React Native's new architecture has been the default since 0.76 (unverified), and `npx expo prebuild` makes a normal Gradle project, so Expo's cloud build is not needed (unverified). Tauri's guide sends you to Android Studio's SDK Manager and the NDK with `NDK_HOME`; `sdkmanager` should supply the same packages (unverified). Tauri's 2026 blog has no post on mobile maturity, and its mobile plugin set is thinner than on desktop (unverified). MAUI's Android workload builds on Linux (unverified), but nothing else here uses C# on mobile. A PWA needs no APK, which also means no USB install and no verification step.

**UniFFI is not a UI.** It generates Kotlin and Swift bindings from a Rust crate. Mozilla uses it in Firefox's mobile apps (unverified). Build the library per ABI with `cargo-ndk`. MPL-2.0 applies per file, so it does not reach the owner's own code.

### Verifiable builds for sideloading

**F-Droid checks reproducibility by copying the developer's signature onto its own unsigned build and comparing bytes.** Embedded timestamps are the most common cause of failure. The known Android traps are:

- R8 nondeterminism;
- `baseline.prof`;
- the version-control info that AGP 8.3 and later writes to `META-INF/version-control-info.textproto`;
- build paths embedded in the output;
- NDK build IDs.

**Watch the signer version when a rebuild must match.** F-Droid says `apksigner` from build-tools 35.0.0-rc1 and later pads APKs in a way its signature copy cannot reproduce by default. Build-tools 34 avoids that, and `apksigcopier`'s `--alignment-preserved` option handles signatures from the newer signers, so build-tools 34 is not required. This concerns reproducing the signed file; Android's own signature check is separate. Record the APK's SHA-256 before the USB install.

**Reproducible builds mostly stay reproducible.** A study submitted on 2026-07-02 rebuilt 18,904 app versions that F-Droid had once confirmed reproducible. 83% rebuilt, and 94% of those still matched bit for bit. Missing dependencies caused 76% of the failures.

**Rust code needs three settings to rebuild the same.** F-Droid's guide asks for `codegen-units = 1`, a pinned toolchain and `--remap-path-prefix`.

**A Kotlin-only app has the fewest moving parts on Arch.** Every option except a PWA needs a JDK, the Android SDK and Gradle. The command-line tools and `sdkmanager` install the SDK without Android Studio. Tauri and UniFFI cores also need the NDK and the Rust Android targets. Flutter adds its own SDK checkout, and React Native adds Node and the npm tree.

### iOS, as a note

**Every iOS build needs a Mac with Xcode, so iOS is out of reach from this machine.** If iOS ever matters, Compose Multiplatform or Flutter keep one codebase. A UniFFI Rust core also generates Swift bindings.

### Pick for mobile

- **Sideloaded Android utility,** such as a UPS status or LAN control app: Kotlin and Jetpack Compose, one module, R8 on, built with `./gradlew assembleRelease` from the command-line SDK. It needs the fewest toolchains, has strong Kotlin agent evidence, and F-Droid's advice is written for it. Its APK-size lead over other stacks is unverified.
- **Logic shared between phone and desktop,** such as a parser or sync protocol: a Rust crate with UniFFI bindings to Kotlin; the desktop uses the crate directly. It keeps the owner's main language. Pin `uniffi` and the NDK.
- **One UI on phone and desktop:** Flutter, only if that need is real. It rebuilds reproducibly on F-Droid and runs natively on Wayland. Compose Multiplatform runs under XWayland on the desktop, and Tauri mobile is too thin.

## Microcontrollers and home automation

| Option | Language | License | Version, date | Chips | Agent notes |
|---|---|---|---|---|---|
| ESP-IDF | C, C++ allowed | Apache-2.0 | v6.1.1, 2026-11-16; v5.5.6 LTS, 2026-10-16 | All ESP32 variants: classic, S2, S3, C3, C5, C6, H2, P4 | Weak without help: 26 of 42 for Sonnet 4.5, and 29.4% at best on a simulated migration task. v5 to v6 changed APIs, so pin the version |
| Pico SDK | C | BSD-3-Clause | 2.3.1, 2026-09-08 | RP2040, RP2350 (Arm and RISC-V cores) | Small, well-documented API. No Pico-SDK-only score found |
| Zephyr RTOS | C | Apache-2.0 | 4.5.0, 2026-10-28; 4.3.2, 2026-10-30 | Hundreds of boards: nRF, STM32, ESP32, RP2040 | Hardest for agents: 24 of 42. The authors blame thin training data. Devicetree and Kconfig are where agents go wrong |
| Arduino | C++ | arduino-esp32 core LGPL-2.1 | arduino-cli 1.6.0, 2026-11-10; arduino-esp32 4.0.0 on IDF 6.1.1, 2026-11-19 | AVR, ESP32 family, RP2040/2350 (community core), STM32, nRF | Easiest: 37 of 42 at first try, 42 of 42 within five tries. arduino-esp32 4.0 is days old, so expect 3.x code |
| esp-hal | Rust | MIT or Apache-2.0 | 1.2.2, 2026-09-18 (1.0.0 on 2025-10-30); esp-radio 0.18.0 | ESP32, S2, S3, C2, C3, C6, H2 (unverified) | Only the core drivers are stable. Wi-Fi and the rest sit behind the `unstable` feature and still move |
| embassy | Rust | MIT or Apache-2.0 | embassy-executor, embassy-rp 0.10.0 and embassy-stm32 0.6.0, all 2026-03-20; embassy-nrf 0.11.0, 2026-06-16 | RP2040/2350, most STM32 families, nRF52/53/54, ESP through esp-hal | Async firmware. Crates before 1.0 break between minor versions. No agent benchmark found |
| rp-hal | Rust | MIT or Apache-2.0 | rp2040-hal 0.12.0, rp235x-hal 0.4.0, 2026-02-01 | RP2040, RP2350 | Blocking HAL, simpler than embassy, slower releases |
| probe-rs, a tool | Rust | MIT or Apache-2.0 | 0.32.0, 2026-07-22 | Arm Cortex-M, RISC-V, ESP32 over USB-JTAG | One command flashes and streams logs, so an agent loop can read the output |
| MicroPython | Python subset | MIT | 1.29.0, about 2026-08-24 | ESP32 (C5 and P4 added in 1.28), RP2040/2350, STM32, nRF, Alif, PSoC Edge | Best simulated score: 73.8% at first try on a Pico migration task. Little RAM and slow, but fast to try changes |
| CircuitPython | Python subset | MIT | 10.3.2, 2026-11-11; 11.0 alpha | Adafruit boards, RP2040/2350, ESP32-S2/S3 | Own APIs. Agents mix in MicroPython's `machine` module (unverified) |
| TinyGo | Go | BSD-3-Clause | 0.44.0, 2026-10-28 | RP2040/2350, nRF52, SAMD, some ESP32 (unverified) | Not in the owner's stack. Go scored lowest in the first round |
| Zig with MicroZig | Zig | MIT | Zig 0.17.1, 2026-11-02; MicroZig 0.17.43, 2026-11-19 | RP2040/2350, STM32, nRF, ESP32-C3 (unverified) | Its README says "breaks in the API are bound to happen". Skip |
| Embedded Swift | Swift | Apache-2.0 | Swift 6.4.3, 2026-11-20 | Examples for ESP32-C6, Pico and Pico 2, STM32F746, nRF52840 | Treat as experimental (unverified). Swift is ruled out here anyway |
| ESPHome | YAML; C++ firmware, Python tool | Python parts MIT; C++ runtime GPL-3.0 | 2026.11.0, 2026-11-18 | ESP32 family, ESP8266, RP2040, BK72xx, nRF52 (unverified) | Agents write the YAML well, and `esphome config` checks it before flashing (unverified). Monthly releases rename options |
| Tasmota | Prebuilt firmware, Berry scripts | GPL-3.0 | v16.0.0, 2026-10-16 | ESP8266, ESP32 family | For off-the-shelf smart plugs. Configure it, do not program it |
| Home Assistant integration | Python, asyncio | Apache-2.0 | core 2026.11.3, 2026-11-23 | Any device with a network API | Tested with pytest and HA's fixtures. Monthly releases deprecate helpers, so pin the HA version in tests |

**esp-hal is the first Rust SDK Espressif backs.** Espressif calls it "the first vendor-backed Rust SDK". Init, GPIO, UART, SPI, I2C, time and reset are stable at 1.x. Xtensa chips need Espressif's Rust fork through `espup`, while RISC-V chips such as the C3 and C6 use stock Rust (unverified). Flashing uses probe-rs or espflash 4.7.0.

**Debugging differs by platform.** ESP-IDF uses OpenOCD and GDB over the built-in USB-JTAG on the S3, C3 and C6 (unverified), plus `idf.py monitor`. Zephyr uses west with GDB, J-Link or OpenOCD. The Pico SDK uses picotool, OpenOCD or probe-rs with a Debug Probe (unverified). Embassy and rp-hal use probe-rs with defmt logging. Arduino mostly relies on serial prints. MicroPython gives a REPL over USB through `mpremote`, and ESPHome streams logs and flashes over Wi-Fi.

**ESPHome's GPL covers only firmware you distribute.** Its Python tooling is MIT, and the C++ runtime that ends up on the chip is GPL-3.0. Firmware kept for the owner's own devices is not distributed.

**Home Assistant grades integrations on a quality scale.** Bronze requires a config flow and unique IDs. Silver requires over 95% test coverage. Platinum requires strict typing and async dependencies.

### Why agents struggle with firmware

**Firmware compiles and still fails on the board.** IoT-SkillsBench ran 378 combinations of task, platform and notes setting on real hardware, an Arduino Mega, an ESP32-S3-BOX-3 and an nRF52840, each tried five times. On first attempts without notes, the most common failure type was firmware that compiled and flashed but behaved wrongly: 28 of 39 failures. Hangs and watchdog resets fall inside that group, but the paper does not count them on their own. By platform, 11 of 16 ESP-IDF failures and 15 of 18 Zephyr failures were of this type, from the sums of Table 1. The study judged behaviour with physical tests and a human evaluator. The authors say the QEMU and Wokwi simulators are not faithful enough to replace hardware.

**Expert notes help; notes a model wrote for itself can hurt.** Expert-written notes lifted Arduino, ESP-IDF and Zephyr to 41, 40 and 39 of 42. Notes the model wrote for itself sometimes made things worse: on Zephyr the first-try score fell from 24 to 19. So keep a short, checked notes file per board and SDK in the repo, with pins, versions and init order.

**Invented register names are a common claim but unmeasured.** Neither study counts them as a failure type. Driver-level code, such as esp-hal, embassy and ESPHome components, keeps agents away from raw registers anyway.

### Testing agent-written firmware on real hardware

**An agent can flash a board and read its serial output, but it cannot see the board.** It can run `probe-rs run`, `espflash flash --monitor`, `idf.py flash monitor` or `mpremote run` and read what comes back. It cannot see an LED, hear a relay click or read a sensor unless the firmware logs it.

**Design each firmware task so success prints a line the agent can check.** The gate then becomes: build, flash, read serial output for a fixed time, and match the expected line. A missing line within the time limit counts as a failure, which also catches hangs and watchdog resets. A printed line shows only what the firmware believes it did. Where a physical output matters, such as a relay or an LED, read it back with a sensor or a second board, or have a person check it.

**Keep the board on a USB hub port that can be power-cycled.** A hung board then recovers without the owner touching it.

### Pick for microcontrollers and home automation

- **ESP32 sensor or relay on the home network:** ESPHome YAML first. There is no code to maintain, it updates over the air, and Home Assistant finds it on its own. Custom components cover most odd sensors.
- **ESP32 firmware ESPHome cannot express:** Rust with esp-hal, plus embassy for async, on a RISC-V chip such as the C3 or C6. It uses stock Rust and probe-rs over the built-in USB-JTAG, and the core drivers are stable. Choose ESP-IDF C when a needed driver or radio stack exists only there; Matter and Zigbee may be such cases, but that was not verified. Give the agent a notes file either way. The firmware benchmark above never tested embedded Rust, so Rust's agent results here are unmeasured.
- **RP2040 or RP2350 gadget:** embassy-rp, or MicroPython for a quick prototype. MicroPython scored highest in simulation and needs no build step.
- **nRF or other BLE-heavy device:** embassy-nrf. Use Zephyr only if a certified BLE stack is required, since it was the hardest platform for agents.
- **Home Assistant support for a new device,** such as an irrigation timer: a Python integration aimed at Silver, with the device code in a separate async library on PyPI where that fits. Many integrations follow that pattern, but the quality-scale page did not show it as a requirement. The owner's Python gate, ruff and basedpyright, lines up with Platinum's strict typing.
- **Off-the-shelf smart plug:** Tasmota or ESPHome firmware, no code.

## Not verified

- Every APK size in the mobile table. Flutter's docs give only an iOS figure: 5.4 MB compressed and 13.7 MB installed, for the Flutter 1.17 demo app.
- The Jetpack Compose and Compose Multiplatform licenses, assumed Apache-2.0, and Kotlin 2.4.21's exact release date.
- Whether Compose Multiplatform 1.13.0 is final: a GitHub tag on 2026-11-23 against 1.13.0-rc01 on Maven Central.
- That about 10% of F-Droid apps are Flutter.
- React Native's default architecture since 0.76, Expo `prebuild` avoiding the cloud build, and React Native's F-Droid status.
- The MAUI Android workload on Linux, Tauri mobile with `sdkmanager` alone, and Tauri's mobile plugins.
- The chip lists for esp-hal, TinyGo, MicroZig and ESPHome; that Xtensa needs `espup`; USB-JTAG on specific ESP32 models.
- Embedded Swift's stability; swift.org's page states none.
- MicroPython 1.29.0's exact date, inferred from the release feed.
- That Home Assistant requires device code to live in a separate PyPI library; the quality-scale page did not show it.
- Agent behaviour on Compose, Flutter, React Native, CircuitPython and UniFFI churn. No study was found.
- Any measured rate of invented register or peripheral names. Neither embedded study reports one.

## Sources

- F-Droid reproducible builds guide: https://f-droid.org/docs/Reproducible_Builds/
- F-Droid rebuild study, arXiv 2607.01890: https://arxiv.org/abs/2607.01890 ; forum thread: https://forum.f-droid.org/t/research-article-understanding-build-reproducibility-in-the-f-droid-ecosystem/34492
- Flutter on F-Droid: https://github.com/invoiceninja/flutter/issues/175 ; https://github.com/Piwigo/piwigo-flutter-app/pull/283 ; https://github.com/bikram-agarwal/ObtainX/issues/156
- Flutter app size: https://docs.flutter.dev/perf/app-size ; Flutter releases: https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json
- Flutter desktop led by Canonical: https://www.omgubuntu.co.uk/2026/05/flutter-desktop-canonical-maintained
- Android command-line tools: https://developer.android.com/tools/releases/cmdline-tools
- Tauri prerequisites: https://v2.tauri.app/start/prerequisites/ ; blog: https://v2.tauri.app/blog/
- Kotlin Multiplatform platforms: https://kotlinlang.org/docs/multiplatform/supported-platforms.html ; Compose compatibility: https://kotlinlang.org/docs/multiplatform/compose-compatibility-and-versioning.html
- Kotlin Benchmark leaderboard: https://kotlinlang.org/benchmark/ ; launch post: https://blog.jetbrains.com/kotlin/2026/07/introducing-the-kotlin-benchmark-evaluate-ai-coding-agents-on-real-world-kotlin-tasks/
- Release feeds, read at `https://github.com/<repo>/releases.atom`: flutter/flutter, facebook/react-native, expo/expo, JetBrains/compose-multiplatform, tauri-apps/tauri, dotnet/maui, ionic-team/capacitor, mozilla/uniffi-rs, espressif/esp-idf, raspberrypi/pico-sdk, zephyrproject-rtos/zephyr, arduino/arduino-cli, espressif/arduino-esp32, esp-rs/esp-hal, probe-rs/probe-rs, micropython/micropython, adafruit/circuitpython, tinygo-org/tinygo, esphome/esphome, home-assistant/core, arendst/Tasmota, swiftlang/swift, ZigEmbeddedGroup/microzig, rp-rs/rp-hal, embassy-rs/embassy
- crates.io: https://crates.io/crates/esp-hal , /embassy-executor , /embassy-rp , /embassy-stm32 , /embassy-nrf , /rp235x-hal , /probe-rs , /uniffi , /espflash
- npm: https://registry.npmjs.org/react-native , /expo , /@capacitor/core
- PyPI: https://pypi.org/project/esphome/ ; Zig: https://ziglang.org/download/index.json
- Maven: https://repo1.maven.org/maven2/org/jetbrains/kotlin/kotlin-stdlib/maven-metadata.xml ; https://repo1.maven.org/maven2/org/jetbrains/compose/runtime/runtime/maven-metadata.xml ; https://dl.google.com/dl/android/maven2/androidx/compose/compose-bom/maven-metadata.xml ; https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle/maven-metadata.xml
- Licenses, read from each repo's LICENSE file: esphome/esphome (MIT and GPL-3.0 split), Tasmota (GPL-3.0), arduino-esp32 (LGPL-2.1), esp-idf (Apache-2.0), pico-sdk (BSD-3), uniffi-rs (MPL-2.0), TinyGo (BSD-3), MicroPython and CircuitPython (MIT), home-assistant/core (Apache-2.0), swift-embedded-examples (Apache-2.0)
- esp-hal 1.0: https://developer.espressif.com/blog/2025/10/esp-hal-1/ ; https://github.com/esp-rs/esp-hal/releases/tag/esp-hal-v1.0.0
- EmbedAgent and EmbedBench, arXiv 2506.11003: https://arxiv.org/abs/2506.11003
- IoT-SkillsBench, arXiv 2603.19583: https://arxiv.org/html/2603.19583 (Tables 1 and 2 and the evaluation protocol)
- MobileDev-Bench: https://arxiv.org/html/2603.24946
- apksigcopier FAQ on newer apksigner: https://github.com/obfusk/apksigcopier ; apksigner: https://developer.android.com/tools/apksigner
- Embedded LLM benchmark, 27 models on ESP32: https://doi.org/10.3390/fi18020094
- Embedded Swift: https://github.com/swiftlang/swift-embedded-examples ; https://www.swift.org/get-started/embedded/
- MicroZig: https://github.com/ZigEmbeddedGroup/microzig
- Home Assistant quality scale: https://contributors.home-assistant.io/core/quality-scale/
