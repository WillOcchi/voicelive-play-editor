#!/bin/bash
# Double-click or run from terminal to start the VoiceLive Play Editor. Keep this window open while you use it.
cd "$(dirname "$0")" || exit 1
PORT=8730
URL="http://localhost:$PORT"

if curl -s -o /dev/null "$URL/api/status"; then
  echo "The editor is already running. Opening it…"
  xdg-open "$URL"
  exit 0
fi

if ! .venv/bin/python -c "import rtmidi" >/dev/null 2>&1; then
  echo "First-time setup. This takes about a minute."
  # python-rtmidi needs ALSA development headers to build on Linux.
  # Check for the header file directly — pkg-config may not be installed.
  if [ ! -f /usr/include/alsa/asoundlib.h ] && [ ! -f /usr/local/include/alsa/asoundlib.h ]; then
    echo
    echo "Your Linux system needs the ALSA development files first."
    echo "Install them with your package manager, for example:"
    echo
    echo "  Debian/Ubuntu:  sudo apt install libasound2-dev"
    echo "  Fedora:         sudo dnf install alsa-lib-devel"
    echo "  Arch:           sudo pacman -S alsa-lib"
    echo
    echo "Then run Start Editor again."
    read -r -p "Press Return to close this window."
    exit 1
  fi
  rm -rf .venv
  if ! { python3 -m venv .venv && .venv/bin/pip install --quiet --disable-pip-version-check python-rtmidi; }; then
    echo
    echo "Setup didn't finish. Check the internet connection and try again,"
    echo "or take a screenshot of this window."
    read -r -p "Press Return to close this window."
    exit 1
  fi
  echo "Setup done."
fi

(sleep 1.5; xdg-open "$URL") &
echo
echo "VoiceLive Play Editor is running at $URL"
echo "Keep this window open while you use the editor. Close it to stop."
echo "If the pedal shows as not found: check the USB cable, and quit VoiceSupport."
exec .venv/bin/python server.py "$PORT"
