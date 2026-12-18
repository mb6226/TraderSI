#ifndef TRADERSI_CONFIGURATION_MQH
#define TRADERSI_CONFIGURATION_MQH

// Central defaults. EA inputs can override these values at initialization.
#define TSI_VERSION "3.0.0"
#define TSI_DEFAULT_SYMBOL "EURUSD"
#define TSI_SIGNAL_TIMEFRAME PERIOD_M15
#define TSI_BIAS_TIMEFRAME PERIOD_H4
#define TSI_CONFIRM_TIMEFRAME PERIOD_H1
#define TSI_MAGIC 30612026

struct TSIConfig
{
   string symbol;
   long   magic;
   double risk_percent;
   double max_daily_loss_percent;
   int    max_trades_per_day;
   int    max_consecutive_losses;
   int    max_spread_points;
   int    max_positions;
   int    session_start_utc_hour;
   int    session_end_utc_hour;
   bool   allow_london;
   bool   allow_new_york;
   bool   enable_trend;
   bool   enable_sweep;
   bool   enable_range;
   bool   use_manual_news;
   int    news_blackout_before_min;
   int    news_blackout_after_min;
   int    cooldown_bars;
};

void TSI_SetDefaults(TSIConfig &cfg)
{
   cfg.symbol=TSI_DEFAULT_SYMBOL;
   cfg.magic=TSI_MAGIC;
   cfg.risk_percent=0.25;
   cfg.max_daily_loss_percent=1.5;
   cfg.max_trades_per_day=4;
   cfg.max_consecutive_losses=3;
   cfg.max_spread_points=20;
   cfg.max_positions=1;
   cfg.session_start_utc_hour=7;
   cfg.session_end_utc_hour=22;
   cfg.allow_london=true;
   cfg.allow_new_york=true;
   cfg.enable_trend=true;
   cfg.enable_sweep=true;
   cfg.enable_range=true;
   cfg.use_manual_news=true;
   cfg.news_blackout_before_min=30;
   cfg.news_blackout_after_min=30;
   cfg.cooldown_bars=2;
}
#endif
