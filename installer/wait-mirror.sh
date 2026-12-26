#/bin/sh

MIRROR_ADDRESS="archive.ubuntu.com"

until ping -c 1 -W 1 "${MIRROR_ADDRESS}" >/dev/null 2>&1; do
    sleep 1
done

echo "${MIRROR_ADDRESS} is reachable!"
