#ifndef __TREND_STRUCTURE_MQH__
#define __TREND_STRUCTURE_MQH__

#include "SwingDetector.mqh"

enum StructureType
{
   STRUCTURE_UNKNOWN,
   HIGHER_HIGH,
   HIGHER_LOW,
   LOWER_HIGH,
   LOWER_LOW
};

class CTrendStructure
{
public:

   StructureType ClassifyHigh(double currentHigh,double previousHigh)
   {
      if(currentHigh > previousHigh)
         return HIGHER_HIGH;

      if(currentHigh < previousHigh)
         return LOWER_HIGH;

      return STRUCTURE_UNKNOWN;
   }

   StructureType ClassifyLow(double currentLow,double previousLow)
   {
      if(currentLow > previousLow)
         return HIGHER_LOW;

      if(currentLow < previousLow)
         return LOWER_LOW;

      return STRUCTURE_UNKNOWN;
   }

   string ToString(StructureType type)
   {
      switch(type)
      {
         case HIGHER_HIGH: return "HH";
         case HIGHER_LOW:  return "HL";
         case LOWER_HIGH:  return "LH";
         case LOWER_LOW:   return "LL";
      }

      return "UNKNOWN";
   }
};

#endif
