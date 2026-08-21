#ifndef __MARKET_STRUCTURE_MQH__
#define __MARKET_STRUCTURE_MQH__

#include "../Core/Types.mqh"

enum SwingType
{
   SWING_HIGH,
   SWING_LOW
};

struct SwingPoint
{
   datetime Time;
   double Price;
   SwingType Type;
};

class CMarketStructure
{
public:

   bool IsHigherHigh(double current,double previous)
   {
      return current > previous;
   }

   bool IsHigherLow(double current,double previous)
   {
      return current > previous;
   }

   bool IsLowerHigh(double current,double previous)
   {
      return current < previous;
   }

   bool IsLowerLow(double current,double previous)
   {
      return current < previous;
   }
};

#endif
