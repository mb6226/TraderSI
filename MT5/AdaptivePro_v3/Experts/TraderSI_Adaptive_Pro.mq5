#property strict
#property version   "3.00"
#property description "TraderSI EURUSD adaptive multi-regime research EA"

#include <Trade/Trade.mqh>
#include "../Include/TraderSI/Configuration.mqh"
#include "../Include/TraderSI/Types.mqh"
#include "../Include/TraderSI/MarketRegimeDetector.mqh"
#include "../Include/TraderSI/MarketStructure.mqh"
#include "../Include/TraderSI/SupportResistance.mqh"
#include "../Include/TraderSI/SessionFilter.mqh"
#include "../Include/TraderSI/TrendFollowing.mqh"
#include "../Include/TraderSI/LiquiditySweep.mqh"
#include "../Include/TraderSI/RangeTrading.mqh"
#include "../Include/TraderSI/SignalManager.mqh"
#include "../Include/TraderSI/RiskManager.mqh"
#include "../Include/TraderSI/PositionSizer.mqh"
#include "../Include/TraderSI/NewsFilter.mqh"
#include "../Include/TraderSI/TradeManager.mqh"
#include "../Include/TraderSI/Dashboard.mqh"
#include "../Include/TraderSI/TradeLogger.mqh"

input string InpSymbol="EURUSD";
input long InpMagic=30612026;
input double InpRiskPercent=0.25;
input double InpMaxDailyLossPercent=1.5;
input int InpMaxTradesPerDay=4;
input int InpMaxConsecutiveLosses=3;
input int InpMaxSpreadPoints=20;
input int InpMaxPositions=1;
input int InpSessionStartUtc=7;
input int InpSessionEndUtc=22;
input bool InpEnableTrend=true;
input bool InpEnableSweep=true;
input bool InpEnableRange=true;
input bool InpUseManualNews=true;
input datetime InpNewsEvent1=0;
input datetime InpNewsEvent2=0;
input int InpNewsBeforeMinutes=30;
input int InpNewsAfterMinutes=30;
input int InpCooldownBars=2;
input bool InpEnableTradeManagement=true;

TSIConfig g_cfg;
CTrade g_trade;
CTSIMarketRegimeDetector g_regime;
CTSIMarketStructure g_structure;
CTSISupportResistance g_levels;
CTSISessionFilter g_session;
CTSITrendFollowing g_trend;
CTSILiquiditySweep g_sweep;
CTSIRangeTrading g_range;
CTSISignalManager g_signals;
CTSIRiskManager g_risk;
CTSIPositionSizer g_sizer;
CTSINewsFilter g_news;
CTSITradeManager g_trade_manager;
CTSIDashboard g_dashboard;
CTSITradeLogger g_logger;
int g_atr_handle=INVALID_HANDLE;
int g_adx_handle=INVALID_HANDLE;
datetime g_last_bar=0;
datetime g_last_entry_bar=0;

bool IsNewSignalBar()
{
   datetime t=iTime(g_cfg.symbol,PERIOD_M15,0);
   if(t<=0 || t==g_last_bar) return false;
   g_last_bar=t;
   return true;
}

bool StopsAreValid(const TSISignal &s)
{
   double point=SymbolInfoDouble(g_cfg.symbol,SYMBOL_POINT);
   long stops=SymbolInfoInteger(g_cfg.symbol,SYMBOL_TRADE_STOPS_LEVEL);
   double min_distance=stops*point;
   if(s.direction==TSI_DIR_BUY)
      return (s.stop_loss<s.entry && s.take_profit>s.entry && s.entry-s.stop_loss>=min_distance && s.take_profit-s.entry>=min_distance);
   if(s.direction==TSI_DIR_SELL)
      return (s.stop_loss>s.entry && s.take_profit<s.entry && s.stop_loss-s.entry>=min_distance && s.entry-s.take_profit>=min_distance);
   return false;
}

void TryOpenTrade(const TSISignal &s)
{
   string reason;
   if(!g_risk.CanTrade(g_cfg.symbol,g_cfg.magic,reason)) { Print("Risk block: ",reason); return; }
   MqlTick tick;
   if(!SymbolInfoTick(g_cfg.symbol,tick)) return;
   ENUM_ORDER_TYPE order_type=(s.direction==TSI_DIR_BUY?ORDER_TYPE_BUY:ORDER_TYPE_SELL);
   double market_price=(s.direction==TSI_DIR_BUY?tick.ask:tick.bid);
   TSISignal executable=s;
   executable.entry=market_price;
   if(!StopsAreValid(executable)) { Print("Market moved; SL/TP no longer valid relative to executable price."); return; }
   double lots=g_sizer.CalculateLots(g_cfg.symbol,g_cfg.risk_percent,market_price,s.stop_loss);
   if(lots<=0) { Print("Position size below broker minimum or invalid tick data."); return; }
   double margin=0.0;
   if(!OrderCalcMargin(order_type,g_cfg.symbol,lots,market_price,margin) || margin>AccountInfoDouble(ACCOUNT_MARGIN_FREE))
   { Print("Insufficient free margin."); return; }
   g_trade.SetExpertMagicNumber(g_cfg.magic);
   g_trade.SetDeviationInPoints(10);
   bool ok=false;
   if(s.direction==TSI_DIR_BUY) ok=g_trade.Buy(lots,g_cfg.symbol,0.0,s.stop_loss,s.take_profit,"TraderSI v3 BUY");
   if(s.direction==TSI_DIR_SELL) ok=g_trade.Sell(lots,g_cfg.symbol,0.0,s.stop_loss,s.take_profit,"TraderSI v3 SELL");
   if(ok)
   {
      g_risk.RegisterEntry();
      g_last_entry_bar=s.bar_time;
      g_logger.LogSignal(g_cfg.symbol,s);
      Print("Order accepted. Retcode=",g_trade.ResultRetcode()," ",g_trade.ResultRetcodeDescription());
   }
   else Print("Order failed. Retcode=",g_trade.ResultRetcode()," ",g_trade.ResultRetcodeDescription());
}

int OnInit()
{
   TSI_SetDefaults(g_cfg);
   g_cfg.symbol=InpSymbol; g_cfg.magic=InpMagic; g_cfg.risk_percent=InpRiskPercent;
   g_cfg.max_daily_loss_percent=InpMaxDailyLossPercent; g_cfg.max_trades_per_day=InpMaxTradesPerDay;
   g_cfg.max_consecutive_losses=InpMaxConsecutiveLosses; g_cfg.max_spread_points=InpMaxSpreadPoints;
   g_cfg.max_positions=InpMaxPositions; g_cfg.session_start_utc_hour=InpSessionStartUtc;
   g_cfg.session_end_utc_hour=InpSessionEndUtc; g_cfg.enable_trend=InpEnableTrend;
   g_cfg.enable_sweep=InpEnableSweep; g_cfg.enable_range=InpEnableRange;
   g_cfg.use_manual_news=InpUseManualNews; g_cfg.news_blackout_before_min=InpNewsBeforeMinutes;
   g_cfg.news_blackout_after_min=InpNewsAfterMinutes;

   if(!SymbolSelect(g_cfg.symbol,true)) { Print("Cannot select symbol ",g_cfg.symbol); return INIT_FAILED; }
   if(!g_regime.Init(g_cfg.symbol,PERIOD_M15) || !g_trend.Init(g_cfg.symbol) ||
      !g_sweep.Init(g_cfg.symbol) || !g_range.Init(g_cfg.symbol))
   { Print("Indicator initialization failed."); return INIT_FAILED; }
   g_atr_handle=iATR(g_cfg.symbol,PERIOD_M15,14);
   g_adx_handle=iADX(g_cfg.symbol,PERIOD_M15,14);
   if(g_atr_handle==INVALID_HANDLE || g_adx_handle==INVALID_HANDLE) return INIT_FAILED;

   g_structure.Configure(3,2);
   g_session.Configure(g_cfg.session_start_utc_hour,g_cfg.session_end_utc_hour,true);
   g_risk.Configure(g_cfg);
   g_news.Configure(g_cfg.use_manual_news,g_cfg.news_blackout_before_min,g_cfg.news_blackout_after_min);
   if(InpNewsEvent1>0) g_news.AddEvent(InpNewsEvent1);
   if(InpNewsEvent2>0) g_news.AddEvent(InpNewsEvent2);
   g_trade_manager.Configure(g_cfg.magic,1.0,2.0);
   g_trade.SetExpertMagicNumber(g_cfg.magic);
   g_logger.Open("TraderSI_v3_signals.csv");
   Print("TraderSI Adaptive Pro v3 initialized for ",g_cfg.symbol,". Research use only.");
   return INIT_SUCCEEDED;
}

void OnTick()
{
   double atr[];
   ArraySetAsSeries(atr,true);
   if(g_atr_handle!=INVALID_HANDLE && CopyBuffer(g_atr_handle,0,1,1,atr)>=1 && InpEnableTradeManagement)
      g_trade_manager.Manage(g_cfg.symbol,atr[0]);

   if(!IsNewSignalBar()) return;
   g_structure.Update(g_cfg.symbol,PERIOD_M15);
   TSIRegime regime=g_regime.Detect();
   string session_state="CLOSED",news_reason="",signal_state="Waiting";
   datetime utc_now=TimeGMT();
   bool session_ok=g_session.IsAllowed(utc_now);
   if(session_ok) session_state="OPEN";
   bool news_block=g_news.IsBlocked(TimeCurrent(),news_reason);
   string news_state=(news_block?"BLOCKED":"CLEAR");
   double adx_val=0.0,adx_buf[];
   ArraySetAsSeries(adx_buf,true);
   if(g_adx_handle!=INVALID_HANDLE && CopyBuffer(g_adx_handle,0,1,1,adx_buf)>=1) adx_val=adx_buf[0];

   if(!session_ok) signal_state="Outside configured UTC session";
   else if(news_block) signal_state=news_reason;
   else if(g_last_entry_bar>0 && iBarShift(g_cfg.symbol,PERIOD_M15,g_last_entry_bar,true)<InpCooldownBars)
      signal_state="Cooldown after entry";
   else
   {
      TSISignal signal;
      string status;
      if(g_signals.Evaluate(g_cfg.symbol,regime,g_cfg.enable_trend,g_cfg.enable_sweep,g_cfg.enable_range,
                            g_trend,g_sweep,g_range,signal,status))
      {
         double support=0.0,resistance=0.0;
         g_levels.GetRecentLevels(g_cfg.symbol,PERIOD_M15,32,support,resistance);
         double risk_distance=MathAbs(signal.entry-signal.stop_loss);
         bool structure_ok=true;
         double swing_high=g_structure.LastSwingHigh(),swing_low=g_structure.LastSwingLow();
         if(signal.direction==TSI_DIR_BUY)
         {
            if(swing_low>0.0 && signal.entry<swing_low) structure_ok=false;
            if(resistance>signal.entry && resistance-signal.entry<risk_distance*0.8) structure_ok=false;
         }
         if(signal.direction==TSI_DIR_SELL)
         {
            if(swing_high>0.0 && signal.entry>swing_high) structure_ok=false;
            if(support<signal.entry && signal.entry-support<risk_distance*0.8) structure_ok=false;
         }
         if(structure_ok) { signal_state=status; TryOpenTrade(signal); }
         else signal_state="Blocked by market structure / nearby S-R confluence";
      }
      else signal_state=status;
   }
   g_dashboard.Render(g_cfg.symbol,regime,adx_val,session_state,news_state,signal_state,
                      g_risk.TradesToday(),AccountInfoDouble(ACCOUNT_EQUITY));
}

void OnTradeTransaction(const MqlTradeTransaction &trans,const MqlTradeRequest &request,const MqlTradeResult &result)
{
   if(trans.type!=TRADE_TRANSACTION_DEAL_ADD || trans.deal==0) return;
   if(!HistoryDealSelect(trans.deal)) return;
   if(HistoryDealGetString(trans.deal,DEAL_SYMBOL)!=g_cfg.symbol) return;
   if(HistoryDealGetInteger(trans.deal,DEAL_MAGIC)!=g_cfg.magic) return;
   ENUM_DEAL_ENTRY entry=(ENUM_DEAL_ENTRY)HistoryDealGetInteger(trans.deal,DEAL_ENTRY);
   if(entry==DEAL_ENTRY_OUT || entry==DEAL_ENTRY_OUT_BY)
   {
      double net=HistoryDealGetDouble(trans.deal,DEAL_PROFIT)+HistoryDealGetDouble(trans.deal,DEAL_SWAP)+
                 HistoryDealGetDouble(trans.deal,DEAL_COMMISSION);
      g_risk.RegisterClosedDeal(net);
   }
}

void OnDeinit(const int reason)
{
   g_regime.Release(); g_trend.Release(); g_sweep.Release(); g_range.Release();
   if(g_atr_handle!=INVALID_HANDLE) IndicatorRelease(g_atr_handle);
   if(g_adx_handle!=INVALID_HANDLE) IndicatorRelease(g_adx_handle);
   g_logger.Close(); g_dashboard.Clear();
}
