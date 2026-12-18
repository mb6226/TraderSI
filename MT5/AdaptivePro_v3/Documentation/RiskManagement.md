# Risk Management

Default risk is 0.25% of current equity per trade, one open position, four entries per broker-server day, 1.5% daily equity loss guard, three consecutive losing exits, and a 20-point maximum spread. These are conservative starting parameters for testing, not recommendations or guarantees.

- Position size is derived from stop distance and symbol tick value/size.
- Volume is rounded down to the broker step; trades below minimum volume are skipped.
- Free margin is checked before submission.
- Stops are checked against broker stop level; management also considers freeze level.
- Daily loss guard uses account equity and broker-server date, not isolated symbol/magic P&L.
- Consecutive losses are updated on exit deals; partial exits may affect this counter.
- Slippage, gaps, spread widening, rejected orders, and execution latency can cause realized risk to exceed the planned amount.

Never disable risk guards merely to force trades. Validate sizing against the broker's contract specifications and demo account first.
