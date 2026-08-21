#ifndef __EQUAL_HIGHS_LOWS_MQH__
#define __EQUAL_HIGHS_LOWS_MQH__

struct EqualLevel
{
   bool Found;
   double Price;
   int FirstShift;
   int SecondShift;
};

class CEqualHighsLows
{
private:

   double TolerancePoints()
   {
      return 10.0 * _Point;
   }

public:

   EqualLevel FindEqualHighs(
      ENUM_TIMEFRAMES tf,
      int lookback=100)
   {
      EqualLevel result;

      result.Found=false;
      result.Price=0;
      result.FirstShift=-1;
      result.SecondShift=-1;

      double tolerance=TolerancePoints();

      for(int i=2;i<lookback;i++)
      {
         double first=iHigh(_Symbol,tf,i);

         for(int j=i+1;j<lookback;j++)
         {
            double second=iHigh(_Symbol,tf,j);

            if(MathAbs(first-second)<=tolerance)
            {
               result.Found=true;
               result.Price=(first+second)/2.0;
               result.FirstShift=i;
               result.SecondShift=j;

               return result;
            }
         }
      }

      return result;
   }

   EqualLevel FindEqualLows(
      ENUM_TIMEFRAMES tf,
      int lookback=100)
   {
      EqualLevel result;

      result.Found=false;
      result.Price=0;
      result.FirstShift=-1;
      result.SecondShift=-1;

      double tolerance=TolerancePoints();

      for(int i=2;i<lookback;i++)
      {
         double first=iLow(_Symbol,tf,i);

         for(int j=i+1;j<lookback;j++)
         {
            double second=iLow(_Symbol,tf,j);

            if(MathAbs(first-second)<=tolerance)
            {
               result.Found=true;
               result.Price=(first+second)/2.0;
               result.FirstShift=i;
               result.SecondShift=j;

               return result;
            }
         }
      }

      return result;
   }
};

#endif
