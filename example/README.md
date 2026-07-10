# lottie_plus example

Focused showcase app for every `lottie_plus` feature.

## Run

```sh
cd example
flutter run
```

## Assets (10 files)

| File | Used for |
|------|----------|
| `heart.json` | Markers, state machine, animation builder, timeline |
| `loading.json` | Scroll interaction, composer |
| `thumbs_up.json` | Gesture presets, composer |
| `fireworks.json` | Composer layered clip |
| `gradient.json` | Runtime theme |
| `menu.json` | Drag & swipe interactions |
| `sticker.json` | Pinch interaction |
| `logo.json` | Hero transitions |
| `wave.json` | Analytics demo |
| `envelope.json` | Samples gallery |

Network prefetch uses a remote Mobilo animation — no extra asset required.

## Structure

```
lib/
  main.dart                 → entry point
  showcase/
    app.dart                → theme + smart cache setup
    assets.dart             → asset path constants
    home_page.dart          → feature menu
    demos/                  → one screen per feature
    widgets/demo_page.dart  → shared layout
```

Each menu item maps to one package capability — interactions, gestures, markers, state machine, animation builder, composer, theme, hero, prefetch, analytics, timeline, and the samples gallery.
