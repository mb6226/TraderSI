# TraderSI Adaptive Pro v3 — Strategy Specification

## Scope
EURUSD only by default; M15 execution, H1 confirmation, H4 directional bias. Intended trading window is configurable UTC hours covering the combined London and New York active window (default 07:00–22:00 UTC). This is a research hypothesis, not a proven edge.

## Pipeline
1. MarketRegimeDetector classifies M15 using ADX and EMA separation into trend, range, transition, or unknown.
2. MarketStructure records confirmed swing highs/lows after right-side bars close. This confirmation lag is intentional to avoid look-ahead.
3. TrendFollowing requires aligned H4/H1 EMA20/EMA50 bias and an M15 EMA20 pullback/reclaim.
4. LiquiditySweep looks for a rolling high/low breach followed by a close back inside and candle confirmation. This is a price-action proxy, not evidence of institutional orders.
5. RangeTrading requires low ADX, Bollinger rejection, and RSI confirmation. MQL5 iBands buffers are mapped as 0 base, 1 upper, 2 lower.
6. SignalManager enables strategies by regime, rejects opposing signals, and selects the highest score among same-direction candidates.
7. SessionFilter uses UTC clock hours. Adjust for London/New York daylight-saving transitions.
8. NewsFilter is manual timestamp blackout only. It is not a live economic-calendar integration.
9. RiskManager enforces equity drawdown, trade-count, consecutive-loss, spread, and open-position guards.
10. PositionSizer uses equity risk, tick size/value, and broker volume constraints; it rounds down and skips below-minimum size.
11. TradeManager moves stops toward breakeven and applies ATR trailing, respecting broker stop/freeze distances.
12. Dashboard and TradeLogger expose status and log evaluated signals.

## Important implementation notes
- The EA evaluates closed M15 bars and only acts on a new bar.
- Signals are calculated from closed candles; execution is at current market price, so actual fill may differ from the signal close.
- Daily equity loss baseline currently resets by broker-server calendar day and applies to account equity, not only this symbol/magic.
- News timestamps supplied through EA inputs are interpreted in broker/server time.
- The rolling sweep module is not a full prior-day/Asia-session liquidity model.
- Partial closes are not enabled in this build.
- Trade statistics and signal logs are not a substitute for broker statements.

## No performance claim
No profitability, win rate, or expected return is claimed. Compile in MetaEditor, inspect all warnings, and validate on broker-specific data before any demo or live use.
