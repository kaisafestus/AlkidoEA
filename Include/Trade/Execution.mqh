#ifndef __ALKIDO_EXECUTION_MQH__
#define __ALKIDO_EXECUTION_MQH__

#include <Trade/Trade.mqh>

struct ExecutionResult
{
   bool Success;
   ulong OrderTicket;
   ulong DealTicket;

   double Price;
   double Volume;
   double StopLoss;
   double TakeProfit;

   int Retcode;

   string Reason;
};

class CExecution
{
private:

   CTrade m_trade;

   long m_magicNumber;

   int m_deviationPoints;

   bool m_executionEnabled;

   double m_maxSpreadPoints;

   void ResetResult(
      ExecutionResult &result)
   {
      result.Success=false;

      result.OrderTicket=0;
      result.DealTicket=0;

      result.Price=0.0;
      result.Volume=0.0;
      result.StopLoss=0.0;
      result.TakeProfit=0.0;

      result.Retcode=0;
      result.Reason="";
   }

   bool IsValidVolume(double volume)
   {
      double minVolume=
         SymbolInfoDouble(
            _Symbol,
            SYMBOL_VOLUME_MIN
         );

      double maxVolume=
         SymbolInfoDouble(
            _Symbol,
            SYMBOL_VOLUME_MAX
         );

      double step=
         SymbolInfoDouble(
            _Symbol,
            SYMBOL_VOLUME_STEP
         );

      if(
         volume<=0.0 ||
         minVolume<=0.0 ||
         maxVolume<=0.0 ||
         step<=0.0
      )
         return false;

      if(volume<minVolume)
         return false;

      if(volume>maxVolume)
         return false;

      double steps=
         volume/step;

      double rounded=
         MathRound(steps);

      return(
         MathAbs(steps-rounded)<0.000001
      );
   }

   bool IsValidStops(
      ENUM_ORDER_TYPE orderType,
      double entry,
      double stopLoss,
      double takeProfit)
   {
      if(
         entry<=0.0 ||
         stopLoss<=0.0 ||
         takeProfit<=0.0
      )
         return false;

      if(orderType==ORDER_TYPE_BUY)
      {
         if(stopLoss>=entry)
            return false;

         if(takeProfit<=entry)
            return false;
      }
      else if(orderType==ORDER_TYPE_SELL)
      {
         if(stopLoss<=entry)
            return false;

         if(takeProfit>=entry)
            return false;
      }
      else
      {
         return false;
      }

      return true;
   }

   bool CheckStopLevel(
      ENUM_ORDER_TYPE orderType,
      double entry,
      double stopLoss,
      double takeProfit)
   {
      long stopsLevel=
         SymbolInfoInteger(
            _Symbol,
            SYMBOL_TRADE_STOPS_LEVEL
         );

      double point=
         SymbolInfoDouble(
            _Symbol,
            SYMBOL_POINT
         );

      if(point<=0.0)
         return false;

      double minimumDistance=
         stopsLevel*point;

      if(minimumDistance<=0.0)
         return true;

      if(orderType==ORDER_TYPE_BUY)
      {
         if(
            entry-stopLoss<
            minimumDistance
         )
            return false;

         if(
            takeProfit-entry<
            minimumDistance
         )
            return false;
      }
      else
      {
         if(
            stopLoss-entry<
            minimumDistance
         )
            return false;

         if(
            entry-takeProfit<
            minimumDistance
         )
            return false;
      }

      return true;
   }

   bool CheckSpread()
   {
      if(m_maxSpreadPoints<=0.0)
         return true;

      MqlTick tick;

      if(!SymbolInfoTick(_Symbol,tick))
         return false;

      double point=
         SymbolInfoDouble(
            _Symbol,
            SYMBOL_POINT
         );

      if(point<=0.0)
         return false;

      double spread=
         (tick.ask-tick.bid)/point;

      return(
         spread<=m_maxSpreadPoints
      );
   }

   bool HasOurPosition()
   {
      for(int i=PositionsTotal()-1;i>=0;i--)
      {
         ulong ticket=
            PositionGetTicket(i);

         if(ticket==0)
            continue;

         if(!PositionSelectByTicket(ticket))
            continue;

         string symbol=
            PositionGetString(
               POSITION_SYMBOL
            );

         long magic=
            PositionGetInteger(
               POSITION_MAGIC
            );

         bool isFamily = (magic == m_magicNumber || 
                          (magic >= 26081800 && magic <= 26081999) ||
                          (m_magicNumber > 0 && MathAbs(magic - m_magicNumber) <= 500));

         if(
            symbol==_Symbol &&
            isFamily
         )
         {
            return true;
         }
      }

      return false;
   }

public:

   CExecution()
   {
      m_magicNumber=26081801;

      m_deviationPoints=20;

      /*
         HARD SAFETY:
         Execution is disabled by default.
      */

      m_executionEnabled=false;

      /*
         30 points is only a protective default.
         Final spread policy will be configured
         per symbol/session later.
      */

      m_maxSpreadPoints=30.0;

      m_trade.SetExpertMagicNumber(
         m_magicNumber
      );

      m_trade.SetDeviationInPoints(
         m_deviationPoints
      );
   }

   void Configure(
      long magicNumber,
      int deviationPoints=20,
      double maxSpreadPoints=30.0,
      bool enableExecution=false)
   {
      if(magicNumber>0)
         m_magicNumber=magicNumber;

      if(deviationPoints>=0)
         m_deviationPoints=deviationPoints;

      if(maxSpreadPoints>0.0)
         m_maxSpreadPoints=maxSpreadPoints;

      m_executionEnabled=
         enableExecution;

      m_trade.SetExpertMagicNumber(
         m_magicNumber
      );

      m_trade.SetDeviationInPoints(
         m_deviationPoints
      );
   }

   void EnableExecution(bool enabled)
   {
      m_executionEnabled=enabled;
   }

   void SetMagicNumber(long magic)
   {
      if(magic>0)
      {
         m_magicNumber=magic;
         m_trade.SetExpertMagicNumber(m_magicNumber);
      }
   }

   void SetMaxSpread(double maxSpread)
   {
      if(maxSpread>0.0)
         m_maxSpreadPoints=maxSpread;
   }

   void SetDeviationInPoints(int deviation)
   {
      if(deviation>=0)
      {
         m_deviationPoints=deviation;
         m_trade.SetDeviationInPoints(m_deviationPoints);
      }
   }

   bool ExecutionEnabled()
   {
      return m_executionEnabled;
   }

   long MagicNumber()
   {
      return m_magicNumber;
   }

   bool CanExecute(
      ENUM_ORDER_TYPE orderType,
      double volume,
      double stopLoss,
      double takeProfit,
      string &reason)
   {
      reason="";

      if(!m_executionEnabled)
      {
         reason=
            "Execution disabled by safety switch";

         return false;
      }

      if(!TerminalInfoInteger(
            TERMINAL_TRADE_ALLOWED))
      {
         reason=
            "Terminal trading is disabled";

         return false;
      }

      if(!MQLInfoInteger(
            MQL_TRADE_ALLOWED))
      {
         reason=
            "EA trading permission disabled";

         return false;
      }

      if(!SymbolInfoInteger(
            _Symbol,
            SYMBOL_TRADE_MODE))
      {
         reason=
            "Symbol trading mode unavailable";

         return false;
      }

      if(HasOurPosition())
      {
         reason=
            "Existing ALKIDO position detected";

         return false;
      }

      if(!IsValidVolume(volume))
      {
         reason=
            "Invalid broker volume";

         return false;
      }

      MqlTick tick;

      if(!SymbolInfoTick(_Symbol,tick))
      {
         reason=
            "Unable to obtain market tick";

         return false;
      }

      double entry=
         (
            orderType==ORDER_TYPE_BUY
            ?
            tick.ask
            :
            tick.bid
         );

      if(!IsValidStops(
         orderType,
         entry,
         stopLoss,
         takeProfit))
      {
         reason=
            "Invalid stop loss or take profit";

         return false;
      }

      if(!CheckStopLevel(
         orderType,
         entry,
         stopLoss,
         takeProfit))
      {
         reason=
            "Broker minimum stop distance violated";

         return false;
      }

      if(!CheckSpread())
      {
         reason=
            "Spread protection rejected trade";

         return false;
      }

      return true;
   }

   ExecutionResult Buy(
      double volume,
      double stopLoss,
      double takeProfit,
      string comment="ALKIDOExpertAI BUY")
   {
      ExecutionResult result;

      ResetResult(result);

      string reason;

      if(!CanExecute(
         ORDER_TYPE_BUY,
         volume,
         stopLoss,
         takeProfit,
         reason))
      {
         result.Reason=reason;

         LogInfo(
            "BUY execution rejected: "
            + reason
         );

         return result;
      }

      bool sent=
         m_trade.Buy(
            volume,
            _Symbol,
            0.0,
            stopLoss,
            takeProfit,
            comment
         );

      result.Retcode=
         (int)m_trade.ResultRetcode();

      result.OrderTicket=
         m_trade.ResultOrder();

      result.DealTicket=
         m_trade.ResultDeal();

      result.Price=
         m_trade.ResultPrice();

      result.Volume=
         volume;

      result.StopLoss=
         stopLoss;

      result.TakeProfit=
         takeProfit;

      result.Success=sent;

      result.Reason=
         m_trade.ResultRetcodeDescription();

      if(sent)
      {
         LogInfo(
            "BUY order executed | Ticket="
            + IntegerToString(
               (long)result.OrderTicket
            )
            + " | Volume="
            + DoubleToString(volume,2)
         );
      }
      else
      {
         LogInfo(
            "BUY order failed | "
            + result.Reason
         );
      }

      return result;
   }

   ExecutionResult Sell(
      double volume,
      double stopLoss,
      double takeProfit,
      string comment="ALKIDOExpertAI SELL")
   {
      ExecutionResult result;

      ResetResult(result);

      string reason;

      if(!CanExecute(
         ORDER_TYPE_SELL,
         volume,
         stopLoss,
         takeProfit,
         reason))
      {
         result.Reason=reason;

         LogInfo(
            "SELL execution rejected: "
            + reason
         );

         return result;
      }

      bool sent=
         m_trade.Sell(
            volume,
            _Symbol,
            0.0,
            stopLoss,
            takeProfit,
            comment
         );

      result.Retcode=
         (int)m_trade.ResultRetcode();

      result.OrderTicket=
         m_trade.ResultOrder();

      result.DealTicket=
         m_trade.ResultDeal();

      result.Price=
         m_trade.ResultPrice();

      result.Volume=
         volume;

      result.StopLoss=
         stopLoss;

      result.TakeProfit=
         takeProfit;

      result.Success=sent;

      result.Reason=
         m_trade.ResultRetcodeDescription();

      if(sent)
      {
         LogInfo(
            "SELL order executed | Ticket="
            + IntegerToString(
               (long)result.OrderTicket
            )
            + " | Volume="
            + DoubleToString(volume,2)
         );
      }
      else
      {
         LogInfo(
            "SELL order failed | "
            + result.Reason
         );
      }

      return result;
   }
};

#endif
