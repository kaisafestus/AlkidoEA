#ifndef __LONDON_SESSION_MQH__
#define __LONDON_SESSION_MQH__

#include "../Core/Types.mqh"

class CLondonSession
{
public:

   SessionData Calculate()
   {
      SessionData session;

      session.High = 0;
      session.Low = DBL_MAX;
      session.Valid = false;

      MqlRates rates[];
      int copied = CopyRates(_Symbol, PERIOD_M15, 0, 500, rates);

      if(copied <= 0)
         return session;

      ArraySetAsSeries(rates, true);

      for(int i=0; i<copied; i++)
      {
         MqlDateTime dt;
         TimeToStruct(rates[i].time, dt);

         if(dt.hour >= 8 && dt.hour < 13)
         {
            if(rates[i].high > session.High)
               session.High = rates[i].high;

            if(rates[i].low < session.Low)
               session.Low = rates[i].low;

            session.Valid = true;
         }
      }

      if(session.Valid)
      {
         session.Midpoint = (session.High + session.Low) / 2.0;
         session.Range = session.High - session.Low;
      }

      return session;
   }
};

#endif
