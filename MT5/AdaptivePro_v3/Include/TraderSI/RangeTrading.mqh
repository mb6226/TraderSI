#ifndef TRADERSI_RANGE_TRADING_MQH
#define TRADERSI_RANGE_TRADING_MQH
#include "Types.mqh"

class CTSIRangeTrading
{
private:
   int m_bands,m_rsi,m_adx,m_atr;
public:
   CTSIRangeTrading(void) { m_bands=INVALID_HANDLE; m_rsi=INVALID_HANDLE; m_adx=INVALID_HANDLE; m_atr=INVALID_HANDLE; }
   bool Init(const string symbol)
   {
      m_bands=iBands(symbol,PERIOD_M15,20,0,2.0,PRICE_CLOSE);
      m_rsi=iRSI(symbol,PERIOD_M15,14,PRICE_CLOSE);
      m_adx=iADX(symbol,PERIOD_M15,14);
      m_atr=iATR(symbol,PERIOD_M15,14);
      return (m_bands!=INVALID_HANDLE && m_rsi!=INVALID_HANDLE && m_adx!=INVALID_HANDLE && m_atr!=INVALID_HANDLE);
   }
   bool Evaluate(const string symbol,TSISignal &out)
   {
      TSI_ClearSignal(out);
      double upper[],lower[],rsi[],adx[],atr[];
      ArraySetAsSeries(upper,true); ArraySetAsSeries(lower,true); ArraySetAsSeries(rsi,true); ArraySetAsSeries(adx,true); ArraySetAsSeries(atr,true);
      // MQL5 iBands buffers: 0=BASE_LINE, 1=UPPER_BAND, 2=LOWER_BAND.
      if(CopyBuffer(m_bands,1,1,1,upper)<1 || CopyBuffer(m_bands,2,1,1,lower)<1 ||
         CopyBuffer(m_rsi,0,1,1,rsi)<1 || CopyBuffer(m_adx,0,1,1,adx)<1 || CopyBuffer(m_atr,0,1,1,atr)<1) return false;
      if(adx[0]>18.0 || atr[0]<=0) return false;
      MqlRates r[]; ArraySetAsSeries(r,true);
      if(CopyRates(symbol,PERIOD_M15,1,1,r)<1) return false;
      if(r[0].low<=lower[0] && r[0].close>lower[0] && rsi[0]<35.0 && r[0].close>r[0].open)
      {
         out.direction=TSI_DIR_BUY; out.strategy=TSI_STRATEGY_RANGE; out.entry=r[0].close;
         out.stop_loss=r[0].low-atr[0]*0.25; out.take_profit=(upper[0]+lower[0])*0.5;
         if(out.take_profit<=out.entry) out.take_profit=out.entry+(out.entry-out.stop_loss)*1.5;
         out.score=0.62; out.reason="Low-ADX range lower-band rejection with RSI confirmation"; out.bar_time=r[0].time; return true;
      }
      if(r[0].high>=upper[0] && r[0].close<upper[0] && rsi[0]>65.0 && r[0].close<r[0].open)
      {
         out.direction=TSI_DIR_SELL; out.strategy=TSI_STRATEGY_RANGE; out.entry=r[0].close;
         out.stop_loss=r[0].high+atr[0]*0.25; out.take_profit=(upper[0]+lower[0])*0.5;
         if(out.take_profit>=out.entry) out.take_profit=out.entry-(out.stop_loss-out.entry)*1.5;
         out.score=0.62; out.reason="Low-ADX range upper-band rejection with RSI confirmation"; out.bar_time=r[0].time; return true;
      }
      return false;
   }
   void Release(void)
   { if(m_bands!=INVALID_HANDLE) IndicatorRelease(m_bands); if(m_rsi!=INVALID_HANDLE) IndicatorRelease(m_rsi); if(m_adx!=INVALID_HANDLE) IndicatorRelease(m_adx); if(m_atr!=INVALID_HANDLE) IndicatorRelease(m_atr); }
};
#endif
