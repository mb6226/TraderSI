#property strict
#property indicator_separate_window
#property indicator_buffers 1
#property indicator_plots 1
#property indicator_label1 "Market regime (0 unknown, 1 trend, 2 range, 3 transition)"
#property indicator_type1 DRAW_HISTOGRAM
#property indicator_width1 3
#include "../Include/TraderSI/MarketRegimeDetector.mqh"
double RegimeBuffer[];
CTSIMarketRegimeDetector detector;
int OnInit()
{
   SetIndexBuffer(0,RegimeBuffer,INDICATOR_DATA);
   ArraySetAsSeries(RegimeBuffer,true);
   if(!detector.Init(_Symbol,PERIOD_M15)) return INIT_FAILED;
   return INIT_SUCCEEDED;
}
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],const double &open[],
                const double &high[],const double &low[],const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
{
   if(rates_total<5) return 0;
   RegimeBuffer[1]=(double)detector.Detect();
   return rates_total;
}
void OnDeinit(const int reason) { detector.Release(); }
