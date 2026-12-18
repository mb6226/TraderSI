# Installation and Validation

1. Download or clone this repository.
2. Copy the contents of `MT5/AdaptivePro_v3` into the matching MetaTrader 5 `MQL5` directory, preserving `Experts`, `Include`, and `Indicators`.
3. Open `Experts/TraderSI_Adaptive_Pro.mq5` in MetaEditor and compile.
4. Attach the EA to an EURUSD M15 chart. Confirm the broker symbol name; suffixes such as EURUSD.a require changing the input.
5. Start with Strategy Tester, Every tick based on real ticks where available, realistic commission, spread, and swap.
6. Run out-of-sample and walk-forward tests. Do not optimize and report performance on the same interval.
7. Demo-test order execution, stop distances, volume sizing, news blackout timestamps, and UTC session settings.

## Required verification
This repository version has not been compiled in MetaEditor or tested in Strategy Tester by the authoring environment. Treat it as unverified source until you compile it and resolve all errors/warnings on your MT5 build.
