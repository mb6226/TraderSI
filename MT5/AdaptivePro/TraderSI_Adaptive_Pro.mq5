// TraderSI Adaptive Pro v2.0 — MT5 research EA
// Compile in MetaEditor; demo/backtest before live use. No profit guarantee.
#property strict
#property version "2.00"
#include <Trade/Trade.mqh>
CTrade tr;
enum REGIME { UNKNOWN, TREND, RANGE, TRANSITION };
input string TradeSymbol="";
input ENUM_TIMEFRAMES RegimeTF=PERIOD_H1,TrendTF=PERIOD_H4,EntryTF=PERIOD_M15;
input int ADXPeriod=14,FastEMA=50,SlowEMA=200,PullEMA=20,RSIPeriod=14,ATRPeriod=14,BBPeriod=20,SweepBars=20;
input double ADXTrend=23,ADXRange=17,RiskPct=0.35,DailyLossPct=1.5,MaxSpreadPts=18,RR=2;
input double TrendATR=1.8,SweepATR=1.5,RangeATR=1.4,BEatR=1,TrailATR=1.2;
input int StartHour=7,EndHour=18,Slippage=15;
input bool UseSession=true,UseManualNews=false,OnePosition=true,UseBE=true,UseTrail=true;
input bool TrendModule=true,SweepModule=true,RangeModule=true;
input string NewsTimes=""; // broker server time YYYY.MM.DD HH:MI|...; blocks +/- 60min
input ulong Magic=26121820;
string s; int adxH,rfH,rsH,tfH,tsH,emaH,rsiH,atrH,bbH; datetime bar=0; string last="NONE";
bool V(int h,int b,int sh,double &v){double a[];ArraySetAsSeries(a,true);if(CopyBuffer(h,b,sh,1,a)!=1)return false;v=a[0];return true;}
bool NewBar(){datetime t=iTime(s,EntryTF,0);if(!t||t==bar)return false;bar=t;return true;}
bool SessionOK(){if(!UseSession)return true;MqlDateTime d;TimeToStruct(TimeCurrent(),d);if(StartHour==EndHour)return true;if(StartHour<EndHour)return d.hour>=StartHour&&d.hour<EndHour;return d.hour>=StartHour||d.hour<EndHour;}
bool News(){if(!UseManualNews||NewsTimes=="")return false;string a[];int n=StringSplit(NewsTimes,'|',a);for(int i=0;i<n;i++){datetime t=StringToTime(a[i]);if(t>0&&MathAbs((long)(TimeCurrent()-t))<=3600)return true;}return false;}
bool Spread(double &p){double pt=SymbolInfoDouble(s,SYMBOL_POINT);p=(SymbolInfoDouble(s,SYMBOL_ASK)-SymbolInfoDouble(s,SYMBOL_BID))/pt;return p<=MaxSpreadPts;}
bool PositionOpen(){for(int i=PositionsTotal()-1;i>=0;i--){ulong t=PositionGetTicket(i);if(t&&PositionGetString(POSITION_SYMBOL)==s&&(ulong)PositionGetInteger(POSITION_MAGIC)==Magic)return true;}return false;}
double Lots(double en,double sl){double cash=AccountInfoDouble(ACCOUNT_EQUITY)*RiskPct/100,tick=SymbolInfoDouble(s,SYMBOL_TRADE_TICK_SIZE),val=SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE_LOSS);if(val<=0)val=SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE);double step=SymbolInfoDouble(s,SYMBOL_VOLUME_STEP),mn=SymbolInfoDouble(s,SYMBOL_VOLUME_MIN),mx=SymbolInfoDouble(s,SYMBOL_VOLUME_MAX);if(cash<=0||tick<=0||val<=0||step<=0||en==sl)return 0;double v=MathFloor(MathMin(mx,cash/(MathAbs(en-sl)/tick*val))/step)*step;if(v<mn)return 0;return NormalizeDouble(v,step<.001?4:(step<.01?3:2));}
bool DailyStop(){if(DailyLossPct<=0)return false;MqlDateTime d;TimeToStruct(TimeCurrent(),d);d.hour=0;d.min=0;d.sec=0;if(!HistorySelect(StructToTime(d),TimeCurrent()))return false;double pnl=0;for(int i=0;i<HistoryDealsTotal();i++){ulong t=HistoryDealGetTicket(i);long ty=HistoryDealGetInteger(t,DEAL_TYPE);if(ty==DEAL_TYPE_BUY||ty==DEAL_TYPE_SELL)pnl+=HistoryDealGetDouble(t,DEAL_PROFIT)+HistoryDealGetDouble(t,DEAL_SWAP)+HistoryDealGetDouble(t,DEAL_COMMISSION);}return pnl<=-AccountInfoDouble(ACCOUNT_BALANCE)*DailyLossPct/100;}
void Manage(double atr){for(int i=PositionsTotal()-1;i>=0;i--){ulong t=PositionGetTicket(i);if(!t||PositionGetString(POSITION_SYMBOL)!=s||(ulong)PositionGetInteger(POSITION_MAGIC)!=Magic)continue;long ty=PositionGetInteger(POSITION_TYPE);double op=PositionGetDouble(POSITION_PRICE_OPEN),sl=PositionGetDouble(POSITION_SL),tp=PositionGetDouble(POSITION_TP),risk=MathAbs(op-sl);if(risk<=0)continue;double px=ty==POSITION_TYPE_BUY?SymbolInfoDouble(s,SYMBOL_BID):SymbolInfoDouble(s,SYMBOL_ASK),gain=ty==POSITION_TYPE_BUY?px-op:op-px,nsl=sl;if(UseBE&&gain>=risk*BEatR)nsl=op;if(UseTrail&&atr>0&&gain>risk){double c=ty==POSITION_TYPE_BUY?px-atr*TrailATR:px+atr*TrailATR;nsl=ty==POSITION_TYPE_BUY?MathMax(nsl,c):(nsl==0?c:MathMin(nsl,c));}if((ty==POSITION_TYPE_BUY&&nsl>sl)||(ty==POSITION_TYPE_SELL&&nsl<sl))tr.PositionModify(t,NormalizeDouble(nsl,(int)SymbolInfoInteger(s,SYMBOL_DIGITS)),tp);}}
int OnInit(){s=TradeSymbol==""?_Symbol:TradeSymbol;if(!SymbolSelect(s,true))return INIT_FAILED;adxH=iADX(s,RegimeTF,ADXPeriod);rfH=iMA(s,RegimeTF,FastEMA,0,MODE_EMA,PRICE_CLOSE);rsH=iMA(s,RegimeTF,SlowEMA,0,MODE_EMA,PRICE_CLOSE);tfH=iMA(s,TrendTF,FastEMA,0,MODE_EMA,PRICE_CLOSE);tsH=iMA(s,TrendTF,SlowEMA,0,MODE_EMA,PRICE_CLOSE);emaH=iMA(s,EntryTF,PullEMA,0,MODE_EMA,PRICE_CLOSE);rsiH=iRSI(s,EntryTF,RSIPeriod,PRICE_CLOSE);atrH=iATR(s,EntryTF,ATRPeriod);bbH=iBands(s,EntryTF,BBPeriod,0,2,PRICE_CLOSE);if(adxH<0||rfH<0||rsH<0||tfH<0||tsH<0||emaH<0||rsiH<0||atrH<0||bbH<0)return INIT_FAILED;tr.SetExpertMagicNumber(Magic);tr.SetDeviationInPoints(Slippage);tr.SetTypeFillingBySymbol(s);return INIT_SUCCEEDED;}
void OnDeinit(const int r){int h[]={adxH,rfH,rsH,tfH,tsH,emaH,rsiH,atrH,bbH};for(int i=0;i<ArraySize(h);i++)if(h[i]>=0)IndicatorRelease(h[i]);Comment("");}
void OnTick(){
 double a,f,slw,atr,sp=0;bool rb=false,rs=false;REGIME rg=UNKNOWN;
 if(V(adxH,0,1,a)&&V(rfH,0,1,f)&&V(rsH,0,1,slw)&&V(atrH,0,1,atr)){double c=iClose(s,RegimeTF,1);rb=f>slw&&c>f;rs=f<slw&&c<f;if(a>=ADXTrend&&(rb||rs))rg=TREND;else if(a<=ADXRange)rg=RANGE;else rg=TRANSITION;}
 Manage(atr);Spread(sp);string rn=rg==TREND?"TREND":rg==RANGE?"RANGE":rg==TRANSITION?"TRANSITION":"UNKNOWN";Comment("TraderSI Adaptive Pro v2.0\n",s," | ",rn," | ADX ",DoubleToString(a,1),"\nSpread ",DoubleToString(sp,1)," | Risk ",DoubleToString(RiskPct,2),"% | ",last,"\nNews block ",News()?"YES":"NO"," | Position ",PositionOpen()?"OPEN":"FLAT");
 if(!NewBar()||!SessionOK()||!Spread(sp)||News()||DailyStop()||(OnePosition&&PositionOpen()))return;
 double htf,hts;if(!V(tfH,0,1,htf)||!V(tsH,0,1,hts))return;double hc=iClose(s,TrendTF,1);bool hb=htf>hts&&hc>htf,hs=htf<hts&&hc<htf;
 double rsi,e1,e2,at;if(!V(rsiH,0,1,rsi)||!V(emaH,0,1,e1)||!V(emaH,0,2,e2)||!V(atrH,0,1,at))return;
 double ask=SymbolInfoDouble(s,SYMBOL_ASK),bid=SymbolInfoDouble(s,SYMBOL_BID),entry=0,stop=0,target=0;int side=0;string module="";
 if(rg==TREND&&TrendModule){double c1=iClose(s,EntryTF,1),c2=iClose(s,EntryTF,2);if(hb&&iLow(s,EntryTF,1)<=e1&&c1>e1&&c2<=e2&&rsi>=50&&rsi<=68)side=1;if(hs&&iHigh(s,EntryTF,1)>=e1&&c1<e1&&c2>=e2&&rsi>=32&&rsi<=50)side=-1;if(side){module="TREND_PULLBACK";entry=side==1?ask:bid;stop=entry-side*at*TrendATR;target=entry+side*MathAbs(entry-stop)*RR;}}
 if(rg==RANGE&&SweepModule&&side==0){int ih=iHighest(s,EntryTF,MODE_HIGH,SweepBars,2),il=iLowest(s,EntryTF,MODE_LOW,SweepBars,2);if(ih>=0&&il>=0){double ph=iHigh(s,EntryTF,ih),pl=iLow(s,EntryTF,il),hi=iHigh(s,EntryTF,1),lo=iLow(s,EntryTF,1),o=iOpen(s,EntryTF,1),c=iClose(s,EntryTF,1);if(hi>ph&&c<ph&&c<o&&rsi<55)side=-1;if(lo<pl&&c>pl&&c>o&&rsi>45)side=1;if(side){module="LIQUIDITY_SWEEP";entry=side==1?ask:bid;double d=MathMax(at*SweepATR,MathAbs(entry-(side==1?lo:hi)));stop=entry-side*d;target=entry+side*d*RR;}}}
 if(rg==RANGE&&RangeModule&&side==0){double up,mid,low;if(V(bbH,0,1,up)&&V(bbH,1,1,mid)&&V(bbH,2,1,low)){double c=iClose(s,EntryTF,1),o=iOpen(s,EntryTF,1);if(c<low&&c>o&&rsi<35)side=1;if(c>up&&c<o&&rsi>65)side=-1;if(side){module="RANGE_MEAN_REVERSION";entry=side==1?ask:bid;stop=entry-side*at*RangeATR;target=mid;if((side==1&&target<=entry)||(side==-1&&target>=entry))target=entry+side*MathAbs(entry-stop)*RR;}}}
 if(!side)return;double minD=SymbolInfoInteger(s,SYMBOL_TRADE_STOPS_LEVEL)*SymbolInfoDouble(s,SYMBOL_POINT);if(side==1&&entry-stop<minD)stop=entry-minD;if(side==-1&&stop-entry<minD)stop=entry+minD;if(module!="RANGE_MEAN_REVERSION")target=entry+side*MathAbs(entry-stop)*RR;
 double vol=Lots(entry,stop);if(vol<=0)return;int dg=(int)SymbolInfoInteger(s,SYMBOL_DIGITS);bool ok=side==1?tr.Buy(vol,s,0,NormalizeDouble(stop,dg),NormalizeDouble(target,dg),module):tr.Sell(vol,s,0,NormalizeDouble(stop,dg),NormalizeDouble(target,dg),module);if(ok)last=module;else Print("Order error ",tr.ResultRetcode()," ",tr.ResultRetcodeDescription());
}