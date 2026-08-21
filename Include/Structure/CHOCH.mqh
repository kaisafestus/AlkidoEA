#ifndef __CHOCH_MQH__
#define __CHOCH_MQH__

class CCHOCH
{
public:

   bool BullishCHOCH(bool bearishTrend,double newHigh,double previousHigh)
   {
      return bearishTrend && (newHigh > previousHigh);
   }

   bool BearishCHOCH(bool bullishTrend,double newLow,double previousLow)
   {
      return bullishTrend && (newLow < previousLow);
   }
};

#endif
