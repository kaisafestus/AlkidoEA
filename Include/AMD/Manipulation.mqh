#ifndef __AMD_MANIPULATION_MQH__
#define __AMD_MANIPULATION_MQH__

enum ManipulationDirection
{
   MANIPULATION_NONE,
   MANIPULATION_BULLISH,
   MANIPULATION_BEARISH
};

struct ManipulationResult
{
   bool Detected;

   ManipulationDirection Direction;

   double ReferenceLevel;
   double ExtremePrice;
   double ClosePrice;

   datetime Time;
};

class CManipulation
{
public:

   ManipulationResult Detect(
      ENUM_TIMEFRAMES tf,
      double accumulationHigh,
      double accumulationLow)
   {
      ManipulationResult result;

      result.Detected=false;
      result.Direction=MANIPULATION_NONE;
      result.ReferenceLevel=0;
      result.ExtremePrice=0;
      result.ClosePrice=0;
      result.Time=0;

      if(
         accumulationHigh<=0 ||
         accumulationLow<=0 ||
         accumulationHigh<=accumulationLow
      )
         return result;

      int shift=1;

      double high=iHigh(_Symbol,tf,shift);
      double low=iLow(_Symbol,tf,shift);
      double close=iClose(_Symbol,tf,shift);

      /*
         Bullish manipulation:

         Price takes the accumulation low
         and closes back above it.
      */

      if(
         low<accumulationLow &&
         close>accumulationLow
      )
      {
         result.Detected=true;
         result.Direction=MANIPULATION_BULLISH;
         result.ReferenceLevel=accumulationLow;
         result.ExtremePrice=low;
         result.ClosePrice=close;
         result.Time=iTime(_Symbol,tf,shift);

         return result;
      }

      /*
         Bearish manipulation:

         Price takes the accumulation high
         and closes back below it.
      */

      if(
         high>accumulationHigh &&
         close<accumulationHigh
      )
      {
         result.Detected=true;
         result.Direction=MANIPULATION_BEARISH;
         result.ReferenceLevel=accumulationHigh;
         result.ExtremePrice=high;
         result.ClosePrice=close;
         result.Time=iTime(_Symbol,tf,shift);

         return result;
      }

      return result;
   }
};

#endif
