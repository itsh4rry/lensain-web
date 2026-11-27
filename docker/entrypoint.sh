#!/bin/sh
set -eu

# 1. Sesuaikan port Connector Tomcat dengan variabel $PORT dari Railway / Render / Koyeb
APP_PORT="${PORT:-8080}"
SERVER_XML="/usr/local/tomcat/conf/server.xml"

sed -i "s/port=\"8080\"/port=\"${APP_PORT}\"/" "$SERVER_XML"

# 2. Aktifkan RemoteIpValve agar HTTPS dari reverse proxy Railway/Render terbaca benar oleh Tomcat
if ! grep -q "org.apache.catalina.valves.RemoteIpValve" "$SERVER_XML"; then
    sed -i 's|</Host>|  <Valve className="org.apache.catalina.valves.RemoteIpValve" protocolHeader="X-Forwarded-Proto" />\n      </Host>|' "$SERVER_XML"
fi

# 3. Pastikan direktori upload persisten tersedia
mkdir -p "${LENSAIN_UPLOAD_DIR:-/data/lensain-uploads}"

echo "Starting Lensa.in on Tomcat 10.1 (port=${APP_PORT}, upload_dir=${LENSAIN_UPLOAD_DIR:-/data/lensain-uploads})..."
exec catalina.sh run
