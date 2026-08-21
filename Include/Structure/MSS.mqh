#ifndef __MSS_MQH__
#define __MSS_MQH__

class CMSS
{
public:

   bool BullishMSS(double closePrice,double structureLevel)
   {
      return closePrice > structureLevel;
   }

   bool BearishMSS(double closePrice,double structureLevel)
   {
      return closePrice < structureLevel;
   }
};

#endif
