#ifndef TRADERSI_RISK_MANAGER_MQH
#define TRADERSI_RISK_MANAGER_MQH
#include "Configuration.mqh"

class CTSIRiskManager
{
private:
   TSIConfig m_cfg;
   int m_day_key;
   double m_day_start_equity;
   int m_trades_today;
   int m_losses_in_row;
   datetime m_last_loss_time;
   int DayKey(const datetime t)
   {
      MqlDateTime d; TimeToStruct(t,d);
      return d.year*10000+d.mon*100+d.day;
   }
public:
   void Configure(const TSIConfig &cfg)
   {
      m_cfg=cfg; m_day_key=-1; m_day_start_equity=AccountInfoDouble(ACCOUNT_EQUITY);
      m_trades_today=0; m_losses_in_row=0; m_last_loss_time=0;
   }
   void RefreshDay(void)
   {
      int key=DayKey(TimeCurrent());
      if(key!=m_day_key)
      { m_day_key=key; m_day_start_equity=AccountInfoDouble(ACCOUNT_EQUITY); m_trades_today=0; m_losses_in_row=0; }
   }
   bool CanTrade(const string symbol,const long magic,string &reason)
   {
      RefreshDay();
      reason="";
      double equity=AccountInfoDouble(ACCOUNT_EQUITY);
      if(m_day_start_equity>0 && (m_day_start_equity-equity)/m_day_start_equity*100.0>=m_cfg.max_daily_loss_percent)
      { reason="Daily equity loss limit reached"; return false; }
      if(m_trades_today>=m_cfg.max_trades_per_day) { reason="Daily trade cap reached"; return false; }
      if(m_losses_in_row>=m_cfg.max_consecutive_losses) { reason="Consecutive loss limit reached"; return false; }
      long spread=0;
      if(!SymbolInfoInteger(symbol,SYMBOL_SPREAD,spread) || spread>m_cfg.max_spread_points)
      { reason="Spread filter"; return false; }
      int count=0;
      for(int i=PositionsTotal()-1;i>=0;i--)
      {
         ulong ticket=PositionGetTicket(i);
         if(ticket>0 && PositionGetString(POSITION_SYMBOL)==symbol && PositionGetInteger(POSITION_MAGIC)==magic) count++;
      }
      if(count>=m_cfg.max_positions) { reason="Maximum open positions reached"; return false; }
      return true;
   }
   void RegisterEntry(void) { RefreshDay(); m_trades_today++; }
   void RegisterClosedDeal(const double profit)
   {
      RefreshDay();
      if(profit<0) { m_losses_in_row++; m_last_loss_time=TimeCurrent(); }
      else if(profit>0) m_losses_in_row=0;
   }
   int TradesToday(void) const { return m_trades_today; }
   int ConsecutiveLosses(void) const { return m_losses_in_row; }
};
#endif
