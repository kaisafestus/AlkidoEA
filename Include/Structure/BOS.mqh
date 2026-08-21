#ifndef __BOS_MQH__
#define __BOS_MQH__

class CBOS
{
public:

   bool BullishBreak(double currentHigh,double previousHigh)
   {
      return currentHigh > previousHigh;
   }

   bool BearishBreak(double currentLow,double previousLow)
   {
      return currentLow < previousLow;
   }
};

#endif
