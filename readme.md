# Fraction Fling

## Project goals

Fraction Fling is an educational game for children ages 8–12. It teaches mental addition and subtraction of fractions by combining equation solving with slingshot gameplay. The intended secondary objectives include improving accuracy, reaction time, and confidence through repeated practice.

## Basic gameplay loop

1. A target displays a fraction problem.
2. The loaded ball shows a possible answer.
3. The player aims and launches the ball at the target with the matching problem.
4. Correct hits score points and provide positive feedback.
5. Incorrect hits use a life and provide negative feedback.
6. Difficulty increases as the player continues, with more challenging problems and faster or denser target activity.

## Project setup

This project was created with the Godot game engine.

### Prerequisites

- [Godot 4.7](https://godotengine.org/) or a compatible 4.x release
- Godot export templates for building distributable desktop or web releases
- Bash and `curl` only if you need to download the external sound effects
- Git Bash is sufficient for the asset script on Windows
- Node.js and [Wrangler](https://developers.cloudflare.com/workers/wrangler/) only for website deployment

### Running from source

1. Clone the repository.
2. Download the external sound effects with `bash download_assets.sh`, or obtain them using the links in [Assets](#assets).
3. Open `project.godot` in Godot.
4. Press <kbd>F5</kbd> or use **Run > Run Main Scene**.

### Controls

- **Left mouse button:** Aim and launch the loaded answer ball.
- **Touch:** Aim and tap to launch on a touch-enabled browser or device.
- **Menu controls:** Use the on-screen buttons.

## Building the project

Use Godot 4.7 and Godot's built-in export tools. The available presets are listed in [Export Presets](export_presets.cfg):

- **Web:** Exports a browser-playable HTML app.
- **Linux:** Exports a ZIP archive containing an executable for x86_64 systems.
- **Windows:** Exports a ZIP archive containing an executable for x86_64 systems.

Builds are exported to the [`builds`](./builds) directory. The web build is in [`builds/web`](./builds/web/).

To run a desktop build, extract the archive and run the executable for your operating system. To run the web build, serve the `builds/web/` directory with a local web server and open `Fraction_Fling_web.html` in your browser.

To create the exports:

1. Install the matching Godot export templates.
2. Open the project in Godot.
3. Select **Project > Export**.
4. Choose **Web**, **Linux**, or **Windows Desktop**.
5. Click **Export Project**.
6. For ZIP presets, export to the filename listed in `export_presets.cfg`.

## Testing

This repository currently has no automated test suite. Before submitting or releasing a change, run a manual smoke test:

- Launch the game from the main menu.
- Start a level and verify that targets and answer balls appear.
- Hit a correct target and verify that feedback and the score update.
- Hit an incorrect target and verify that the player loses a life or receives the expected feedback.
- Verify pause, settings, and menu navigation.
- Test the web export in a local browser and test each desktop export on its target operating system.
- Verify that the game remains responsive and that no script errors appear in the Godot console.

## Assets

### Sound effects

The sound files are not included in this repository. To download them into `Sprites/`, run `bash download_assets.sh` from the repository root. This requires Bash and `curl` (on Windows, you can use Git Bash). Alternatively, download the files from the links below and save them using the listed filenames:

- [Correct answer tone](https://assets.mixkit.co/active_storage/sfx/2870/2870.wav) — `Sprites/correct_sfx.wav`
- [Modern technology select](https://assets.mixkit.co/active_storage/sfx/3124/3124.wav) — `Sprites/mixkit-modern-technology-select-3124.wav`
- [Wrong electricity buzz](https://assets.mixkit.co/active_storage/sfx/955/955.wav) — `Sprites/incorrect_sfx.wav`
- [Lasso fast whip](https://assets.mixkit.co/active_storage/sfx/1513/1513.wav) — `Sprites/throw_projectile_sfx.wav`

The download script fetches the files locally; it does not grant permission to redistribute them. The Mixkit license restricts redistributing sound effects on their own or with source files. Review [Mixkit's license](https://mixkit.co/license/) and its current terms before committing or distributing downloaded assets.

### Other assets

- Godot Engine: [godotengine.org](https://godotengine.org/)

## Repository layout

- [`Script/`](./Script) - GDScript application, level, and object logic
- [`Scenes/`](./Scenes) - Main scenes and reusable scene nodes
- [`Sprites/`](./Sprites) - Images and audio assets
- [`docs/`](./docs) - Static project website and design documents
- [`builds/`](./builds) - Generated desktop and web export output
- [`project.godot`](./project.godot) - Godot project and engine configuration
- [`export_presets.cfg`](./export_presets.cfg) - Web, Linux, and Windows export settings

## Website

The website is a static project with Cloudflare Worker deployment support. With Node.js and Wrangler installed, change to the [`docs`](./docs) directory and run `npx wrangler deploy`.

Release build downloads are hosted at [downloads.reescodes.net](https://downloads.reescodes.net) and uploaded manually.

## Attributions

### Engine

- [Godot Engine](https://godotengine.org/)

### Music

“The Builder” by Kevin MacLeod ([Incompetech](https://incompetech.com/)), licensed under [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/).

### Mixkit sound effects

All Mixkit Sound effects are licensed under the [Mixkit Sound Effects Free License](https://mixkit.co/license/)

- Mixkit, “Wrong Electricity Buzz.” [Audio](https://assets.mixkit.co/active_storage/sfx/955/955.wav). Accessed December 2, 2026.
- Mixkit, “Modern Technology Select.” [Audio](https://assets.mixkit.co/active_storage/sfx/3124/3124.wav). Accessed December 2, 2026.
- Mixkit, “Correct Answer Tone.” [Audio](https://assets.mixkit.co/active_storage/sfx/2870/2870.wav). Accessed December 2, 2026.
- Mixkit, “Lasso Fast Whip.” [Audio](https://assets.mixkit.co/active_storage/sfx/1513/1513.wav). Accessed December 2, 2026.
