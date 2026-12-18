#ifndef TRADERSI_TRADE_MANAGER_MQH
#define TRADERSI_TRADE_MANAGER_MQH
#include <Trade/Trade.mqh>

class CTSITradeManager
{
private:
   CTrade m_trade;
   long m_magic;
   double m_be_r;
   double m_trail_atr;
public:
   void Configure(const long magic,const double breakeven_r=1.0,const double trail_atr=2.0)
   { m_magic=magic; m_be_r=breakeven_r; m_trail_atr=trail_atr; m_trade.SetExpertMagicNumber(magic); }
   void Manage(const string symbol,const double atr_value)
   {
      if(atr_value<=0) return;
      double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
      long stops=SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL);
      long freeze=SymbolInfoInteger(symbol,SYMBOL_TRADE_FREEZE_LEVEL);
      double min_dist=MathMax(stops,freeze)*point;
      for(int i=PositionsTotal()-1;i>=0;i--)
      {
         ulong ticket=PositionGetTicket(i);
         if(ticket==0 || PositionGetString(POSITION_SYMBOL)!=symbol || PositionGetInteger(POSITION_MAGIC)!=m_magic) continue;
         ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
         double open=PositionGetDouble(POSITION_PRICE_OPEN);
         double sl=PositionGetDouble(POSITION_SL);
         double tp=PositionGetDouble(POSITION_TP);
         double bid=SymbolInfoDouble(symbol,SYMBOL_BID),ask=SymbolInfoDouble(symbol,SYMBOL_ASK);
         double risk=MathAbs(open-sl);
         if(risk<=0) risk=atr_value; // Preserve management after the stop has reached breakeven.
         double next_sl=sl;
         if(type==POSITION_TYPE_BUY)
         {
            double price=bid;
            if(price-open>=risk*m_be_r) next_sl=MathMax(next_sl,open);
            double trail=price-atr_value*m_trail_atr;
            if(price-trail>=min_dist) next_sl=MathMax(next_sl,trail);
            if(next_sl>sl && price-next_sl>=min_dist) m_trade.PositionModify(ticket,next_sl,tp);
         }
         else if(type==POSITION_TYPE_SELL)
         {
            double price=ask;
            if(open-price>=risk*m_be_r) next_sl=(next_sl==0?open:MathMin(next_sl,open));
            double trail=price+atr_value*m_trail_atr;
            if(trail-price>=min_dist) next_sl=(next_sl==0?trail:MathMin(next_sl,trail));
            if((sl==0 || next_sl<sl) && next_sl-price>=min_dist) m_trade.PositionModify(ticket,next_sl,tp);
         }
      }
   }
};
#endif
