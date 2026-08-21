#ifndef __SWING_HISTORY_MQH__
#define __SWING_HISTORY_MQH__

#include "SwingDetector.mqh"

struct SwingPair
{
   SwingResult Latest;
   SwingResult Previous;
};

class CSwingHistory
{
public:

   SwingPair GetRecentHighs(
      ENUM_TIMEFRAMES tf,
      int lookback=300,
      int strength=3)
   {
      SwingPair result;

      result.Latest.Found=false;
      result.Previous.Found=false;

      int found=0;

      for(int i=strength;i<lookback;i++)
      {
         bool isSwing=true;

         double center=iHigh(_Symbol,tf,i);

         for(int j=1;j<=strength;j++)
         {
            if(iHigh(_Symbol,tf,i-j)>=center)
               isSwing=false;

            if(iHigh(_Symbol,tf,i+j)>=center)
               isSwing=false;
         }

         if(isSwing)
         {
            if(found==0)
            {
               result.Latest.Found=true;
               result.Latest.Price=center;
               result.Latest.Shift=i;
               found++;
            }
            else if(found==1)
            {
               result.Previous.Found=true;
               result.Previous.Price=center;
               result.Previous.Shift=i;
               break;
            }
         }
      }

      return result;
   }

   SwingPair GetRecentLows(
      ENUM_TIMEFRAMES tf,
      int lookback=300,
      int strength=3)
   {
      SwingPair result;

      result.Latest.Found=false;
      result.Previous.Found=false;

      int found=0;

      for(int i=strength;i<lookback;i++)
      {
         bool isSwing=true;

         double center=iLow(_Symbol,tf,i);

         for(int j=1;j<=strength;j++)
         {
            if(iLow(_Symbol,tf,i-j)<=center)
               isSwing=false;

            if(iLow(_Symbol,tf,i+j)<=center)
               isSwing=false;
         }

         if(isSwing)
         {
            if(found==0)
            {
               result.Latest.Found=true;
               result.Latest.Price=center;
               result.Latest.Shift=i;
               found++;
            }
            else if(found==1)
            {
               result.Previous.Found=true;
               result.Previous.Price=center;
               result.Previous.Shift=i;
               break;
            }
         }
      }

      return result;
   }
};

#endif
