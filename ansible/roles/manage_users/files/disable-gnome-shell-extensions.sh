for ext in web-search-provider@ubuntu.com snapd-search-provider@canonical.com snapd-prompting@canonical.com; do
  sudo dpkg-divert --add --rename --divert /usr/share/gnome-shell/extensions/${ext}/metadata.json.disabled /usr/share/gnome-shell/extensions/${ext}/metadata.json
done
