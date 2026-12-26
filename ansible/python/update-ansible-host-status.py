#!/usr/bin/env python3
import sys
import yaml

def update_host(node, target_host, new_status):
    if isinstance(node, dict):
        if 'hosts' in node and isinstance(node['hosts'], dict):
            if target_host in node['hosts']:
                if node['hosts'][target_host] is None:
                    node['hosts'][target_host] = {}
                node['hosts'][target_host]['INSTALL_STATUS'] = new_status
        for v in node.values():
            update_host(v, target_host, new_status)

def main():
    if len(sys.argv) != 4:
        print(f"Usage: {sys.argv[0]} <inventory_file> <hostname> <status>", file=sys.stderr)
        sys.exit(1)

    inv_file, target_host, new_status = sys.argv[1], sys.argv[2], sys.argv[3]

    with open(inv_file, 'r', encoding='utf-8') as fh:
        data = yaml.safe_load(fh)

    update_host(data, target_host, new_status)

    with open(inv_file, 'w', encoding='utf-8') as fh:
        yaml.safe_dump(data, fh, default_flow_style=False, sort_keys=False, allow_unicode=True, width=600)

if __name__ == "__main__":
    main()
