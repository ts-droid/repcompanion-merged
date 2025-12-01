# Merge Notes

Detta dokument beskriver vad som mergades och varför.

## Merge-datum
[Lägg till datum]

## Källprojekt

### repcompanion-v2
- **Plats**: `/Users/thomassoderberg/Downloads/RepCompanion`
- **Status**: Senaste versionen
- **Används som**: Huvudprojekt (bas)

### repcompanion-v1
- **Plats**: `/Users/thomassoderberg/Downloads/RepCompanion 2`
- **Status**: Legacy version
- **Används som**: Referens (lagrad i `legacy/`)

### iOS Native App
- **Plats**: `/Users/thomassoderberg/.gemini/antigravity/scratch/test/RepCompanion 2/RepCompanioniOS`
- **Status**: Native Swift iOS-app
- **Används som**: iOS implementation (lagrad i `ios-native/`)

## Merge-strategi

### 1. Huvudprojekt (v2)
Alla filer från v2 kopierades som huvudprojekt eftersom:
- Den innehåller de senaste förbättringarna
- AI V3 implementation
- Förbättrad övningsmatchning
- Bättre felhantering
- Multi-provider AI-stöd

### 2. Legacy kod (v1)
Äldre kod från v1 kopierades till `legacy/` mappen för:
- Referens för utvecklingshistorik
- Jämförelse mellan versioner
- Möjlighet att återanvända gamla implementationer om nödvändigt

### 3. iOS Native App
iOS-appen kopierades till `ios-native/` eftersom:
- Det är en separat native implementation
- Kompletterar React Native-apparna
- Innehåller SwiftUI views och services

## Konflikter och lösningar

### Inga konflikter
Eftersom v2 användes som bas och v1 lagrades separat, fanns inga filkonflikter.

## Filstruktur

```
RepCompanion-Merged/
├── [Alla filer från v2]
├── legacy/
│   └── [Alla filer från v1]
└── ios-native/
    └── RepCompanioniOS/
        └── [iOS native app]
```

## Nästa steg

1. ✅ Projektet är mergat
2. ⏳ Skapa GitHub repo: `repcompanion-merged`
3. ⏳ Pusha till GitHub
4. ⏳ Dokumentera eventuella skillnader eller saknade funktioner

## Noteringar

- Legacy-koden är inte aktivt använd i huvudprojektet
- iOS-appen kan behöva uppdateras för att fungera med senaste backend-versionen
- Alla miljövariabler och konfigurationer följer v2-standarder

