# RepCompanion Merged

Detta är ett merged projekt som kombinerar bästa delarna från RepCompanion v1, v2 och iOS-native appen.

## Översikt

Detta projekt innehåller:
- **Huvudprojekt** (från v2) - Den senaste och mest uppdaterade versionen
- **Legacy kod** (från v1) - Äldre implementationer för referens
- **iOS Native app** - Native Swift iOS-applikation

## Projektstruktur

```
RepCompanion-Merged/
├── client/              # Web frontend (från v2)
├── server/              # Backend (från v2)
├── shared/               # Delad kod (från v2)
├── RepCompanionMobile/   # React Native app Expo ~52 (från v2)
├── RepCompanionMobile54/ # React Native app Expo ~54 (från v2)
├── ios-native/          # Native Swift iOS app
│   └── RepCompanioniOS/
├── legacy/               # Äldre kod från v1 (för referens)
└── attached_assets/     # Design och referensmaterial
```

## Vad är inkluderat?

### Från v2 (Huvudprojekt)
- ✅ AI V3 tvåstegsgenerering
- ✅ Förbättrad övningsmatchning med fuzzy matching
- ✅ Beskrivande template-namn
- ✅ Status endpoint för programgenerering
- ✅ Multi-provider AI-stöd (OpenAI, Gemini, DeepSeek)
- ✅ React Native mobilappar
- ✅ Förbättrad felhantering

### Från v1 (Legacy)
- 📁 Lagrad i `legacy/` mappen för referens
- Innehåller äldre AI-implementationer
- Användbart för att förstå utvecklingshistoriken

### iOS Native App
- 📱 Native Swift iOS-applikation
- 📁 Lagrad i `ios-native/RepCompanioniOS/`
- Inkluderar SwiftUI views, services och models

## Installation

Följ samma instruktioner som i [repcompanion-v2 README](./README.md) (detta projekt är baserat på v2).

## Merge-processen

Detta projekt skapades genom att:

1. **Kopiera v2 som bas** - Den senaste och mest uppdaterade versionen
2. **Lägga till legacy kod** - Från v1 i `legacy/` mappen för referens
3. **Inkludera iOS app** - Native Swift-appen från separat projekt

### Varför denna struktur?

- **v2 som bas**: Den innehåller de senaste förbättringarna och bugfixarna
- **Legacy för referens**: Äldre kod kan vara användbar för att förstå utvecklingshistoriken
- **iOS separat**: Native iOS-appen är ett separat projekt men ingår här för kompletthet

## Utveckling

### Web & Backend
Se huvud-README för instruktioner om utveckling av web och backend.

### iOS Native App
iOS-appen finns i `ios-native/RepCompanioniOS/`. För att öppna i Xcode:

```bash
cd ios-native/RepCompanioniOS
open RepCompanion\ 2.xcodeproj
```

## Bidrag

Detta är ett test-projekt för att kombinera olika versioner. För aktiv utveckling, se:
- [repcompanion-v2](https://github.com/yourusername/repcompanion-v2) - Huvudprojekt
- [repcompanion-v1](https://github.com/yourusername/repcompanion-v1) - Legacy version

## Licens

[Lägg till licens här]

## Changelog

### Merged Version
- Kombinerat v1, v2 och iOS native app
- v2 som huvudprojekt
- Legacy kod i `legacy/` mappen
- iOS app i `ios-native/` mappen
