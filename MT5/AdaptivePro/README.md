# TraderSI EURUSD Adaptive Pro v2.0

Research EA for EURUSD, focused on London/New York sessions. It switches between:
- H4/H1 trend-following pullbacks (M15 EMA20 reclaim + RSI confirmation)
- Failed-breakout / liquidity-sweep reversals during range regimes
- Bollinger/RSI mean reversion during range regimes
- No-trade state during transition regimes

## Files
- `MT5/AdaptivePro/TraderSI_Adaptive_Pro.mq5` — self-contained Expert Advisor.
- `MT5/AdaptivePro/README.md` — install and safety notes.
- Full modular package includes separate MQL5 modules, indicator, preset and test plan; see the downloadable project archive provided in the ChatGPT conversation.

## Install
Copy the EA into `MQL5/Experts/`, open MetaEditor, compile, attach to EURUSD and load the preset if applicable. Session hours and news timestamps use broker-server time.

## Important status
This is a research prototype. It has not been compiled or backtested in MetaEditor in this environment. Validate it on the target broker/build, use real-tick Strategy Tester data with realistic costs, then demo-forward-test. No profitability is claimed or guaranteed. The manual news blackout is not a live economic-calendar feed.
