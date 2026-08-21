#ifndef __ALKIDO_HTF_BIAS_MQH__
#define __ALKIDO_HTF_BIAS_MQH__

enum HTFBiasType
{
   HTF_BIAS_NEUTRAL = 0,
   HTF_BIAS_BULLISH,
   HTF_BIAS_BEARISH
};

struct HTFBiasResult
{
   HTFBiasType Bias;

   double RecentHigh;
   double PreviousHigh;

   double RecentLow;
   double PreviousLow;

   bool HigherHigh;
   bool HigherLow;

   bool LowerHigh;
   bool LowerLow;

   bool Valid;

   string Reason;
};

class CHTFBias
{
private:

   bool FindSwingHigh(
      ENUM_TIMEFRAMES timeframe,
      int startShift,
      int lookback,
      double &price)
   {
      price=0.0;

      int bars=
         Bars(_Symbol,timeframe);

      if(bars<
         startShift+
         lookback+
         5)
         return false;

      double best=0.0;

      for(
         int i=startShift;
         i<startShift+lookback;
         i++)
      {
         double high=
            iHigh(
               _Symbol,
               timeframe,
               i
            );

         if(high<=0.0)
            continue;

         if(best==0.0 || high>best)
            best=high;
      }

      if(best<=0.0)
         return false;

      price=best;

      return true;
   }

   bool FindSwingLow(
      ENUM_TIMEFRAMES timeframe,
      int startShift,
      int lookback,
      double &price)
   {
      price=0.0;

      int bars=
         Bars(_Symbol,timeframe);

      if(bars<
         startShift+
         lookback+
         5)
         return false;

      double best=0.0;

      for(
         int i=startShift;
         i<startShift+lookback;
         i++)
      {
         double low=
            iLow(
               _Symbol,
               timeframe,
               i
            );

         if(low<=0.0)
            continue;

         if(best==0.0 || low<best)
            best=low;
      }

      if(best<=0.0)
         return false;

      price=best;

      return true;
   }

   bool IsBullishStructure(
      ENUM_TIMEFRAMES timeframe)
   {
      double recentHigh;
      double previousHigh;
      double recentLow;
      double previousLow;

      if(!FindSwingHigh(
         timeframe,
         1,
         8,
         recentHigh))
         return false;

      if(!FindSwingHigh(
         timeframe,
         9,
         8,
         previousHigh))
         return false;

      if(!FindSwingLow(
         timeframe,
         1,
         8,
         recentLow))
         return false;

      if(!FindSwingLow(
         timeframe,
         9,
         8,
         previousLow))
         return false;

      return(
         recentHigh>previousHigh &&
         recentLow>previousLow
      );
   }

   bool IsBearishStructure(
      ENUM_TIMEFRAMES timeframe)
   {
      double recentHigh;
      double previousHigh;
      double recentLow;
      double previousLow;

      if(!FindSwingHigh(
         timeframe,
         1,
         8,
         recentHigh))
         return false;

      if(!FindSwingHigh(
         timeframe,
         9,
         8,
         previousHigh))
         return false;

      if(!FindSwingLow(
         timeframe,
         1,
         8,
         recentLow))
         return false;

      if(!FindSwingLow(
         timeframe,
         9,
         8,
         previousLow))
         return false;

      return(
         recentHigh<previousHigh &&
         recentLow<previousLow
      );
   }

public:

   HTFBiasResult Analyze(
      ENUM_TIMEFRAMES timeframe)
   {
      HTFBiasResult result;

      result.Bias=
         HTF_BIAS_NEUTRAL;

      result.RecentHigh=0.0;
      result.PreviousHigh=0.0;

      result.RecentLow=0.0;
      result.PreviousLow=0.0;

      result.HigherHigh=false;
      result.HigherLow=false;

      result.LowerHigh=false;
      result.LowerLow=false;

      result.Valid=false;

      result.Reason="";

      if(!FindSwingHigh(
         timeframe,
         1,
         8,
         result.RecentHigh))
      {
         result.Reason=
            "Unable to find recent high";

         return result;
      }

      if(!FindSwingHigh(
         timeframe,
         9,
         8,
         result.PreviousHigh))
      {
         result.Reason=
            "Unable to find previous high";

         return result;
      }

      if(!FindSwingLow(
         timeframe,
         1,
         8,
         result.RecentLow))
      {
         result.Reason=
            "Unable to find recent low";

         return result;
      }

      if(!FindSwingLow(
         timeframe,
         9,
         8,
         result.PreviousLow))
      {
         result.Reason=
            "Unable to find previous low";

         return result;
      }

      result.HigherHigh=
         result.RecentHigh>
         result.PreviousHigh;

      result.HigherLow=
         result.RecentLow>
         result.PreviousLow;

      result.LowerHigh=
         result.RecentHigh<
         result.PreviousHigh;

      result.LowerLow=
         result.RecentLow<
         result.PreviousLow;

      if(
         result.HigherHigh &&
         result.HigherLow
      )
      {
         result.Bias=
            HTF_BIAS_BULLISH;

         result.Valid=true;

         result.Reason=
            "Bullish HH + HL structure";

         return result;
      }

      if(
         result.LowerHigh &&
         result.LowerLow
      )
      {
         result.Bias=
            HTF_BIAS_BEARISH;

         result.Valid=true;

         result.Reason=
            "Bearish LH + LL structure";

         return result;
      }

      result.Bias=
         HTF_BIAS_NEUTRAL;

      result.Reason=
         "Mixed or transitional structure";

      return result;
   }

   bool IsBullish(
      ENUM_TIMEFRAMES timeframe)
   {
      HTFBiasResult result=
         Analyze(timeframe);

      return(
         result.Valid &&
         result.Bias==
         HTF_BIAS_BULLISH
      );
   }

   bool IsBearish(
      ENUM_TIMEFRAMES timeframe)
   {
      HTFBiasResult result=
         Analyze(timeframe);

      return(
         result.Valid &&
         result.Bias==
         HTF_BIAS_BEARISH
      );
   }

   bool IsAligned(
      HTFBiasResult &h4,
      HTFBiasResult &h1,
      HTFBiasType direction)
   {
      if(!h4.Valid || !h1.Valid)
         return false;

      return(
         h4.Bias==direction &&
         h1.Bias==direction
      );
   }

   string BiasToString(
      HTFBiasType bias)
   {
      if(bias==HTF_BIAS_BULLISH)
         return "BULLISH";

      if(bias==HTF_BIAS_BEARISH)
         return "BEARISH";

      return "NEUTRAL";
   }
};

#endif
