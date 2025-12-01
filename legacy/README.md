# RepCompanion v1 (Legacy)

Detta är den äldre versionen av RepCompanion-träningsapplikationen. Denna version innehåller den ursprungliga implementationen innan större refaktoriseringar och AI V3-implementationen.

## Översikt

RepCompanion v1 är en fullstack-applikation för träningsprogramgenerering med AI. Denna version använder en enklare AI-genereringsprocess jämfört med v2.

## Funktioner

- 🤖 **AI-genererade träningsprogram** - Använder DeepSeek för programgenerering
- 📱 **Web app** - React/Vite frontend
- 🏋️ **Övningsmatchning** - Grundläggande övningsmatchning
- 📊 **Progress tracking** - Spåra träningspass och progression
- 🎯 **Personliga mål** - Stöd för olika träningsmål
- 🏋️‍♂️ **Utrustningshantering** - Registrera gymutrustning

## Teknisk stack

### Frontend
- React 18
- Vite
- TypeScript
- Tailwind CSS

### Backend
- Node.js
- Express.js
- PostgreSQL med Drizzle ORM
- DeepSeek AI

## Installation

### Förutsättningar

- Node.js 20+
- PostgreSQL database
- DeepSeek API key

### Steg 1: Klona och installera

```bash
git clone <repository-url>
cd "RepCompanion 2"
npm install
```

### Steg 2: Konfigurera miljövariabler

Skapa `.env` fil med:

```bash
DATABASE_URL=postgresql://user:password@localhost:5432/repcompanion
DEEPSEEK_API_KEY=your_deepseek_api_key_here
PORT=5000
```

### Steg 3: Setup databas

```bash
npm run db:migrate
npm run seed:exercises
```

### Steg 4: Starta servern

```bash
npm run dev
```

## Skillnader från v2

- **Enklare AI-generering** - Enstegsprocess istället för tvåstegs
- **Färre AI-providers** - Endast DeepSeek stöds
- **Ingen React Native app** - Endast web app
- **Enklare övningsmatchning** - Mindre avancerad fuzzy matching

## API Dokumentation

Se [API_DOCUMENTATION.md](./API_DOCUMENTATION.md) för fullständig API-dokumentation.

## Status

⚠️ **Legacy version** - Denna version är inte längre under aktiv utveckling. Se [repcompanion-v2](https://github.com/yourusername/repcompanion-v2) för den senaste versionen.

## Licens

[Lägg till licens här]

