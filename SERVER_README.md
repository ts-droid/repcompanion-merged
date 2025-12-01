# Backend Server - Säkerställ att servern alltid körs

## Snabbstart

### Alternativ 1: Automatisk start med keep-alive (Rekommenderas)
Detta startar servern och startar om den automatiskt om den kraschar:

```bash
npm run dev:keepalive
```

Eller direkt:
```bash
./keep-server-alive.sh
```

### Alternativ 2: Manuell start med status-kontroll
```bash
npm run server:start
```

Kontrollera status:
```bash
npm run server:status
```

## Kommandon

### Starta servern
```bash
npm run server:start
# eller
./start-server.sh start
```

### Stoppa servern
```bash
npm run server:stop
# eller
./start-server.sh stop
```

### Starta om servern
```bash
npm run server:restart
# eller
./start-server.sh restart
```

### Kontrollera status
```bash
npm run server:status
# eller
./start-server.sh status
```

## Keep-Alive Monitor

För att säkerställa att servern alltid körs, använd keep-alive scriptet:

```bash
./keep-server-alive.sh
```

Detta script:
- ✅ Startar servern automatiskt
- ✅ Kontrollerar hälsan var 10:e sekund
- ✅ Startar om servern automatiskt om den kraschar
- ✅ Loggar allt till `server-keepalive.log`

### Stoppa keep-alive
Tryck `Ctrl+C` för att stoppa monitor-scriptet och servern.

## Port och Miljövariabler

Standard port: `5001`

För att ändra port:
```bash
PORT=5002 npm run dev:keepalive
```

## Felsökning

### Servern startar inte
1. Kontrollera att porten inte är upptagen:
   ```bash
   lsof -i :5001
   ```

2. Kontrollera loggar:
   ```bash
   tail -f server.log
   # eller för keep-alive
   tail -f server-keepalive.log
   ```

3. Kontrollera att `.env` finns och innehåller `DATABASE_URL`

### Servern svarar inte
1. Kontrollera status:
   ```bash
   npm run server:status
   ```

2. Testa endpoint:
   ```bash
   curl http://localhost:5001/api/equipment/catalog
   ```

3. Starta om servern:
   ```bash
   npm run server:restart
   ```

## Automatisk start vid systemstart (macOS)

För att starta servern automatiskt när datorn startar:

1. Skapa en LaunchAgent:
```bash
mkdir -p ~/Library/LaunchAgents
```

2. Skapa filen `~/Library/LaunchAgents/com.repcompanion.server.plist`:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.repcompanion.server</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>/Users/thomassoderberg/Downloads/RepCompanion/keep-server-alive.sh</string>
    </array>
    <key>WorkingDirectory</key>
    <string>/Users/thomassoderberg/Downloads/RepCompanion</string>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/Users/thomassoderberg/Downloads/RepCompanion/server-launchd.log</string>
    <key>StandardErrorPath</key>
    <string>/Users/thomassoderberg/Downloads/RepCompanion/server-launchd-error.log</string>
</dict>
</plist>
```

3. Ladda in agenten:
```bash
launchctl load ~/Library/LaunchAgents/com.repcompanion.server.plist
```

4. Starta servern:
```bash
launchctl start com.repcompanion.server
```

5. Kontrollera status:
```bash
launchctl list | grep repcompanion
```

## Tips

- Använd `npm run dev:keepalive` för utveckling - det startar servern och håller den vid liv
- Kontrollera `server-keepalive.log` om servern kraschar ofta
- Använd `npm run server:status` för att snabbt kontrollera om servern körs


