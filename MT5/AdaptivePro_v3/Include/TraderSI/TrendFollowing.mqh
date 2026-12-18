#ifndef TRADERSI_TREND_FOLLOWING_MQH
#define TRADERSI_TREND_FOLLOWING_MQH
#include "Types.mqh"

class CTSITrendFollowing
{
private:
   int m_h4_fast,m_h4_slow,m_h1_fast,m_h1_slow,m_m15_ema,m_atr;
public:
   CTSITrendFollowing(void)
   { m_h4_fast=INVALID_HANDLE; m_h4_slow=INVALID_HANDLE; m_h1_fast=INVALID_HANDLE; m_h1_slow=INVALID_HANDLE; m_m15_ema=INVALID_HANDLE; m_atr=INVALID_HANDLE; }
   bool Init(const string symbol)
   {
      m_h4_fast=iMA(symbol,PERIOD_H4,20,0,MODE_EMA,PRICE_CLOSE);
      m_h4_slow=iMA(symbol,PERIOD_H4,50,0,MODE_EMA,PRICE_CLOSE);
      m_h1_fast=iMA(symbol,PERIOD_H1,20,0,MODE_EMA,PRICE_CLOSE);
      m_h1_slow=iMA(symbol,PERIOD_H1,50,0,MODE_EMA,PRICE_CLOSE);
      m_m15_ema=iMA(symbol,PERIOD_M15,20,0,MODE_EMA,PRICE_CLOSE);
      m_atr=iATR(symbol,PERIOD_M15,14);
      return (m_h4_fast!=INVALID_HANDLE && m_h4_slow!=INVALID_HANDLE && m_h1_fast!=INVALID_HANDLE && m_h1_slow!=INVALID_HANDLE && m_m15_ema!=INVALID_HANDLE && m_atr!=INVALID_HANDLE);
   }
   bool Evaluate(const string symbol,TSISignal &out)
   {
      TSI_ClearSignal(out);
      double a[],b[],c[],d[],ema[],atr[];
      ArraySetAsSeries(a,true); ArraySetAsSeries(b,true); ArraySetAsSeries(c,true); ArraySetAsSeries(d,true); ArraySetAsSeries(ema,true); ArraySetAsSeries(atr,true);
      if(CopyBuffer(m_h4_fast,0,1,1,a)<1 || CopyBuffer(m_h4_slow,0,1,1,b)<1 ||
         CopyBuffer(m_h1_fast,0,1,1,c)<1 || CopyBuffer(m_h1_slow,0,1,1,d)<1 ||
         CopyBuffer(m_m15_ema,0,1,1,ema)<1 || CopyBuffer(m_atr,0,1,1,atr)<1) return false;
      MqlRates r[]; ArraySetAsSeries(r,true);
      if(CopyRates(symbol,PERIOD_M15,1,2,r)<2 || atr[0]<=0) return false;
      bool bullish=(a[0]>b[0] && c[0]>d[0]);
      bool bearish=(a[0]<b[0] && c[0]<d[0]);
      double body=MathAbs(r[0].close-r[0].open);
      if(bullish && r[0].low<=ema[0] && r[0].close>ema[0] && r[0].close>r[0].open && body>atr[0]*0.15)
      {
         out.direction=TSI_DIR_BUY; out.strategy=TSI_STRATEGY_TREND; out.entry=r[0].close;
         out.stop_loss=MathMin(r[0].low,r[1].low)-atr[0]*0.15; out.take_profit=out.entry+(out.entry-out.stop_loss)*2.0;
         out.score=0.70; out.reason="H4/H1 bullish bias with M15 EMA pullback reclaim"; out.bar_time=r[0].time; return true;
      }
      if(bearish && r[0].high>=ema[0] && r[0].close<ema[0] && r[0].close<r[0].open && body>atr[0]*0.15)
      {
         out.direction=TSI_DIR_SELL; out.strategy=TSI_STRATEGY_TREND; out.entry=r[0].close;
         out.stop_loss=MathMax(r[0].high,r[1].high)+atr[0]*0.15; out.take_profit=out.entry-(out.stop_loss-out.entry)*2.0;
         out.score=0.70; out.reason="H4/H1 bearish bias with M15 EMA pullback rejection"; out.bar_time=r[0].time; return true;
      }
      return false;
   }
   void Release(void)
   { IndicatorRelease(m_h4_fast); IndicatorRelease(m_h4_slow); IndicatorRelease(m_h1_fast); IndicatorRelease(m_h1_slow); IndicatorRelease(m_m15_ema); IndicatorRelease(m_atr); }
};
#endif
