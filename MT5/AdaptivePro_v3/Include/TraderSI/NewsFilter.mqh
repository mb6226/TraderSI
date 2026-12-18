#ifndef TRADERSI_NEWS_FILTER_MQH
#define TRADERSI_NEWS_FILTER_MQH
// Manual timestamp blackout. This module does NOT claim to provide a live economic calendar.
// Store event times in broker/server time unless the caller converts them before adding.
class CTSINewsFilter
{
private:
   datetime m_events[];
   int m_before;
   int m_after;
   bool m_enabled;
public:
   void Configure(const bool enabled,const int minutes_before,const int minutes_after)
   { m_enabled=enabled; m_before=MathMax(0,minutes_before); m_after=MathMax(0,minutes_after); }
   void Clear(void) { ArrayResize(m_events,0); }
   void AddEvent(const datetime event_time)
   {
      int n=ArraySize(m_events); ArrayResize(m_events,n+1); m_events[n]=event_time;
   }
   bool IsBlocked(const datetime now,string &reason) const
   {
      reason="";
      if(!m_enabled) return false;
      for(int i=0;i<ArraySize(m_events);i++)
      {
         datetime from=m_events[i]-m_before*60;
         datetime to=m_events[i]+m_after*60;
         if(now>=from && now<=to) { reason="Manual high-impact news blackout"; return true; }
      }
      return false;
   }
};
#endif
