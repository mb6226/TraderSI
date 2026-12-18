#ifndef TRADERSI_MARKET_STRUCTURE_MQH
#define TRADERSI_MARKET_STRUCTURE_MQH

// Confirmed pivots only: a pivot is accepted after right-side bars have closed.
// This deliberately introduces confirmation lag to avoid look-ahead/repainting.
class CTSIMarketStructure
{
private:
   int m_left;
   int m_right;
   double m_last_high;
   double m_last_low;
   datetime m_high_time;
   datetime m_low_time;
public:
   CTSIMarketStructure(void)
   {
      m_left=3; m_right=2;
      m_last_high=0; m_last_low=0;
      m_high_time=0; m_low_time=0;
   }
   void Configure(const int left_bars,const int right_bars)
   {
      m_left=MathMax(1,left_bars);
      m_right=MathMax(1,right_bars);
   }
   bool Update(const string symbol,const ENUM_TIMEFRAMES tf)
   {
      int need=m_left+m_right+5;
      MqlRates rates[];
      ArraySetAsSeries(rates,true);
      if(CopyRates(symbol,tf,1,need,rates)<need) return false;
      int pivot=m_right;
      bool is_high=true, is_low=true;
      for(int i=pivot+1;i<=pivot+m_left;i++)
      {
         if(rates[pivot].high<=rates[i].high) is_high=false;
         if(rates[pivot].low>=rates[i].low) is_low=false;
      }
      for(int j=pivot-1;j>=pivot-m_right;j--)
      {
         if(j<0) continue;
         if(rates[pivot].high<=rates[j].high) is_high=false;
         if(rates[pivot].low>=rates[j].low) is_low=false;
      }
      bool changed=false;
      if(is_high && rates[pivot].time!=m_high_time)
      { m_last_high=rates[pivot].high; m_high_time=rates[pivot].time; changed=true; }
      if(is_low && rates[pivot].time!=m_low_time)
      { m_last_low=rates[pivot].low; m_low_time=rates[pivot].time; changed=true; }
      return changed;
   }
   double LastSwingHigh(void) const { return m_last_high; }
   double LastSwingLow(void) const { return m_last_low; }
   bool BullishBreak(const double close_price) const
   { return (m_last_high>0.0 && close_price>m_last_high); }
   bool BearishBreak(const double close_price) const
   { return (m_last_low>0.0 && close_price<m_last_low); }
};
#endif
