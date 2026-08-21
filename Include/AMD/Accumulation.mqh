#ifndef __AMD_ACCUMULATION_MQH__
#define __AMD_ACCUMULATION_MQH__

struct AccumulationResult
{
   bool Valid;

   double High;
   double Low;
   double Midpoint;
   double Range;

   datetime StartTime;
   datetime EndTime;
};

class CAccumulation
{
public:

   AccumulationResult Detect(
      datetime sessionStart,
      datetime sessionEnd)
   {
      AccumulationResult result;

      result.Valid=false;
      result.High=0;
      result.Low=0;
      result.Midpoint=0;
      result.Range=0;
      result.StartTime=sessionStart;
      result.EndTime=sessionEnd;

      if(sessionEnd<=sessionStart)
         return result;

      MqlRates rates[];

      int copied=CopyRates(
         _Symbol,
         PERIOD_M5,
         sessionStart,
         sessionEnd,
         rates
      );

      if(copied<=0)
         return result;

      double high=-DBL_MAX;
      double low=DBL_MAX;

      for(int i=0;i<copied;i++)
      {
         if(rates[i].high>high)
            high=rates[i].high;

         if(rates[i].low<low)
            low=rates[i].low;
      }

      if(high<=low)
         return result;

      result.High=high;
      result.Low=low;
      result.Range=high-low;
      result.Midpoint=
         low+(result.Range/2.0);

      result.Valid=true;

      return result;
   }
};

#endif
