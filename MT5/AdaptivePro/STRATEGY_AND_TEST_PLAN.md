# Adaptive Pro v2.0 strategy specification

## Architecture
- Regime classifier on H1: ADX >= 23 plus EMA50/EMA200 alignment = trend; ADX <= 17 = range; otherwise transition/no new trade.
- H4 EMA50/EMA200 and price alignment provide trend direction.
- M15 executes closed-candle signals.
- Trend module: EMA20 pullback/reclaim + RSI band confirmation; ATR stop and 2R target.
- Liquidity-sweep module: previous candle pierces a prior N-bar high/low and closes back inside with reversal candle; mechanical failed-breakout proxy, not proof of institutional liquidity.
- Range module: Bollinger(20,2) outside close + reversal candle + RSI extreme; target middle band when favorable.
- Risk sizing uses equity percentage and symbol tick value/size.
- Daily realized loss lockout, spread ceiling, broker-server session filter, one-position rule, break-even and ATR trailing are available.

## Initial EURUSD settings
H4 trend / H1 regime / M15 entries; risk 0.35%; daily loss lockout 1.5%; spread max 18 points; session 07:00–18:00 broker server time. Verify broker digits, typical spread and daylight-saving offsets.

## News filter
The EA offers a manual timestamp blackout (±60 minutes), not an automatically updated economic calendar. Populate timestamps in broker-server time. Do not assume it knows future news releases.

## Limitations
- Research prototype, not compiled or run in MetaTrader here.
- Daily loss calculation aggregates account deal P/L; production version should scope to intended symbol/magic and optionally include floating P/L.
- No partial closes, portfolio correlation cap, robust live calendar integration or execution certification.
- Range/sweep hypotheses may have no edge after transaction costs. Disable modules independently if out-of-sample results do not support them.

## Validation
1. Compile in the exact MetaTrader build; fix all compiler warnings and errors.
2. Run Strategy Tester with real ticks, variable spread, commission and swap.
3. Test trend, sweep and range modules separately, then combined.
4. Use chronological train/validation/holdout segments; never optimize on holdout.
5. Walk-forward across multiple windows.
6. Monte Carlo randomize trade order, spread, slippage and missed fills.
7. Report net expectancy in R, profit factor, max equity drawdown, trade count, average trade, exposure, consecutive losses and yearly stability.
8. Demo-forward-test for multiple weeks before any live consideration.

Performance thresholds are research gates, not claims or promises. No strategy is guaranteed profitable.
