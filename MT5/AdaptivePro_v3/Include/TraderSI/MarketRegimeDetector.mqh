#ifndef TRADERSI_MARKET_REGIME_DETECTOR_MQH
#define TRADERSI_MARKET_REGIME_DETECTOR_MQH
#include "Types.mqh"

class CTSIMarketRegimeDetector
{
private:
   int m_adx_handle;
   int m_fast_handle;
   int m_slow_handle;
   double m_trend_threshold;
   double m_range_threshold;
public:
   CTSIMarketRegimeDetector(void)
   { m_adx_handle=INVALID_HANDLE; m_fast_handle=INVALID_HANDLE; m_slow_handle=INVALID_HANDLE; m_trend_threshold=25.0; m_range_threshold=18.0; }
   bool Init(const string symbol,const ENUM_TIMEFRAMES tf)
   {
      m_adx_handle=iADX(symbol,tf,14);
      m_fast_handle=iMA(symbol,tf,20,0,MODE_EMA,PRICE_CLOSE);
      m_slow_handle=iMA(symbol,tf,50,0,MODE_EMA,PRICE_CLOSE);
      return (m_adx_handle!=INVALID_HANDLE && m_fast_handle!=INVALID_HANDLE && m_slow_handle!=INVALID_HANDLE);
   }
   TSIRegime Detect(void)
   {
      double adx[],fast[],slow[];
      ArraySetAsSeries(adx,true); ArraySetAsSeries(fast,true); ArraySetAsSeries(slow,true);
      if(CopyBuffer(m_adx_handle,0,1,2,adx)<2 || CopyBuffer(m_fast_handle,0,1,2,fast)<2 || CopyBuffer(m_slow_handle,0,1,2,slow)<2)
         return TSI_REGIME_UNKNOWN;
      if(adx[0]>=m_trend_threshold && MathAbs(fast[0]-slow[0])>MathAbs(fast[1]-slow[1]))
         return TSI_REGIME_TREND;
      if(adx[0]<=m_range_threshold) return TSI_REGIME_RANGE;
      return TSI_REGIME_TRANSITION;
   }
   void Release(void)
   {
      if(m_adx_handle!=INVALID_HANDLE) IndicatorRelease(m_adx_handle);
      if(m_fast_handle!=INVALID_HANDLE) IndicatorRelease(m_fast_handle);
      if(m_slow_handle!=INVALID_HANDLE) IndicatorRelease(m_slow_handle);
   }
};
#endif
