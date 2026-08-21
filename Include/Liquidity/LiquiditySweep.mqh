#ifndef __LIQUIDITY_SWEEP_MQH__
#define __LIQUIDITY_SWEEP_MQH__

#include "LiquidityPools.mqh"

enum SweepDirection
{
   SWEEP_NONE,
   SWEEP_BULLISH,
   SWEEP_BEARISH
};

struct SweepResult
{
   bool Detected;
   SweepDirection Direction;

   double LiquidityPrice;
   double ExtremePrice;
   double ClosePrice;

   datetime Time;
};

class CLiquiditySweep
{
public:

   SweepResult Detect(
      ENUM_TIMEFRAMES tf,
      double liquidityPrice,
      bool lowLiquidity)
   {
      SweepResult result;

      result.Detected=false;
      result.Direction=SWEEP_NONE;
      result.LiquidityPrice=liquidityPrice;
      result.ExtremePrice=0;
      result.ClosePrice=0;
      result.Time=0;

      if(liquidityPrice<=0)
         return result;

      int shift=1;

      double high=iHigh(_Symbol,tf,shift);
      double low=iLow(_Symbol,tf,shift);
      double close=iClose(_Symbol,tf,shift);

      /*
         Bullish liquidity sweep:

         Price trades below a liquidity low
         and closes back above it.
      */

      if(
         lowLiquidity &&
         low<liquidityPrice &&
         close>liquidityPrice
      )
      {
         result.Detected=true;
         result.Direction=SWEEP_BULLISH;
         result.ExtremePrice=low;
         result.ClosePrice=close;
         result.Time=iTime(_Symbol,tf,shift);

         return result;
      }

      /*
         Bearish liquidity sweep:

         Price trades above a liquidity high
         and closes back below it.
      */

      if(
         !lowLiquidity &&
         high>liquidityPrice &&
         close<liquidityPrice
      )
      {
         result.Detected=true;
         result.Direction=SWEEP_BEARISH;
         result.ExtremePrice=high;
         result.ClosePrice=close;
         result.Time=iTime(_Symbol,tf,shift);

         return result;
      }

      return result;
   }
};

#endif
