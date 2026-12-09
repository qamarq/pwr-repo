#!/bin/zsh
cd "$(dirname "$0")"
for f in uc*.py; do
  n=${f%.py}
  python3 $f
  W=$(grep -o 'width="[0-9.]*"' $n.svg | head -1 | grep -o '[0-9.]*'); H=$(grep -o 'height="[0-9.]*"' $n.svg | head -1 | grep -o '[0-9.]*')
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 --window-size=${W%.*},${H%.*} --default-background-color=FFFFFFFF --screenshot="$PWD/../../png/act/a${n#uc}.png" "file://$PWD/$n.svg" 2>/dev/null
done
