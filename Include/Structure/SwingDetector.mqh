#ifndef __SWING_DETECTOR_MQH__
#define __SWING_DETECTOR_MQH__

struct SwingResult
{
   bool Found;
   int Shift;
   double Price;
};

class CSwingDetector
{
public:

   SwingResult FindSwingHigh(ENUM_TIMEFRAMES tf,int lookback=100,int strength=3)
   {
      SwingResult result;
      result.Found=false;
      result.Shift=-1;
      result.Price=0;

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
            result.Found=true;
            result.Shift=i;
            result.Price=center;
            return result;
         }
      }

      return result;
   }

   SwingResult FindSwingLow(ENUM_TIMEFRAMES tf,int lookback=100,int strength=3)
   {
      SwingResult result;
      result.Found=false;
      result.Shift=-1;
      result.Price=0;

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
            result.Found=true;
            result.Shift=i;
            result.Price=center;
            return result;
         }
      }

      return result;
   }
};

#endif
