#ifndef __DISPLACEMENT_MQH__
#define __DISPLACEMENT_MQH__

enum DisplacementDirection
{
   DISPLACEMENT_NONE,
   DISPLACEMENT_BULLISH,
   DISPLACEMENT_BEARISH
};

struct DisplacementResult
{
   bool Detected;
   DisplacementDirection Direction;

   double Open;
   double Close;
   double High;
   double Low;

   double Range;
   double Body;
   double BodyRatio;

   double AverageRange;
   double RangeExpansion;

   datetime Time;
};

class CDisplacement
{
private:

   double AverageCandleRange(
      ENUM_TIMEFRAMES tf,
      int startShift,
      int sampleSize)
   {
      if(sampleSize<=0)
         return 0;

      double total=0;
      int count=0;

      for(int i=startShift;i<startShift+sampleSize;i++)
      {
         double high=iHigh(_Symbol,tf,i);
         double low=iLow(_Symbol,tf,i);

         double range=high-low;

         if(range>0)
         {
            total+=range;
            count++;
         }
      }

      if(count==0)
         return 0;

      return total/count;
   }

public:

   DisplacementResult Detect(
      ENUM_TIMEFRAMES tf,
      int shift=1,
      int averageSample=20,
      double minimumBodyRatio=0.60,
      double minimumExpansion=1.30)
   {
      DisplacementResult result;

      result.Detected=false;
      result.Direction=DISPLACEMENT_NONE;
      result.Open=0;
      result.Close=0;
      result.High=0;
      result.Low=0;
      result.Range=0;
      result.Body=0;
      result.BodyRatio=0;
      result.AverageRange=0;
      result.RangeExpansion=0;
      result.Time=0;

      double open=iOpen(_Symbol,tf,shift);
      double close=iClose(_Symbol,tf,shift);
      double high=iHigh(_Symbol,tf,shift);
      double low=iLow(_Symbol,tf,shift);

      double range=high-low;

      if(range<=0)
         return result;

      double body=MathAbs(close-open);

      double bodyRatio=body/range;

      double averageRange=
         AverageCandleRange(
            tf,
            shift+1,
            averageSample
         );

      if(averageRange<=0)
         return result;

      double expansion=
         range/averageRange;

      result.Open=open;
      result.Close=close;
      result.High=high;
      result.Low=low;
      result.Range=range;
      result.Body=body;
      result.BodyRatio=bodyRatio;
      result.AverageRange=averageRange;
      result.RangeExpansion=expansion;
      result.Time=iTime(_Symbol,tf,shift);

      if(
         close>open &&
         bodyRatio>=minimumBodyRatio &&
         expansion>=minimumExpansion
      )
      {
         result.Detected=true;
         result.Direction=DISPLACEMENT_BULLISH;

         return result;
      }

      if(
         close<open &&
         bodyRatio>=minimumBodyRatio &&
         expansion>=minimumExpansion
      )
      {
         result.Detected=true;
         result.Direction=DISPLACEMENT_BEARISH;

         return result;
      }

      return result;
   }
};

#endif
