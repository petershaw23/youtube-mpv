
# YouTube MPV

Terminal-based YouTube player using yt-dlp, mpv and fzf.

## Features

- Interactive YouTube search
- Interactive video quality selection
- Resolution and FPS selection
- Automatic best quality option
- Quality menu reopens after HTTP 403 or playback errors
- AV1 streams are excluded
- CPU usage overlay (only in this player, not in other mpv sessions)
- Live FPS display
- Overlay updates once per second and keeps other OSD messages visible
- No distracting terminal playback status

## Requirements

- Linux
- Bash
- mpv
- yt-dlp (keep it up to date)
- [Deno](https://github.com/yt-dlp/yt-dlp/issues/15012) or another JavaScript runtime supported by yt-dlp
- fzf

## Installation

Clone the repository:

```bash
git clone https://github.com/petershaw23/youtube-mpv.git
cd youtube-mpv
```

Run the installer:

```bash
chmod +x install.sh
./install.sh
```

Make sure ~/.local/bin is in your PATH:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## Usage

Search YouTube:

```bash
youtube
```

Or search directly:

```bash
youtube LGR retro computers
```

Select a video and then choose the desired resolution and FPS.

## Uninstallation

```bash
./uninstall.sh
```

## License

MIT
