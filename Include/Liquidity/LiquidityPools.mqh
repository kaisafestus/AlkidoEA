#ifndef __LIQUIDITY_POOLS_MQH__
#define __LIQUIDITY_POOLS_MQH__

enum LiquidityType
{
   LIQ_NONE,
   LIQ_PDH,
   LIQ_PDL,
   LIQ_PWH,
   LIQ_PWL,
   LIQ_ASIAN_HIGH,
   LIQ_ASIAN_LOW,
   LIQ_EQUAL_HIGH,
   LIQ_EQUAL_LOW
};

struct LiquidityLevel
{
   bool Valid;
   LiquidityType Type;
   double Price;
   bool Swept;
};

class CLiquidityPools
{
public:

   LiquidityLevel CreateLevel(
      LiquidityType type,
      double price)
   {
      LiquidityLevel level;

      level.Valid=(price>0);
      level.Type=type;
      level.Price=price;
      level.Swept=false;

      return level;
   }
};

#endif
