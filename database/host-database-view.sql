CREATE VIEW v_ansible_inventory AS
SELECT
    h.id          AS host_id,
    h.hostname,
    h.role,
    h.is_gateway,
    h.install_state,
    h.vars,
    i.name        AS nic_name,
    i.mac_address::text AS mac_address,
    i.ip_mode,
    host(i.ip)    AS ip,
    masklen(s.cidr) AS prefix_len,
    s.vlan_id,
    host(s.gateway) AS gateway,
    i.is_management
FROM hosts h
JOIN interfaces i ON i.host_id = h.id
JOIN subnets s    ON s.id = i.subnet_id
ORDER BY h.id, i.is_management DESC, i.name ASC;
