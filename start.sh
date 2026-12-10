#!/bin/sh
BDIR=$(pwd)
trap _exit INT QUIT TERM

_exit() {
    printf '\033[0;31;31m%b\033[0m' "\nThe script has been terminated. Cleaning up temp files...\n"
    rm -f temp_*.txt temp_*.txt.clean *.txt.tmp
    cd "$BDIR" || exit 1
    exit 1
}

del() {
    if [ -d "$1" ]; then
        rm -rf "$1"
    elif [ -f "$1" ]; then
        rm -f "$1"
    fi
}

proxy() {
    proto="$1"
    url="$2"
    tmp="temp_${proto}.txt"
    clean="${tmp}.clean"

    del "$tmp"
    del "$clean"

    if ! curl -fsSL --connect-timeout 10 --max-time 30 -o "$tmp" "$url"; then
        printf 'Warning: failed to fetch %s\n' "$url" >&2
        del "$tmp"
        return 1
    fi

    # Append a trailing newline so sed/grep never drop an incomplete last line,
    # strip CR and surrounding whitespace, and filter valid IP:PORT entries.
    (cat "$tmp"; printf '\n') \
        | tr -d '\r' \
        | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' \
        | grep -E '^[0-9]{1,3}(\.[0-9]{1,3}){3}:[0-9]{1,5}$' > "$clean" || true

    if [ -s "$clean" ]; then
        cat "$clean" >> "${proto}.txt"
        sed "s|^|${proto}://|" "$clean" | tee -a "${proto}_with_protocol.txt" >> all.txt
    fi

    del "$tmp"
    del "$clean"
}

del file
mkdir -p file
cd file || exit 1

# http
proxy "http" "https://fastly.jsdelivr.net/gh/jetkai/proxy-list@main/online-proxies/txt/proxies-http.txt"
proxy "http" "https://www.proxy-list.download/api/v1/get?type=http"
proxy "http" "https://raw.githubusercontent.com/TheSpeedX/PROXY-List/master/http.txt"
proxy "http" "https://cdn.jsdelivr.net/gh/monosans/proxy-list@main/proxies/http.txt"
# https
proxy "https" "https://fastly.jsdelivr.net/gh/jetkai/proxy-list@main/online-proxies/txt/proxies-https.txt"
proxy "https" "https://fastly.jsdelivr.net/gh/roosterkid/openproxylist@main/HTTPS_RAW.txt"
proxy "https" "https://www.proxy-list.download/api/v1/get?type=https"
# socks4
proxy "socks4" "https://fastly.jsdelivr.net/gh/jetkai/proxy-list@main/online-proxies/txt/proxies-socks4.txt"
proxy "socks4" "https://fastly.jsdelivr.net/gh/TheSpeedX/PROXY-List@master/socks4.txt"
proxy "socks4" "https://fastly.jsdelivr.net/gh/roosterkid/openproxylist@main/SOCKS4_RAW.txt"
proxy "socks4" "https://www.proxy-list.download/api/v1/get?type=socks4"
proxy "socks4" "https://cdn.jsdelivr.net/gh/monosans/proxy-list@main/proxies/socks4.txt"
# socks5
proxy "socks5" "https://fastly.jsdelivr.net/gh/jetkai/proxy-list@main/online-proxies/txt/proxies-socks5.txt"
proxy "socks5" "https://fastly.jsdelivr.net/gh/hookzof/socks5_list@master/proxy.txt"
proxy "socks5" "https://fastly.jsdelivr.net/gh/TheSpeedX/PROXY-List@master/socks5.txt"
proxy "socks5" "https://fastly.jsdelivr.net/gh/roosterkid/openproxylist@main/SOCKS5_RAW.txt"
proxy "socks5" "https://www.proxy-list.download/api/v1/get?type=socks5"
proxy "socks5" "https://raw.githubusercontent.com/TheSpeedX/PROXY-List/master/socks5.txt"
proxy "socks5" "https://api.proxyscrape.com/v2/?request=getproxies&protocol=socks5&timeout=10000&country=all&simplified=true"
proxy "socks5" "https://cdn.jsdelivr.net/gh/monosans/proxy-list@main/proxies/socks5.txt"
proxy "socks5" "https://cdn.jsdelivr.net/gh/clarketm/proxy-list@master/proxy-list-raw.txt"
proxy "socks5" "https://cdn.jsdelivr.net/gh/manuGMG/proxy-365@main/SOCKS5.txt"
proxy "socks5" "https://caliph.my.id/proxy/socks5.txt"
proxy "socks5" "https://cdn.jsdelivr.net/gh/hookzof/socks5_list@master/proxy.txt"

for f in *.txt; do
    [ -f "$f" ] || continue
    if awk '!seen[$0]++' "$f" > "${f}.tmp"; then
        mv "${f}.tmp" "$f"
    else
        rm -f "${f}.tmp"
    fi
done

cd "$BDIR" || exit 1
printf '\033[0;31;32m%b\033[0m' "\nDone!\n"
