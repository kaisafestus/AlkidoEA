#ifndef __ORDER_BLOCKS_MQH__
#define __ORDER_BLOCKS_MQH__

enum OrderBlockDirection
{
   OB_NONE,
   OB_BULLISH,
   OB_BEARISH
};

struct OrderBlockResult
{
   bool Found;
   OrderBlockDirection Direction;

   double High;
   double Low;
   double Midpoint;

   double CandleOpen;
   double CandleClose;

   int Shift;

   datetime Time;
};

class COrderBlocks
{
private:

   bool IsBearishCandle(
      ENUM_TIMEFRAMES tf,
      int shift)
   {
      return iClose(_Symbol,tf,shift)
             <
             iOpen(_Symbol,tf,shift);
   }

   bool IsBullishCandle(
      ENUM_TIMEFRAMES tf,
      int shift)
   {
      return iClose(_Symbol,tf,shift)
             >
             iOpen(_Symbol,tf,shift);
   }

public:

   OrderBlockResult FindLatest(
      ENUM_TIMEFRAMES tf,
      OrderBlockDirection direction,
      int lookback=50,
      double minimumDisplacementRatio=0.60)
   {
      OrderBlockResult result;

      result.Found=false;
      result.Direction=OB_NONE;
      result.High=0;
      result.Low=0;
      result.Midpoint=0;
      result.CandleOpen=0;
      result.CandleClose=0;
      result.Shift=-1;
      result.Time=0;

      /*
         We search backwards through recent candles.

         The candidate candle is the final
         opposite-direction candle before
         a strong displacement candle.
      */

      for(int shift=2;
          shift<=lookback;
          shift++)
      {
         double displacementOpen=
            iOpen(_Symbol,tf,shift-1);

         double displacementClose=
            iClose(_Symbol,tf,shift-1);

         double displacementHigh=
            iHigh(_Symbol,tf,shift-1);

         double displacementLow=
            iLow(_Symbol,tf,shift-1);

         double displacementRange=
            displacementHigh-displacementLow;

         if(displacementRange<=0)
            continue;

         double displacementBody=
            MathAbs(
               displacementClose-
               displacementOpen
            );

         double bodyRatio=
            displacementBody/
            displacementRange;

         if(bodyRatio<minimumDisplacementRatio)
            continue;

         /*
            BULLISH ORDER BLOCK

            Previous candle is bearish.
            Following candle is strongly bullish.
         */

         if(
            direction==OB_BULLISH &&
            IsBearishCandle(tf,shift) &&
            displacementClose>displacementOpen
         )
         {
            result.Found=true;
            result.Direction=OB_BULLISH;

            result.High=iHigh(_Symbol,tf,shift);
            result.Low=iLow(_Symbol,tf,shift);

            result.Midpoint=
               (result.High+result.Low)/2.0;

            result.CandleOpen=
               iOpen(_Symbol,tf,shift);

            result.CandleClose=
               iClose(_Symbol,tf,shift);

            result.Shift=shift;
            result.Time=iTime(_Symbol,tf,shift);

            return result;
         }

         /*
            BEARISH ORDER BLOCK

            Previous candle is bullish.
            Following candle is strongly bearish.
         */

         if(
            direction==OB_BEARISH &&
            IsBullishCandle(tf,shift) &&
            displacementClose<displacementOpen
         )
         {
            result.Found=true;
            result.Direction=OB_BEARISH;

            result.High=iHigh(_Symbol,tf,shift);
            result.Low=iLow(_Symbol,tf,shift);

            result.Midpoint=
               (result.High+result.Low)/2.0;

            result.CandleOpen=
               iOpen(_Symbol,tf,shift);

            result.CandleClose=
               iClose(_Symbol,tf,shift);

            result.Shift=shift;
            result.Time=iTime(_Symbol,tf,shift);

            return result;
         }
      }

      return result;
   }
};

#endif
