#ifndef TRADERSI_DASHBOARD_MQH
#define TRADERSI_DASHBOARD_MQH
#include "Types.mqh"
class CTSIDashboard
{
public:
   void Render(const string symbol,const TSIRegime regime,const double adx,const string session_state,
               const string news_state,const string signal_state,const int trades_today,const double equity)
   {
      string regime_text="UNKNOWN";
      if(regime==TSI_REGIME_TREND) regime_text="TREND";
      if(regime==TSI_REGIME_RANGE) regime_text="RANGE";
      if(regime==TSI_REGIME_TRANSITION) regime_text="TRANSITION";
      Comment("TraderSI Adaptive Pro v3.0\n",
              "Symbol: ",symbol," | Regime: ",regime_text," | ADX: ",DoubleToString(adx,1),"\n",
              "Session: ",session_state," | News: ",news_state,"\n",
              "Signal: ",signal_state,"\n",
              "Trades today: ",trades_today," | Equity: ",DoubleToString(equity,2),"\n",
              "Research build - not validated for live trading");
   }
   void Clear(void) { Comment(""); }
};
#endif
