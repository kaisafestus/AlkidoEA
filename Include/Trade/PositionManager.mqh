#ifndef __ALKIDO_POSITION_MANAGER_MQH__
#define __ALKIDO_POSITION_MANAGER_MQH__

#include <Trade/Trade.mqh>
#include "../Core/Types.mqh"
#include "../Core/Logger.mqh"

/*
   ============================================================
   ACTIVE POSITION LIFECYCLE & RISK MANAGEMENT
   ============================================================
   Responsibilities:
   - Monitors active market positions in real-time.
   - Automatically shifts Stop Loss to Break-Even once profit reaches target RR.
   - Prevents duplicate position stacking per symbol.
*/

class CPositionManager
{
private:
   CTrade m_trade;

   bool IsOurMagic(long magic, long baseMagic)
   {
      return (magic == baseMagic || 
              magic == (baseMagic + 100) || 
              magic == (baseMagic + 200) || 
              magic == (baseMagic + 300));
   }

public:
   CPositionManager() {}

   int CountOpenPositions(long baseMagic)
   {
      int count = 0;
      for (int i = PositionsTotal() - 1; i >= 0; i--)
      {
         ulong ticket = PositionGetTicket(i);
         if (ticket > 0 && PositionSelectByTicket(ticket))
         {
            string posSymbol = PositionGetString(POSITION_SYMBOL);
            long   posMagic  = PositionGetInteger(POSITION_MAGIC);

            if (posSymbol == _Symbol && IsOurMagic(posMagic, baseMagic))
               count++;
         }
      }
      return count;
   }

   void ManageBreakEven(long baseMagic, double breakEvenRRTrigger, int slippagePoints=10)
   {
      m_trade.SetDeviationInPoints(slippagePoints);

      double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
      if (point <= 0.0)
         point = 0.00001;

      for (int i = PositionsTotal() - 1; i >= 0; i--)
      {
         ulong ticket = PositionGetTicket(i);
         if (ticket == 0 || !PositionSelectByTicket(ticket))
            continue;

         string posSymbol = PositionGetString(POSITION_SYMBOL);
         long   posMagic  = PositionGetInteger(POSITION_MAGIC);

         if (posSymbol != _Symbol || !IsOurMagic(posMagic, baseMagic))
            continue;

         ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
         double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
         double currentSL = PositionGetDouble(POSITION_SL);
         double currentTP = PositionGetDouble(POSITION_TP);
         double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);

         // 1. BUY POSITION BREAK-EVEN
         if (posType == POSITION_TYPE_BUY)
         {
            if (currentSL >= openPrice) // Already at or above break-even
               continue;

            double initialRisk = openPrice - currentSL;
            if (initialRisk <= 0.0)
               continue;

            double profitDistance = currentPrice - openPrice;
            double currentRR = profitDistance / initialRisk;

            if (currentRR >= breakEvenRRTrigger)
            {
               double newSL = NormalizeDouble(openPrice + (point * 2.0), _Digits);
               if (m_trade.PositionModify(ticket, newSL, currentTP))
               {
                  LogInfo("Break-Even Activated for BUY #" + IntegerToString(ticket) + 
                          " | Moved SL to " + DoubleToString(newSL, _Digits) + 
                          " (Reached " + DoubleToString(currentRR, 2) + " RR)");
               }
            }
         }

         // 2. SELL POSITION BREAK-EVEN
         else if (posType == POSITION_TYPE_SELL)
         {
            if (currentSL > 0.0 && currentSL <= openPrice) // Already at or below break-even
               continue;

            double initialRisk = currentSL - openPrice;
            if (initialRisk <= 0.0)
               continue;

            double profitDistance = openPrice - currentPrice;
            double currentRR = profitDistance / initialRisk;

            if (currentRR >= breakEvenRRTrigger)
            {
               double newSL = NormalizeDouble(openPrice - (point * 2.0), _Digits);
               if (m_trade.PositionModify(ticket, newSL, currentTP))
               {
                  LogInfo("Break-Even Activated for SELL #" + IntegerToString(ticket) + 
                          " | Moved SL to " + DoubleToString(newSL, _Digits) + 
                          " (Reached " + DoubleToString(currentRR, 2) + " RR)");
               }
            }
         }
      }
   }
};

#endif
