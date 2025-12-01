#!/bin/bash

# Script to ensure backend server is always running
# Usage: ./start-server.sh

PORT=${PORT:-5001}
NODE_ENV=${NODE_ENV:-development}
PID_FILE="server.pid"
LOG_FILE="server.log"

# Function to check if server is running
check_server() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            # Check if the port is actually responding
            if curl -s "http://localhost:$PORT/api/equipment/catalog" > /dev/null 2>&1; then
                return 0  # Server is running
            else
                # PID exists but server not responding - clean up
                echo "⚠️  Server process exists but not responding, cleaning up..."
                kill "$PID" 2>/dev/null || true
                rm -f "$PID_FILE"
            fi
        else
            # PID file exists but process is dead
            rm -f "$PID_FILE"
        fi
    fi
    return 1  # Server is not running
}

# Function to start server
start_server() {
    echo "🚀 Starting backend server on port $PORT..."
    cd "$(dirname "$0")"
    
    # Start server in background
    PORT=$PORT NODE_ENV=$NODE_ENV npx tsx server/index.ts > "$LOG_FILE" 2>&1 &
    SERVER_PID=$!
    
    # Save PID
    echo $SERVER_PID > "$PID_FILE"
    
    # Wait a moment and check if it started successfully
    sleep 3
    
    if check_server; then
        echo "✅ Server started successfully (PID: $SERVER_PID)"
        echo "📝 Logs: $LOG_FILE"
        echo "🔗 Server: http://localhost:$PORT"
        return 0
    else
        echo "❌ Server failed to start. Check $LOG_FILE for errors."
        rm -f "$PID_FILE"
        return 1
    fi
}

# Function to stop server
stop_server() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo "🛑 Stopping server (PID: $PID)..."
            kill "$PID" 2>/dev/null || true
            rm -f "$PID_FILE"
            echo "✅ Server stopped"
        else
            echo "⚠️  Server process not found"
            rm -f "$PID_FILE"
        fi
    else
        echo "ℹ️  Server is not running"
    fi
}

# Function to restart server
restart_server() {
    stop_server
    sleep 1
    start_server
}

# Function to show server status
status_server() {
    if check_server; then
        PID=$(cat "$PID_FILE")
        echo "✅ Server is running (PID: $PID)"
        echo "🔗 URL: http://localhost:$PORT"
        
        # Test endpoint
        if curl -s "http://localhost:$PORT/api/equipment/catalog" > /dev/null 2>&1; then
            EQUIPMENT_COUNT=$(curl -s "http://localhost:$PORT/api/equipment/catalog" | grep -o '"id"' | wc -l | tr -d ' ')
            echo "📊 Equipment catalog: $EQUIPMENT_COUNT items"
        fi
    else
        echo "❌ Server is not running"
    fi
}

# Main command handling
case "${1:-start}" in
    start)
        if check_server; then
            echo "ℹ️  Server is already running"
            status_server
        else
            start_server
        fi
        ;;
    stop)
        stop_server
        ;;
    restart)
        restart_server
        ;;
    status)
        status_server
        ;;
    *)
        echo "Usage: $0 {start|stop|restart|status}"
        echo ""
        echo "Commands:"
        echo "  start   - Start the server (default)"
        echo "  stop    - Stop the server"
        echo "  restart - Restart the server"
        echo "  status  - Check server status"
        exit 1
        ;;
esac


