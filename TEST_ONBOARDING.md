# Test Onboarding - Verifiera Programgenerering

Detta testskript verifierar att onboarding-processen faktiskt skapar träningspass enligt användarens förutsättningar.

## Vad testet gör

1. **Skapar en testanvändare** med specifika krav
2. **Skapar en testprofil** med:
   - 3 träningspass per vecka
   - 60 minuters passlängd
   - Specifika mål (40% styrka, 30% volym, 20% uthållighet, 10% cardio)
3. **Genererar ett träningsprogram** via AI-tjänsten
4. **Verifierar att programmet**:
   - Har rätt antal pass (3 st)
   - Varje pass har rätt längd (±10% tolerans)
   - Varje pass har övningar

## Kör testet

```bash
# Från projektets rotmapp
npx tsx server/test-onboarding.ts
```

## Förväntat resultat

Om allt fungerar korrekt ska du se:

```
============================================================
ONBOARDING TEST - Verifying program generation
============================================================

[1/4] Creating test user...
✅ Test user created

[2/4] Creating test profile...
✅ Test profile created

[3/4] Generating workout program...
✅ Program generated successfully

[4/4] Verifying program...
✅ Program verification passed
Details:
  - Templates created: 3
  - Expected sessions: 3
  - Target duration: 60 min
  - Templates:
    • Pass A: 60 min (Day 1, Focus: Upper Body - Push)
    • Pass B: 58 min (Day 3, Focus: Legs)
    • Pass C: 62 min (Day 5, Focus: Upper Body - Pull)

============================================================
TEST SUMMARY
============================================================
✅ All tests passed!
============================================================
```

## Felsökning

### AI-tjänsten svarar inte
- Kontrollera att `AI_INTEGRATIONS_OPENAI_API_KEY` är satt i `.env`
- Kontrollera att `DEEPSEEK_API_KEY` är satt om du använder DeepSeek

### Programmet har fel antal pass
- Kontrollera att `sessionsPerWeek` i profilen matchar antalet pass som AI genererar
- AI kan ibland generera färre pass om prompten är för komplex

### Passlängder är fel
- AI ska generera pass inom ±10% av mållängden
- Om pass är för korta/långa, kontrollera att prompten specificerar rätt längd

### Inga övningar i passen
- Kontrollera att `exercise-matcher.ts` fungerar korrekt
- Kontrollera att `ExerciseCatalog` har övningar som matchar utrustningen

## Anpassa testet

Du kan ändra testparametrarna i `test-onboarding.ts`:

```typescript
const testProfile = {
  sessionsPerWeek: 3,      // Ändra till önskat antal pass
  sessionDuration: 60,     // Ändra till önskad passlängd (minuter)
  goalStrength: 40,         // Ändra målprocent
  goalVolume: 30,
  goalEndurance: 20,
  goalCardio: 10,
  // ... etc
};
```

## Nästa steg

Om testet passerar betyder det att:
- ✅ Onboarding skapar korrekt profil
- ✅ AI-tjänsten genererar program
- ✅ Program templates sparas i databasen
- ✅ Templates matchar användarens förutsättningar

Om testet misslyckas, kontrollera:
- Backend-loggarna för felmeddelanden
- AI-tjänstens svar (kan vara i loggarna)
- Databasen för att se om templates faktiskt skapades



