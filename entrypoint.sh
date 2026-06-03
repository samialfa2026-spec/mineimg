#!/usr/bin/env bash

# Function to perform Bitping auto login
performBitpingLogin() {
    echo "Attempting Bitping login for $BITPING_EMAIL..."
    expect -c "
    spawn bitpingd login
    expect \"Email:\"
    send \"$BITPING_EMAIL\r\"
    expect \"Password:\"
    send \"$BITPING_PASSWORD\r\"
    expect eof
    "
}

# 1. Handle Bitping Login
if [ -z "$BITPING_EMAIL" ] || [ -z "$BITPING_PASSWORD" ]; then
    echo "Warning: BITPING_EMAIL and BITPING_PASSWORD not set. Bitping might not work."
else
    if [ ! -f "$NODE_DB_PATH" ]; then
        performBitpingLogin
    else
        echo "Bitping already logged in."
    fi
fi

# 2. Check for Proxyrack UUID
if [ -z "$PROXYRACK_UUID" ]; then
    echo "Warning: PROXYRACK_UUID not set. Generating a random one..."
    export PROXYRACK_UUID=$(cat /dev/urandom | LC_ALL=C tr -dc 'A-F0-9' | dd bs=1 count=64 2>/dev/null)
    echo "Generated UUID: $PROXYRACK_UUID"
fi

# 3. Check for Repocket Credentials
if [ -z "$RP_EMAIL" ] || [ -z "$RP_API_KEY" ]; then
    echo "Warning: RP_EMAIL and RP_API_KEY not set. Repocket will not start correctly."
fi

# Start Supervisor to manage all processes
echo "Starting Supervisor..."
exec supervisord -c /etc/supervisor/conf.d/supervisord.conf
