# TraderSI Adaptive Pro v3.0 — MT5

Modular EURUSD-only-by-default MetaTrader 5 research EA. The EA uses M15 execution signals with H1/H4 context and a configurable UTC session window.

## Architecture
- `Experts/TraderSI_Adaptive_Pro.mq5` — EA orchestration and order execution.
- `Include/TraderSI/MarketRegimeDetector.mqh` — trend/range/transition classification.
- `TrendFollowing.mqh` — H4/H1 bias and M15 EMA pullback/reclaim.
- `LiquiditySweep.mqh` — rolling high/low sweep and close-back proxy.
- `RangeTrading.mqh` — Bollinger/RSI/ADX range rejection.
- `MarketStructure.mqh`, `SupportResistance.mqh` — confirmed pivots and nearby-level filters.
- `SignalManager.mqh` — regime routing and conflict rejection.
- `SessionFilter.mqh`, `NewsFilter.mqh` — UTC session and manual news blackout.
- `RiskManager.mqh`, `PositionSizer.mqh` — risk gates and broker-aware lot sizing.
- `TradeManager.mqh` — breakeven and ATR trailing.
- `Dashboard.mqh`, `TradeLogger.mqh` — status and CSV signal log.

## Quick start
See [Installation](Documentation/Installation.md), [Strategy](Documentation/Strategy.md), and [Risk Management](Documentation/RiskManagement.md). Presets are experimental parameter sets, not performance rankings.

## Validation status
The files are committed as source code, but this environment cannot run MetaEditor or MT5 Strategy Tester. The EA is **not compile-verified or backtest-verified** here. Treat it as unverified research code; no profitability is claimed.
