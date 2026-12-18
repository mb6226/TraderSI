#ifndef TRADERSI_LIQUIDITY_SWEEP_MQH
#define TRADERSI_LIQUIDITY_SWEEP_MQH
#include "Types.mqh"

class CTSILiquiditySweep
{
private:
   int m_lookback;
   int m_atr;
public:
   CTSILiquiditySweep(void) { m_lookback=24; m_atr=INVALID_HANDLE; }
   bool Init(const string symbol) { m_atr=iATR(symbol,PERIOD_M15,14); return m_atr!=INVALID_HANDLE; }
   void Configure(const int lookback) { m_lookback=MathMax(8,lookback); }
   bool Evaluate(const string symbol,TSISignal &out)
   {
      TSI_ClearSignal(out);
      MqlRates r[]; ArraySetAsSeries(r,true);
      if(CopyRates(symbol,PERIOD_M15,1,m_lookback+2,r)<m_lookback+2) return false;
      double atr[]; ArraySetAsSeries(atr,true);
      if(CopyBuffer(m_atr,0,1,1,atr)<1 || atr[0]<=0) return false;
      double prior_high=r[1].high,prior_low=r[1].low;
      for(int i=2;i<=m_lookback;i++)
      { prior_high=MathMax(prior_high,r[i].high); prior_low=MathMin(prior_low,r[i].low); }
      // Price-action proxy only: a sweep is not proof of institutional order flow.
      if(r[0].low<prior_low && r[0].close>prior_low && r[0].close>r[0].open)
      {
         out.direction=TSI_DIR_BUY; out.strategy=TSI_STRATEGY_SWEEP; out.entry=r[0].close;
         out.stop_loss=r[0].low-atr[0]*0.15; out.take_profit=out.entry+(out.entry-out.stop_loss)*2.0;
         out.score=0.72; out.reason="M15 downside sweep and close back above rolling low"; out.bar_time=r[0].time; return true;
      }
      if(r[0].high>prior_high && r[0].close<prior_high && r[0].close<r[0].open)
      {
         out.direction=TSI_DIR_SELL; out.strategy=TSI_STRATEGY_SWEEP; out.entry=r[0].close;
         out.stop_loss=r[0].high+atr[0]*0.15; out.take_profit=out.entry-(out.stop_loss-out.entry)*2.0;
         out.score=0.72; out.reason="M15 upside sweep and close back below rolling high"; out.bar_time=r[0].time; return true;
      }
      return false;
   }
   void Release(void) { if(m_atr!=INVALID_HANDLE) IndicatorRelease(m_atr); }
};
#endif
