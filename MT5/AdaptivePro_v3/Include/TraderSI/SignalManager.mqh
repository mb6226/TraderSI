#ifndef TRADERSI_SIGNAL_MANAGER_MQH
#define TRADERSI_SIGNAL_MANAGER_MQH
#include "Types.mqh"
#include "MarketRegimeDetector.mqh"
#include "TrendFollowing.mqh"
#include "LiquiditySweep.mqh"
#include "RangeTrading.mqh"

class CTSISignalManager
{
public:
   bool Evaluate(const string symbol,const TSIRegime regime,const bool use_trend,const bool use_sweep,const bool use_range,
                 CTSITrendFollowing &trend,CTSILiquiditySweep &sweep,CTSIRangeTrading &range,TSISignal &selected,string &status)
   {
      TSI_ClearSignal(selected);
      status="No valid setup";
      TSISignal candidates[3];
      for(int i=0;i<3;i++) TSI_ClearSignal(candidates[i]);
      bool valid[3]={false,false,false};
      if(use_trend && regime==TSI_REGIME_TREND) valid[0]=trend.Evaluate(symbol,candidates[0]);
      if(use_sweep && (regime==TSI_REGIME_TREND || regime==TSI_REGIME_TRANSITION)) valid[1]=sweep.Evaluate(symbol,candidates[1]);
      if(use_range && regime==TSI_REGIME_RANGE) valid[2]=range.Evaluate(symbol,candidates[2]);
      int found=0,first=-1;
      for(int i=0;i<3;i++) if(valid[i]) { found++; if(first<0) first=i; }
      if(found==0) { status="No setup in current regime"; return false; }
      if(found>1)
      {
         // Conflicting directions are rejected. Same-direction candidates use highest score.
         TSISignalDirection dir=candidates[first].direction;
         for(int i=0;i<3;i++) if(valid[i] && candidates[i].direction!=dir)
         { status="Conflicting strategy signals - stand aside"; return false; }
      }
      int best=first;
      for(int i=0;i<3;i++) if(valid[i] && candidates[i].score>candidates[best].score) best=i;
      selected=candidates[best];
      status=selected.reason;
      return true;
   }
};
#endif
