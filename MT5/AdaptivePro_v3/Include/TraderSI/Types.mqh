#ifndef TRADERSI_TYPES_MQH
#define TRADERSI_TYPES_MQH

enum TSIRegime
{
   TSI_REGIME_UNKNOWN=0,
   TSI_REGIME_TREND=1,
   TSI_REGIME_RANGE=2,
   TSI_REGIME_TRANSITION=3
};

enum TSISignalDirection
{
   TSI_DIR_NONE=0,
   TSI_DIR_BUY=1,
   TSI_DIR_SELL=-1
};

enum TSIStrategy
{
   TSI_STRATEGY_NONE=0,
   TSI_STRATEGY_TREND=1,
   TSI_STRATEGY_SWEEP=2,
   TSI_STRATEGY_RANGE=3
};

struct TSISignal
{
   TSISignalDirection direction;
   TSIStrategy strategy;
   double entry;
   double stop_loss;
   double take_profit;
   double score;
   string reason;
   datetime bar_time;
};

void TSI_ClearSignal(TSISignal &s)
{
   s.direction=TSI_DIR_NONE;
   s.strategy=TSI_STRATEGY_NONE;
   s.entry=0.0;
   s.stop_loss=0.0;
   s.take_profit=0.0;
   s.score=0.0;
   s.reason="";
   s.bar_time=0;
}
#endif
