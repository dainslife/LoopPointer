<img src="Resources/icon.png" width="128" alt="LoopPointer icon: a snake about to bite its own tail">

# LoopPointer: wrap your mouse cursor around screen edges on macOS

**English** · [한국어](README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [Español](README.es.md)

A tiny, free, open-source menu bar app that lets the **mouse cursor wrap around dual monitors on a Mac**. Push the pointer off the right edge of your right screen and it comes back on the left edge of your left screen, and the other way round. Two displays become one continuous loop.

```
   ┌──────────────────┐┌────────────┐
┌─▶│ external monitor ││  MacBook   │──┐
│  └──────────────────┘└────────────┘  │
└──────────────────────────────────────┘
```

macOS only lets the cursor cross where two displays touch. LoopPointer connects the two outer edges as well.

## Features

- **Cursor wraparound in both directions**, left to right and right to left.
- **No pause after wrapping.** macOS normally ignores the mouse for about 0.25 s after an app moves the pointer. LoopPointer removes that pause and carries your flick through to the other side.
- **No dead zones between monitors of different heights.** If your displays don't line up, part of the shared edge is a wall. LoopPointer lets the cursor through at the nearest height.
- **Hot corner friendly.** Corners you assigned in System Settings are left alone.
- **No Accessibility permission needed.** It only watches mouse movement and moves the pointer.
- **Optional looping while you drag** windows and files, and launch at login.
- Written in Swift. The app is well under 1 MB, with no network access and no analytics.

## Install

1. Download `LoopPointer.zip` from [Releases](https://github.com/dainslife/LoopPointer/releases/latest) and unzip it.
2. Move `LoopPointer.app` to your Applications folder and open it.
3. The app is not notarized by Apple, so macOS blocks it the first time. Go to **System Settings → Privacy & Security** and click **Open Anyway**.

Prefer to build it yourself? You need Xcode:

```bash
git clone https://github.com/dainslife/LoopPointer.git
cd LoopPointer
./build.sh install
```

## Usage

LoopPointer starts working as soon as it opens. Click its menu bar icon for options.

**Can't see the icon?** Menu bar managers may hide it. Open LoopPointer again from Spotlight and the same menu appears at your pointer.

## Requirements and limits

- Exactly **two displays, arranged side by side**. With any other arrangement the app waits and does nothing.
- Built for macOS 13 or later. So far tested only on macOS 27 with Apple silicon, so reports from other setups are welcome.
- The pause removal relies on an old, deprecated macOS function. If Apple removes it, wrapping still works but the short pause returns.

## FAQ

### Can macOS wrap the cursor around screen edges without an app?

There is no built-in setting for it. System Settings → Displays → Arrange only controls where displays touch.

### How do I make the mouse go from the right monitor to the left monitor on a Mac?

Place the displays side by side in System Settings → Displays → Arrange, then run LoopPointer. Moving past the outer edge of either screen takes you to the other one.

### Why does my cursor get stuck between two monitors?

The displays have different heights or are offset, so part of the edge has no screen next to it. LoopPointer passes the cursor through those spots.

### Does it work with three monitors, stacked monitors or a single screen?

Not yet. Please open an issue if you need it.

## Alternatives

If LoopPointer doesn't fit your setup, look at [Infinity Monitor](https://apps.apple.com/us/app/id894419406), [Infinite Loop](https://apps.apple.com/us/app/id1448127487), [Cursor Teleporter](https://apps.apple.com/app/cursor-teleporter/id6471482080) or [Warp Mouse](https://apps.apple.com/us/app/warp-mouse/id814845874?mt=12), which are paid, or [Wraparound](https://www.macupdate.com/app/mac/19599/wraparound), which is free but was last updated in 2017.

## License

[AGPL-3.0](LICENSE). You are free to use, change and share LoopPointer, but if you distribute a modified version, you must release its source under the same license. Versions 0.1.0 and 0.1.1 were released under MIT.
