# XAUUSD Trend Pullback EA for MT4

Expert Advisor MQL4 per XAUUSD basato su trend following, pullback verso una media mobile, filtro di momentum e stop dinamici basati su ATR.

## Strategia

Timeframe consigliato: H1 o H4.

### Long

1. EMA 50 sopra EMA 200: trend rialzista.
2. Nella candela segnale precedente, il minimo tocca o scende sotto EMA 50 ma la candela chiude sopra EMA 50.
3. RSI 14 sopra 50: momentum rialzista.
4. Ingresso al nuovo tick dopo la chiusura della candela segnale.

### Short

1. EMA 50 sotto EMA 200: trend ribassista.
2. Nella candela segnale precedente, il massimo tocca o sale sopra EMA 50 ma la candela chiude sotto EMA 50.
3. RSI 14 sotto 50: momentum ribassista.
4. Ingresso al nuovo tick dopo la chiusura della candela segnale.

Lo stop è `2 × ATR(14)` per impostazione predefinita. Il take profit è `2 ×` la distanza dello stop. Il lotto viene calcolato per rischiare `0,5%` del capitale, usando tick value e specifiche del broker.

L'EA gestisce una sola posizione per symbol e magic number. Non usa grid, martingala o averaging.

## Installazione

1. Copia `MQL4/Experts/XAUUSD_Trend_Pullback.mq4` nella cartella `MQL4/Experts` di MetaTrader 4.
2. Riavvia MT4 o aggiorna la cartella Experts dal Navigatore.
3. Compila il file con MetaEditor.
4. Trascina l'EA su un grafico XAUUSD del broker.
5. Abilita `Algo Trading` e verifica che l'icona sorridente compaia nell'angolo alto destro.

## Parametri principali

| Parametro | Default | Significato |
|---|---:|---|
| `Timeframe` | H1 | Timeframe degli indicatori e dei segnali |
| `EmaFastPeriod` | 50 | Media usata per trend e pullback |
| `EmaSlowPeriod` | 200 | Media del filtro di trend |
| `RsiPeriod` | 14 | Periodo RSI |
| `AtrPeriod` | 14 | Periodo ATR |
| `AtrStopMultiplier` | 2.0 | Distanza stop in multipli ATR |
| `TakeProfitR` | 2.0 | Take profit in multipli della distanza stop |
| `RiskPercent` | 0.5 | Rischio per trade in percentuale del capitale |
| `MaxSpreadPoints` | 100 | Spread massimo in points; blocca l'ingresso se superato |
| `SlippagePoints` | 50 | Slippage massimo in points per OrderSend |
| `MagicNumber` | 20260214 | Identificativo delle posizioni dell'EA |
| `AllowLong` / `AllowShort` | true | Abilita le direzioni operative |

Regola `MaxSpreadPoints` in base alle specifiche del broker: per XAUUSD con due decimali, 100 points corrispondono a 1,00 di spread.

## Backtest

1. Apri `View > Strategy Tester` in MT4.
2. Seleziona `XAUUSD_Trend_Pullback`, il symbol XAUUSD esatto del broker e H1.
3. Usa dati storici del broker con almeno 3–5 anni, includendo regimi di mercato rialzisti, ribassisti e laterali.
4. Preferisci `Every tick based on real ticks` quando disponibile; altrimenti usa `Control points` come approssimazione.
5. Valuta expectancy in R, profit factor, maximum drawdown, numero di trade e longest losing streak, non solo il profitable netto.
6. Esegui un test out-of-sample o walk-forward senza modificare i parametri dopo aver visto i risultati.
7. Passa a un test demo prima di usare capitale reale.

Il backtest non garantisce risultati futuri. Spread, commissioni, swap, slippage e specifiche XAUUSD del broker possono cambiare sensibilmente i risultati.
