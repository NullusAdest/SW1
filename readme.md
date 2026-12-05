# Fraction Fling

## Project goals

Fraction Fling is an educational game for children ages 8–12. It aims to teach math skills such as mental addition and subtraction of fractions through a fun, interactive way to work with equations.

## Basic gameplay loop

Players launch balls to form and complete equations. The game provides live feedback as players try to solve each problem.

## Project setup

This project was created with the Godot game engine.

## Building the project

Use Godot's built-in export tools. The available presets are listed in [Export Presets](export_presets.cfg):

- **Web:** Exports a browser-playable HTML app.
- **Linux:** Exports a ZIP archive containing an executable for x86_64 systems.
- **Windows:** Exports a ZIP archive containing an executable for x86_64 systems.

Builds are exported to the [`builds`](./builds) directory. The web build is in [`builds/web`](./builds/web/).

To run a desktop build, extract the archive and run the executable for your operating system. To run the web build, serve the `builds/web/` directory with a local web server and open `Fraction_Fling_web.html` in your browser.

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

### Music

“The Builder” by Kevin MacLeod ([Incompetech](https://incompetech.com/)), licensed under [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/).

### Mixkit sound effects

- Mixkit, “Wrong Electricity Buzz.” [Audio](https://assets.mixkit.co/active_storage/sfx/955/955.wav). Accessed December 2, 2026.
- Mixkit, “Modern Technology Select.” [Audio](https://assets.mixkit.co/active_storage/sfx/3124/3124.wav). Accessed December 2, 2026.
- Mixkit, “Correct Answer Tone.” [Audio](https://assets.mixkit.co/active_storage/sfx/2870/2870.wav). Accessed December 2, 2026.
- Mixkit, “Lasso Fast Whip.” [Audio](https://assets.mixkit.co/active_storage/sfx/1513/1513.wav). Accessed December 2, 2026.

## Website

The website is hosted using a Cloudflare Worker. To deploy it, run `npx wrangler deploy` from the [`docs`](./docs) directory.

Release build downloads are hosted at [downloads.reescodes.net](https://downloads.reescodes.net) and uploaded manually.