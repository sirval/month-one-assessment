#!/bin/bash
set -e
exec > /var/log/user-data.log 2>&1

yum update -y
amazon-linux-extras install -y epel
yum install -y https://download.postgresql.org/pub/repos/yum/reporpms/EL-7-x86_64/pgdg-redhat-repo-latest.noarch.rpm 2>/dev/null || true
yum install -y postgresql15-server postgresql15 postgresql15-contrib 2>/dev/null \
  || yum install -y postgresql-server postgresql postgresql-contrib

if command -v /usr/pgsql-15/bin/postgresql-15-setup &>/dev/null; then
  PG_SETUP="/usr/pgsql-15/bin/postgresql-15-setup"
  PG_SERVICE="postgresql-15"
  PSQL="/usr/pgsql-15/bin/psql"
  PG_HBA="/var/lib/pgsql/15/data/pg_hba.conf"
  PG_CONF="/var/lib/pgsql/15/data/postgresql.conf"
else
  PG_SETUP="postgresql-setup"
  PG_SERVICE="postgresql"
  PSQL="psql"
  PG_HBA="/var/lib/pgsql/data/pg_hba.conf"
  PG_CONF="/var/lib/pgsql/data/postgresql.conf"
fi

$PG_SETUP initdb || true
sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" "$PG_CONF"

cat >> "$PG_HBA" <<'EOF'
host    techcorp_db    appuser    10.0.0.0/16    md5
EOF

systemctl enable "$PG_SERVICE"
systemctl start  "$PG_SERVICE"
sleep 5

sudo -u postgres "$PSQL" <<'EOSQL'
CREATE DATABASE techcorp_db;
CREATE USER appuser WITH ENCRYPTED PASSWORD '@2025To2030';
GRANT ALL PRIVILEGES ON DATABASE techcorp_db TO appuser;
\c techcorp_db
CREATE TABLE IF NOT EXISTS health_check (
    id SERIAL PRIMARY KEY,
    checked_at TIMESTAMPTZ DEFAULT NOW(),
    status TEXT DEFAULT 'ok'
);
INSERT INTO health_check (status) VALUES ('Database initialized successfully');
EOSQL

sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

useradd -m -s /bin/bash techcorp-admin
echo "techcorp-admin:@2025To2030" | chpasswd
usermod -aG wheel techcorp-admin
echo "techcorp-admin ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/techcorp-admin