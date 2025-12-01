#!/bin/bash

# Script to keep backend server alive - automatically restarts if it crashes
# Usage: ./keep-server-alive.sh

PORT=${PORT:-5001}
NODE_ENV=${NODE_ENV:-development}
CHECK_INTERVAL=10  # Check every 10 seconds
LOG_FILE="server-keepalive.log"

echo "🔄 Starting server keep-alive monitor..."
echo "📝 Logs: $LOG_FILE"
echo "⏱️  Check interval: ${CHECK_INTERVAL}s"
echo ""

# Function to check if server is responding
check_server_health() {
    curl -s "http://localhost:$PORT/api/equipment/catalog" > /dev/null 2>&1
    return $?
}

# Function to start server
start_server() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] 🚀 Starting server..." | tee -a "$LOG_FILE"
    cd "$(dirname "$0")"
    
    PORT=$PORT NODE_ENV=$NODE_ENV npx tsx server/index.ts >> "$LOG_FILE" 2>&1 &
    SERVER_PID=$!
    echo $SERVER_PID > server.pid
    
    # Wait for server to start
    sleep 5
    
    # Verify it's running
    if check_server_health; then
        echo "[$(date +'%Y-%m-%d %H:%M:%S')] ✅ Server started (PID: $SERVER_PID)" | tee -a "$LOG_FILE"
        return 0
    else
        echo "[$(date +'%Y-%m-%d %H:%M:%S')] ❌ Server failed to start" | tee -a "$LOG_FILE"
        return 1
    fi
}

# Function to stop server
stop_server() {
    if [ -f "server.pid" ]; then
        PID=$(cat server.pid)
        if ps -p "$PID" > /dev/null 2>&1; then
            kill "$PID" 2>/dev/null || true
        fi
        rm -f server.pid
    fi
}

# Trap signals to cleanup
trap 'echo "[$(date +%Y-%m-%d\ %H:%M:%S)] 🛑 Stopping keep-alive monitor..."; stop_server; exit 0' SIGINT SIGTERM

# Start server initially
start_server

# Monitor loop
while true; do
    sleep $CHECK_INTERVAL
    
    if ! check_server_health; then
        echo "[$(date +'%Y-%m-%d %H:%M:%S')] ⚠️  Server not responding, restarting..." | tee -a "$LOG_FILE"
        stop_server
        sleep 2
        start_server
    fi
done


