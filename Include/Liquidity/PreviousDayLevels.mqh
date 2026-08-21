#ifndef __PREVIOUS_DAY_LEVELS_MQH__
#define __PREVIOUS_DAY_LEVELS_MQH__

struct DailyLevels
{
   double High;
   double Low;
   datetime HighTime;
   datetime LowTime;
   bool Valid;
};

class CPreviousDayLevels
{
public:

   DailyLevels Calculate()
   {
      DailyLevels result;

      result.High=0;
      result.Low=0;
      result.HighTime=0;
      result.LowTime=0;
      result.Valid=false;

      MqlRates rates[];

      int copied=CopyRates(
         _Symbol,
         PERIOD_D1,
         1,
         1,
         rates
      );

      if(copied!=1)
         return result;

      result.High=rates[0].high;
      result.Low=rates[0].low;
      result.HighTime=rates[0].time;
      result.LowTime=rates[0].time;
      result.Valid=true;

      return result;
   }
};

#endif
