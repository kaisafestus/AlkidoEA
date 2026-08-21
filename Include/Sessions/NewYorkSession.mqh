#ifndef __NEWYORK_SESSION_MQH__
#define __NEWYORK_SESSION_MQH__

class CNewYorkSession
{
public:

   bool IsTradingWindow()
   {
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);

      return (dt.hour >= 13 && dt.hour < 16);
   }
};

#endif
