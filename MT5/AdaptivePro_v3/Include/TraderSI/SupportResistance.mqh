#ifndef TRADERSI_SUPPORT_RESISTANCE_MQH
#define TRADERSI_SUPPORT_RESISTANCE_MQH
class CTSISupportResistance
{
public:
   bool GetRecentLevels(const string symbol,const ENUM_TIMEFRAMES tf,const int lookback,double &support,double &resistance)
   {
      support=0.0; resistance=0.0;
      if(lookback<3) return false;
      MqlRates r[]; ArraySetAsSeries(r,true);
      if(CopyRates(symbol,tf,1,lookback,r)<lookback) return false;
      support=r[0].low; resistance=r[0].high;
      for(int i=1;i<lookback;i++)
      { support=MathMin(support,r[i].low); resistance=MathMax(resistance,r[i].high); }
      return true;
   }
};
#endif
