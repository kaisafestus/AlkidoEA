#ifndef __PREMIUM_DISCOUNT_MQH__
#define __PREMIUM_DISCOUNT_MQH__

enum DealingZone
{
   ZONE_EQUILIBRIUM,
   ZONE_PREMIUM,
   ZONE_DISCOUNT
};

struct DealingRange
{
   bool Valid;

   double High;
   double Low;
   double Equilibrium;

   double CurrentPrice;

   DealingZone Zone;
};

class CPremiumDiscount
{
public:

   DealingRange Calculate(
      double rangeHigh,
      double rangeLow)
   {
      DealingRange result;

      result.Valid=false;
      result.High=rangeHigh;
      result.Low=rangeLow;
      result.Equilibrium=0;
      result.CurrentPrice=0;
      result.Zone=ZONE_EQUILIBRIUM;

      if(rangeHigh<=rangeLow)
         return result;

      result.Equilibrium=
         rangeLow+
         ((rangeHigh-rangeLow)/2.0);

      result.CurrentPrice=
         iClose(_Symbol,PERIOD_CURRENT,1);

      if(result.CurrentPrice<result.Equilibrium)
         result.Zone=ZONE_DISCOUNT;
      else if(result.CurrentPrice>result.Equilibrium)
         result.Zone=ZONE_PREMIUM;
      else
         result.Zone=ZONE_EQUILIBRIUM;

      result.Valid=true;

      return result;
   }
};

#endif
