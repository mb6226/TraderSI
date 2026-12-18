#ifndef TRADERSI_POSITION_SIZER_MQH
#define TRADERSI_POSITION_SIZER_MQH
class CTSIPositionSizer
{
public:
   double CalculateLots(const string symbol,const double risk_percent,const double entry,const double stop_loss)
   {
      double equity=AccountInfoDouble(ACCOUNT_EQUITY);
      double risk_cash=equity*risk_percent/100.0;
      double tick_size=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE);
      double tick_value=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_VALUE_LOSS);
      if(tick_value<=0) tick_value=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_VALUE);
      double distance=MathAbs(entry-stop_loss);
      if(risk_cash<=0 || tick_size<=0 || tick_value<=0 || distance<=0) return 0.0;
      double loss_per_lot=(distance/tick_size)*tick_value;
      if(loss_per_lot<=0) return 0.0;
      double raw=risk_cash/loss_per_lot;
      double step=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
      double minv=SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN);
      double maxv=SymbolInfoDouble(symbol,SYMBOL_VOLUME_MAX);
      if(step<=0) return 0.0;
      double lots=MathFloor(raw/step)*step;
      if(lots<minv) return 0.0; // Never round up beyond requested risk.
      lots=MathMin(lots,maxv);
      return NormalizeDouble(lots,2);
   }
};
#endif
