#property strict
#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots 3
#property indicator_label1 "Buy"
#property indicator_type1 DRAW_ARROW
#property indicator_color1 clrLime
#property indicator_label2 "Sell"
#property indicator_type2 DRAW_ARROW
#property indicator_color2 clrTomato
#property indicator_label3 "Regime"
#property indicator_type3 DRAW_NONE

#include "../Include/TraderSI/Types.mqh"
#include "../Include/TraderSI/MarketRegimeDetector.mqh"
#include "../Include/TraderSI/TrendFollowing.mqh"
#include "../Include/TraderSI/LiquiditySweep.mqh"
#include "../Include/TraderSI/RangeTrading.mqh"
#include "../Include/TraderSI/SignalManager.mqh"

input string InpSymbol="EURUSD";
double BuyBuffer[],SellBuffer[],RegimeBuffer[];
CTSIMarketRegimeDetector regime;
CTSITrendFollowing trend;
CTSILiquiditySweep sweep;
CTSIRangeTrading range;
CTSISignalManager manager;

int OnInit()
{
   SetIndexBuffer(0,BuyBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,SellBuffer,INDICATOR_DATA);
   SetIndexBuffer(2,RegimeBuffer,INDICATOR_DATA);
   ArraySetAsSeries(BuyBuffer,true); ArraySetAsSeries(SellBuffer,true); ArraySetAsSeries(RegimeBuffer,true);
   PlotIndexSetInteger(0,PLOT_ARROW,233); PlotIndexSetInteger(1,PLOT_ARROW,234);
   if(!regime.Init(InpSymbol,PERIOD_M15) || !trend.Init(InpSymbol) || !sweep.Init(InpSymbol) || !range.Init(InpSymbol))
      return INIT_FAILED;
   return INIT_SUCCEEDED;
}

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],const double &open[],
                const double &high[],const double &low[],const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
{
   if(rates_total<10) return 0;
   int start=(prev_calculated==0?rates_total-2:1);
   for(int i=start;i>=1;i--)
   {
      BuyBuffer[i]=EMPTY_VALUE; SellBuffer[i]=EMPTY_VALUE;
      TSIRegime rg=regime.Detect();
      RegimeBuffer[i]=(double)rg;
      TSISignal sig; string status;
      if(manager.Evaluate(InpSymbol,rg,true,true,true,trend,sweep,range,sig,status))
      {
         if(sig.direction==TSI_DIR_BUY) BuyBuffer[i]=low[i]-_Point*8;
         if(sig.direction==TSI_DIR_SELL) SellBuffer[i]=high[i]+_Point*8;
      }
   }
   return rates_total;
}

void OnDeinit(const int reason)
{ regime.Release(); trend.Release(); sweep.Release(); range.Release(); }
