#ifndef __ALKIDO_REAL_LIQUIDITY_SWEEP_MQH__
#define __ALKIDO_REAL_LIQUIDITY_SWEEP_MQH__

enum RealSweepDirection
{
   REAL_SWEEP_NONE = 0,
   REAL_SWEEP_BULLISH,
   REAL_SWEEP_BEARISH
};

struct LiquiditySweepResult
{
   bool Found;

   RealSweepDirection Direction;

   double LiquidityLevel;
   double SweepExtreme;
   double ReclaimClose;

   datetime SweepTime;

   bool WickThrough;
   bool ClosedBackInside;

   string Source;
   string Reason;
};

class CRealLiquiditySweep
{
private:

   void Reset(
      LiquiditySweepResult &result)
   {
      result.Found=false;

      result.Direction=
         REAL_SWEEP_NONE;

      result.LiquidityLevel=0.0;
      result.SweepExtreme=0.0;
      result.ReclaimClose=0.0;

      result.SweepTime=0;

      result.WickThrough=false;
      result.ClosedBackInside=false;

      result.Source="";
      result.Reason="";
   }

public:

   LiquiditySweepResult Detect(
      ENUM_TIMEFRAMES timeframe,
      double liquidityLevel,
      bool liquidityIsHigh,
      int shift=1)
   {
      LiquiditySweepResult result;

      Reset(result);

      if(
         liquidityLevel<=0.0 ||
         shift<1
      )
      {
         result.Reason=
            "Invalid liquidity level";

         return result;
      }

      double high=
         iHigh(
            _Symbol,
            timeframe,
            shift
         );

      double low=
         iLow(
            _Symbol,
            timeframe,
            shift
         );

      double close=
         iClose(
            _Symbol,
            timeframe,
            shift
         );

      datetime time=
         iTime(
            _Symbol,
            timeframe,
            shift
         );

      if(
         high<=0.0 ||
         low<=0.0 ||
         close<=0.0
      )
      {
         result.Reason=
            "Insufficient candle data";

         return result;
      }

      result.LiquidityLevel=
         liquidityLevel;

      result.SweepTime=time;

      /*
         High liquidity sweep:

         Price trades ABOVE the high,
         then closes BELOW the level.

         This represents a potential
         bearish liquidity raid.
      */

      if(liquidityIsHigh)
      {
         if(
            high>liquidityLevel &&
            close<liquidityLevel
         )
         {
            result.Found=true;

            result.Direction=
               REAL_SWEEP_BEARISH;

            result.SweepExtreme=high;
            result.ReclaimClose=close;

            result.WickThrough=true;
            result.ClosedBackInside=true;

            result.Reason=
               "High liquidity swept and reclaimed";

            return result;
         }
      }

      /*
         Low liquidity sweep:

         Price trades BELOW the low,
         then closes ABOVE the level.

         This represents a potential
         bullish liquidity raid.
      */

      if(!liquidityIsHigh)
      {
         if(
            low<liquidityLevel &&
            close>liquidityLevel
         )
         {
            result.Found=true;

            result.Direction=
               REAL_SWEEP_BULLISH;

            result.SweepExtreme=low;
            result.ReclaimClose=close;

            result.WickThrough=true;
            result.ClosedBackInside=true;

            result.Reason=
               "Low liquidity swept and reclaimed";

            return result;
         }
      }

      result.Reason=
         "No confirmed liquidity sweep";

      return result;
   }

   bool Bullish(
      ENUM_TIMEFRAMES timeframe,
      double liquidityLevel,
      int shift=1)
   {
      LiquiditySweepResult result=
         Detect(
            timeframe,
            liquidityLevel,
            false,
            shift
         );

      return(
         result.Found &&
         result.Direction==
         REAL_SWEEP_BULLISH
      );
   }

   bool Bearish(
      ENUM_TIMEFRAMES timeframe,
      double liquidityLevel,
      int shift=1)
   {
      LiquiditySweepResult result=
         Detect(
            timeframe,
            liquidityLevel,
            true,
            shift
         );

      return(
         result.Found &&
         result.Direction==
         REAL_SWEEP_BEARISH
      );
   }
};

#endif
