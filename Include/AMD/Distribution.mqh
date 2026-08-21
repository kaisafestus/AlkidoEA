#ifndef __AMD_DISTRIBUTION_MQH__
#define __AMD_DISTRIBUTION_MQH__

enum DistributionDirection
{
   DISTRIBUTION_NONE,
   DISTRIBUTION_BULLISH,
   DISTRIBUTION_BEARISH
};

struct DistributionResult
{
   bool Confirmed;

   DistributionDirection Direction;

   double Open;
   double Close;
   double High;
   double Low;

   double Range;
   double Body;
   double BodyRatio;

   datetime Time;
};

class CDistribution
{
public:

   DistributionResult Detect(
      ENUM_TIMEFRAMES tf,
      DistributionDirection expectedDirection,
      double minimumBodyRatio=0.60)
   {
      DistributionResult result;

      result.Confirmed=false;
      result.Direction=DISTRIBUTION_NONE;

      result.Open=0;
      result.Close=0;
      result.High=0;
      result.Low=0;

      result.Range=0;
      result.Body=0;
      result.BodyRatio=0;

      result.Time=0;

      int shift=1;

      double open=iOpen(_Symbol,tf,shift);
      double close=iClose(_Symbol,tf,shift);
      double high=iHigh(_Symbol,tf,shift);
      double low=iLow(_Symbol,tf,shift);

      double range=high-low;

      if(range<=0)
         return result;

      double body=MathAbs(close-open);
      double bodyRatio=body/range;

      result.Open=open;
      result.Close=close;
      result.High=high;
      result.Low=low;
      result.Range=range;
      result.Body=body;
      result.BodyRatio=bodyRatio;
      result.Time=iTime(_Symbol,tf,shift);

      if(
         expectedDirection==DISTRIBUTION_BULLISH &&
         close>open &&
         bodyRatio>=minimumBodyRatio
      )
      {
         result.Confirmed=true;
         result.Direction=DISTRIBUTION_BULLISH;

         return result;
      }

      if(
         expectedDirection==DISTRIBUTION_BEARISH &&
         close<open &&
         bodyRatio>=minimumBodyRatio
      )
      {
         result.Confirmed=true;
         result.Direction=DISTRIBUTION_BEARISH;

         return result;
      }

      return result;
   }
};

#endif
