#!/bin/sh

mirror_address="${MIRROR_ADDRESS:-archive.ubuntu.com}"
mirror_host="${mirror_address#http://}"
mirror_host="${mirror_host#https://}"
mirror_host="${mirror_host%%/*}"
mirror_host="${mirror_host%%:*}"

until ping -c 1 -W 1 "${mirror_host}" >/dev/null 2>&1; do
    sleep 1
done

echo "${mirror_host} is reachable!"
