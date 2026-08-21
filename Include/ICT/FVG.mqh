#ifndef __FVG_MQH__
#define __FVG_MQH__

enum FVGDirection
{
   FVG_NONE,
   FVG_BULLISH,
   FVG_BEARISH
};

struct FVGResult
{
   bool Found;
   FVGDirection Direction;

   double Upper;
   double Lower;

   double Size;

   int FirstShift;
   int MiddleShift;
   int ThirdShift;

   datetime Time;
};

class CFVG
{
public:

   FVGResult DetectLatest(
      ENUM_TIMEFRAMES tf,
      int startShift=1,
      int lookback=50,
      double minimumPoints=0)
   {
      FVGResult result;

      result.Found=false;
      result.Direction=FVG_NONE;
      result.Upper=0;
      result.Lower=0;
      result.Size=0;
      result.FirstShift=-1;
      result.MiddleShift=-1;
      result.ThirdShift=-1;
      result.Time=0;

      for(int middle=startShift;
          middle<startShift+lookback;
          middle++)
      {
         int first=middle+1;
         int third=middle-1;

         if(iBars(_Symbol,tf)<=first)
            continue;

         double firstHigh=iHigh(_Symbol,tf,first);
         double firstLow=iLow(_Symbol,tf,first);

         double thirdHigh=iHigh(_Symbol,tf,third);
         double thirdLow=iLow(_Symbol,tf,third);

         /*
            Bullish FVG:
            Third candle low remains above
            first candle high.
         */

         if(thirdLow>firstHigh)
         {
            double size=thirdLow-firstHigh;

            if(size>=minimumPoints*_Point)
            {
               result.Found=true;
               result.Direction=FVG_BULLISH;
               result.Upper=thirdLow;
               result.Lower=firstHigh;
               result.Size=size;
               result.FirstShift=first;
               result.MiddleShift=middle;
               result.ThirdShift=third;
               result.Time=iTime(
                  _Symbol,
                  tf,
                  middle
               );

               return result;
            }
         }

         /*
            Bearish FVG:
            Third candle high remains below
            first candle low.
         */

         if(thirdHigh<firstLow)
         {
            double size=firstLow-thirdHigh;

            if(size>=minimumPoints*_Point)
            {
               result.Found=true;
               result.Direction=FVG_BEARISH;
               result.Upper=firstLow;
               result.Lower=thirdHigh;
               result.Size=size;
               result.FirstShift=first;
               result.MiddleShift=middle;
               result.ThirdShift=third;
               result.Time=iTime(
                  _Symbol,
                  tf,
                  middle
               );

               return result;
            }
         }
      }

      return result;
   }
};

#endif
