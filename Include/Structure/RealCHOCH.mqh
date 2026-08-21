#ifndef __REAL_CHOCH_MQH__
#define __REAL_CHOCH_MQH__

#include "SwingHistory.mqh"

enum CHOCHDirection
{
   CHOCH_NONE = 0,
   CHOCH_BULLISH = 1,
   CHOCH_BEARISH = -1
};

struct CHOCHResult
{
   bool Detected;
   CHOCHDirection Direction;
   double BrokenLevel;
   datetime DetectionTime;
};

class CRealCHOCH
{
public:

   CHOCHResult Detect(
      ENUM_TIMEFRAMES tf,
      MarketBias currentBias,
      int lookback=300,
      int strength=3)
   {
      CHOCHResult result;

      result.Detected=false;
      result.Direction=CHOCH_NONE;
      result.BrokenLevel=0;
      result.DetectionTime=0;

      CSwingHistory history;

      SwingPair highs =
         history.GetRecentHighs(tf,lookback,strength);

      SwingPair lows =
         history.GetRecentLows(tf,lookback,strength);

      double closedPrice=iClose(_Symbol,tf,1);

      /*
         Bearish structure:
         price breaks the most recent lower-high.
         This is a potential bullish CHOCH.
      */

      if(currentBias==BIAS_BEARISH &&
         highs.Latest.Found &&
         closedPrice>highs.Latest.Price)
      {
         result.Detected=true;
         result.Direction=CHOCH_BULLISH;
         result.BrokenLevel=highs.Latest.Price;
         result.DetectionTime=iTime(_Symbol,tf,1);

         return result;
      }

      /*
         Bullish structure:
         price breaks the most recent higher-low.
         This is a potential bearish CHOCH.
      */

      if(currentBias==BIAS_BULLISH &&
         lows.Latest.Found &&
         closedPrice<lows.Latest.Price)
      {
         result.Detected=true;
         result.Direction=CHOCH_BEARISH;
         result.BrokenLevel=lows.Latest.Price;
         result.DetectionTime=iTime(_Symbol,tf,1);

         return result;
      }

      return result;
   }
};

#endif
