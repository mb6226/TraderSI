#ifndef TRADERSI_SESSION_FILTER_MQH
#define TRADERSI_SESSION_FILTER_MQH

// Session hours are UTC. This avoids silently assuming broker server time.
// London/New York seasonal changes are approximated by a configurable UTC window;
// users should adjust inputs around DST transition weeks if exact local sessions matter.
class CTSISessionFilter
{
private:
   int m_start;
   int m_end;
   bool m_enabled;
public:
   void Configure(const int start_utc_hour,const int end_utc_hour,const bool enabled=true)
   {
      m_start=start_utc_hour;
      m_end=end_utc_hour;
      m_enabled=enabled;
   }
   bool IsAllowed(const datetime utc_time) const
   {
      if(!m_enabled) return true;
      MqlDateTime dt;
      TimeToStruct(utc_time,dt);
      if(m_start==m_end) return true;
      if(m_start<m_end) return (dt.hour>=m_start && dt.hour<m_end);
      return (dt.hour>=m_start || dt.hour<m_end);
   }
};
#endif
