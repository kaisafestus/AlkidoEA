#ifndef __STRUCTURE_BREAK_MQH__
#define __STRUCTURE_BREAK_MQH__

class CStructureBreak
{
public:

   bool BullishBOS(double closePrice,double swingHigh)
   {
      return closePrice > swingHigh;
   }

   bool BearishBOS(double closePrice,double swingLow)
   {
      return closePrice < swingLow;
   }
};

#endif
