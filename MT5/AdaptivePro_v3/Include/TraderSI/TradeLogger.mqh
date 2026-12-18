#ifndef TRADERSI_TRADE_LOGGER_MQH
#define TRADERSI_TRADE_LOGGER_MQH
class CTSITradeLogger
{
private:
   int m_file;
public:
   CTSITradeLogger(void) { m_file=INVALID_HANDLE; }
   bool Open(const string filename)
   {
      m_file=FileOpen(filename,FILE_READ|FILE_WRITE|FILE_CSV|FILE_SHARE_WRITE|FILE_ANSI,';');
      if(m_file==INVALID_HANDLE) return false;
      if(FileSize(m_file)==0) FileWrite(m_file,"time","symbol","strategy","direction","entry","sl","tp","score","reason");
      FileSeek(m_file,0,SEEK_END);
      return true;
   }
   void LogSignal(const string symbol,const TSISignal &s)
   {
      if(m_file==INVALID_HANDLE) return;
      FileWrite(m_file,TimeToString(s.bar_time,TIME_DATE|TIME_MINUTES),symbol,(int)s.strategy,(int)s.direction,
                DoubleToString(s.entry,_Digits),DoubleToString(s.stop_loss,_Digits),DoubleToString(s.take_profit,_Digits),
                DoubleToString(s.score,2),s.reason);
      FileFlush(m_file);
   }
   void Close(void) { if(m_file!=INVALID_HANDLE) { FileClose(m_file); m_file=INVALID_HANDLE; } }
};
#endif
