
# YouTube MPV

Terminal-based YouTube player using yt-dlp, mpv and fzf.

## Features

- Interactive YouTube search
- Interactive video quality selection
- Resolution and FPS selection
- Automatic best quality option
- Automatic retry after YouTube HTTP 403
- CPU usage overlay inside mpv
- Live FPS display
- 33ms OSD refresh interval
- No distracting terminal playback status

## Requirements

- Linux
- Bash
- mpv
- yt-dlp
- fzf

## Installation

Clone the repository:

```bash
git clone https://github.com/USERNAME/youtube-mpv.git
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
youtube2
```

Or search directly:

```bash
youtube2 LGR retro computers
```

Select a video and then choose the desired resolution and FPS.

## Uninstallation

```bash
./uninstall.sh
```

## License

MIT
