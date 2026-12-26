CREATE EXTENSION IF NOT EXISTS btree_gist;

-- 1. Subnets
CREATE TABLE subnets (
    id SERIAL PRIMARY KEY,
    cidr CIDR NOT NULL UNIQUE,
    vlan_id INT,
    gateway INET,
    description TEXT,
    CONSTRAINT no_overlapping_subnets EXCLUDE USING gist (cidr inet_ops WITH &&)
);

-- 2. Hosts (Server vs. Workstation, plus Gateway/Router flag)
CREATE TABLE hosts (
    id SERIAL PRIMARY KEY,
    hostname VARCHAR(255) NOT NULL UNIQUE,
    role VARCHAR(32) NOT NULL CHECK (role IN ('Server', 'Workstation')),
    is_gateway BOOLEAN NOT NULL DEFAULT FALSE,
    install_state VARCHAR(32) NOT NULL DEFAULT 'new',
    vars JSONB NOT NULL DEFAULT '{}'::jsonb
);

-- 3. Multi-NIC Interfaces
CREATE TABLE interfaces (
    id SERIAL PRIMARY KEY,
    host_id INT NOT NULL REFERENCES hosts(id) ON DELETE CASCADE,
    name VARCHAR(32) NOT NULL,                 -- e.g., 'eth0', 'mgmt0', 'storage0'
    mac_address MACADDR NOT NULL UNIQUE,
    ip INET NOT NULL UNIQUE,
    subnet_id INT NOT NULL REFERENCES subnets(id) ON DELETE RESTRICT,
    is_management BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE (host_id, name)
);

-- Enforce at most ONE management NIC per host (works for both single-NIC and multi-NIC)
CREATE UNIQUE INDEX one_mgmt_nic_per_host
    ON interfaces (host_id)
    WHERE is_management = TRUE;

ALTER TABLE interfaces
    ADD COLUMN use_dhcp BOOLEAN NOT NULL DEFAULT FALSE,
    ALTER COLUMN ip DROP NOT NULL,
    ADD CONSTRAINT ip_or_dhcp_check CHECK (
        (use_dhcp = TRUE) OR (use_dhcp = FALSE AND ip IS NOT NULL)
    );
