#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots 2
#property indicator_label1 "Confirmed swing high"
#property indicator_type1 DRAW_ARROW
#property indicator_color1 clrOrange
#property indicator_label2 "Confirmed swing low"
#property indicator_type2 DRAW_ARROW
#property indicator_color2 clrDeepSkyBlue

#include "../Include/TraderSI/MarketStructure.mqh"
input int InpLeftBars=3;
input int InpRightBars=2;
double HighBuffer[],LowBuffer[];
CTSIMarketStructure structure;
datetime last_closed=0;

int OnInit()
{
   SetIndexBuffer(0,HighBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,LowBuffer,INDICATOR_DATA);
   ArraySetAsSeries(HighBuffer,true); ArraySetAsSeries(LowBuffer,true);
   PlotIndexSetInteger(0,PLOT_ARROW,234); PlotIndexSetInteger(1,PLOT_ARROW,233);
   structure.Configure(InpLeftBars,InpRightBars);
   return INIT_SUCCEEDED;
}

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],const double &open[],
                const double &high[],const double &low[],const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
{
   if(rates_total<InpLeftBars+InpRightBars+5) return 0;
   datetime current_bar=iTime(_Symbol,_Period,0);
   if(current_bar<=0 || current_bar==last_closed) return rates_total;
   last_closed=current_bar;
   int pivot=InpRightBars+1;
   HighBuffer[pivot]=EMPTY_VALUE;
   LowBuffer[pivot]=EMPTY_VALUE;
   // The indicator marks the newly confirmable pivot only; it does not backfill/repaint history.
   MqlRates r[]; ArraySetAsSeries(r,true);
   int need=InpLeftBars+InpRightBars+3;
   if(CopyRates(_Symbol,_Period,1,need,r)<need) return rates_total;
   bool ph=true,pl=true;
   for(int i=pivot+1;i<=pivot+InpLeftBars;i++)
   {
      int idx=i-1;
      if(r[pivot-1].high<=r[idx].high) ph=false;
      if(r[pivot-1].low>=r[idx].low) pl=false;
   }
   for(int j=0;j<InpRightBars;j++)
   {
      if(r[pivot-1].high<=r[j].high) ph=false;
      if(r[pivot-1].low>=r[j].low) pl=false;
   }
   if(ph) HighBuffer[pivot]=r[pivot-1].high;
   if(pl) LowBuffer[pivot]=r[pivot-1].low;
   return rates_total;
}
