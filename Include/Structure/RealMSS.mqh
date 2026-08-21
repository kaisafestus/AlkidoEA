#ifndef __REAL_MSS_MQH__
#define __REAL_MSS_MQH__

#include "RealCHOCH.mqh"

enum MSSDirection
{
   MSS_NONE = 0,
   MSS_BULLISH = 1,
   MSS_BEARISH = -1
};

struct MSSResult
{
   bool Detected;
   MSSDirection Direction;

   double BrokenLevel;
   double ClosePrice;

   double CandleRange;
   double BodySize;
   double BodyRatio;

   datetime DetectionTime;
};

class CRealMSS
{
private:

   bool IsBullishDisplacement(
      ENUM_TIMEFRAMES tf,
      int shift,
      double minimumBodyRatio=0.60)
   {
      double open=iOpen(_Symbol,tf,shift);
      double close=iClose(_Symbol,tf,shift);
      double high=iHigh(_Symbol,tf,shift);
      double low=iLow(_Symbol,tf,shift);

      double range=high-low;

      if(range<=0)
         return false;

      double body=MathAbs(close-open);
      double ratio=body/range;

      return close>open && ratio>=minimumBodyRatio;
   }

   bool IsBearishDisplacement(
      ENUM_TIMEFRAMES tf,
      int shift,
      double minimumBodyRatio=0.60)
   {
      double open=iOpen(_Symbol,tf,shift);
      double close=iClose(_Symbol,tf,shift);
      double high=iHigh(_Symbol,tf,shift);
      double low=iLow(_Symbol,tf,shift);

      double range=high-low;

      if(range<=0)
         return false;

      double body=MathAbs(close-open);
      double ratio=body/range;

      return close<open && ratio>=minimumBodyRatio;
   }

public:

   MSSResult Detect(
      ENUM_TIMEFRAMES tf,
      MarketBias currentBias,
      int lookback=300,
      int strength=3,
      double minimumBodyRatio=0.60)
   {
      MSSResult result;

      result.Detected=false;
      result.Direction=MSS_NONE;
      result.BrokenLevel=0;
      result.ClosePrice=0;
      result.CandleRange=0;
      result.BodySize=0;
      result.BodyRatio=0;
      result.DetectionTime=0;

      CSwingHistory history;

      SwingPair highs=
         history.GetRecentHighs(
            tf,
            lookback,
            strength
         );

      SwingPair lows=
         history.GetRecentLows(
            tf,
            lookback,
            strength
         );

      int shift=1;

      double closePrice=
         iClose(_Symbol,tf,shift);

      double openPrice=
         iOpen(_Symbol,tf,shift);

      double highPrice=
         iHigh(_Symbol,tf,shift);

      double lowPrice=
         iLow(_Symbol,tf,shift);

      double range=
         highPrice-lowPrice;

      double body=
         MathAbs(closePrice-openPrice);

      double ratio=0;

      if(range>0)
         ratio=body/range;

      /*
         Bullish MSS

         Existing bearish structure
         +
         closed candle breaks latest swing high
         +
         bullish displacement
      */

      if(
         currentBias==BIAS_BEARISH &&
         highs.Latest.Found &&
         closePrice>highs.Latest.Price &&
         IsBullishDisplacement(
            tf,
            shift,
            minimumBodyRatio
         )
      )
      {
         result.Detected=true;
         result.Direction=MSS_BULLISH;
         result.BrokenLevel=highs.Latest.Price;
         result.ClosePrice=closePrice;
         result.CandleRange=range;
         result.BodySize=body;
         result.BodyRatio=ratio;
         result.DetectionTime=iTime(
            _Symbol,
            tf,
            shift
         );

         return result;
      }

      /*
         Bearish MSS

         Existing bullish structure
         +
         closed candle breaks latest swing low
         +
         bearish displacement
      */

      if(
         currentBias==BIAS_BULLISH &&
         lows.Latest.Found &&
         closePrice<lows.Latest.Price &&
         IsBearishDisplacement(
            tf,
            shift,
            minimumBodyRatio
         )
      )
      {
         result.Detected=true;
         result.Direction=MSS_BEARISH;
         result.BrokenLevel=lows.Latest.Price;
         result.ClosePrice=closePrice;
         result.CandleRange=range;
         result.BodySize=body;
         result.BodyRatio=ratio;
         result.DetectionTime=iTime(
            _Symbol,
            tf,
            shift
         );

         return result;
      }

      return result;
   }
};

#endif
