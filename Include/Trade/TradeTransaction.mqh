#ifndef __ALKIDO_TRADE_TRANSACTION_MQH__
#define __ALKIDO_TRADE_TRANSACTION_MQH__

/*
   ALKIDOExpertAI
   Phase 24 - Trade Transaction Engine

   Responsibilities:
   - Observe MT5 trade transactions.
   - Detect completed exit deals.
   - Calculate realized trade result.
   - Update the central Risk Manager.
   - Prevent duplicate processing.

   IMPORTANT:
   This module DOES NOT place, modify, or close orders.
*/

class CTradeTransaction
{
private:

   ulong m_processedDeals[256];
   int  m_processedCount;

   bool IsProcessed(ulong deal)
   {
      if(deal==0)
         return true;

      for(int i=0;i<m_processedCount;i++)
      {
         if(m_processedDeals[i]==deal)
            return true;
      }

      return false;
   }

   void MarkProcessed(ulong deal)
   {
      if(deal==0)
         return;

      if(IsProcessed(deal))
         return;

      /*
         Keep a bounded in-memory history.
         This prevents duplicate processing while
         keeping memory usage negligible.
      */

      if(m_processedCount<256)
      {
         m_processedDeals[m_processedCount]=deal;
         m_processedCount++;
         return;
      }

      /*
         FIFO rotation when the buffer is full.
      */

      for(int i=1;i<256;i++)
         m_processedDeals[i-1]=m_processedDeals[i];

      m_processedDeals[255]=deal;
   }

public:

   CTradeTransaction()
   {
      m_processedCount=0;

      for(int i=0;i<256;i++)
         m_processedDeals[i]=0;
   }

   void Reset()
   {
      m_processedCount=0;

      for(int i=0;i<256;i++)
         m_processedDeals[i]=0;
   }

   void Process(
      const MqlTradeTransaction &trans,
      const MqlTradeRequest &request,
      const MqlTradeResult &result,
      CRiskManager &riskManager,
      CTradeIdentity &identity)
   {
      /*
         We only care about actual DEAL additions.
      */

      if(trans.type!=TRADE_TRANSACTION_DEAL_ADD)
         return;

      ulong deal=trans.deal;

      if(deal==0)
         return;

      /*
         Prevent duplicate processing.
      */

      if(IsProcessed(deal))
         return;

      /*
         Make sure the deal exists in history.
      */

      if(!HistoryDealSelect(deal))
         return;

      string symbol=
         HistoryDealGetString(
            deal,
            DEAL_SYMBOL
         );

      /*
         Only process the symbol on which this EA
         is currently attached.

         This prevents unrelated account trades
         from affecting ALKIDOExpertAI's risk state.
      */

      if(!identity.IsOurDeal(deal))
         return;

      ENUM_DEAL_ENTRY entry=
         (ENUM_DEAL_ENTRY)
         HistoryDealGetInteger(
            deal,
            DEAL_ENTRY
         );

      /*
         We are interested in realized exits.

         IN  = opening deal
         OUT = closing deal
         INOUT = reversal in netting accounts
         OUT_BY = close by
      */

      bool isExit=
         (
            entry==DEAL_ENTRY_OUT ||
            entry==DEAL_ENTRY_OUT_BY ||
            entry==DEAL_ENTRY_INOUT
         );

      if(!isExit)
         return;

      /*
         Calculate the actual realized result.

         Profit + swap + commission gives us the
         economic result of the deal.
      */

      double profit=
         HistoryDealGetDouble(
            deal,
            DEAL_PROFIT
         );

      double swap=
         HistoryDealGetDouble(
            deal,
            DEAL_SWAP
         );

      double commission=
         HistoryDealGetDouble(
            deal,
            DEAL_COMMISSION
         );

      double netResult=
         profit+
         swap+
         commission;

      MarkProcessed(deal);

      /*
         Update the central risk manager.
      */

      riskManager.RegisterTradeResult(
         netResult
      );

      /*
         Logging.
      */

      if(netResult>0.0)
      {
         LogInfo(
            "Trade transaction: WIN | Deal="
            + IntegerToString((long)deal)
            + " | Net="
            + DoubleToString(netResult,2)
            + " | ConsecutiveLosses="
            + IntegerToString(
               riskManager.ConsecutiveLosses()
            )
         );
      }
      else if(netResult<0.0)
      {
         LogInfo(
            "Trade transaction: LOSS | Deal="
            + IntegerToString((long)deal)
            + " | Net="
            + DoubleToString(netResult,2)
            + " | ConsecutiveLosses="
            + IntegerToString(
               riskManager.ConsecutiveLosses()
            )
         );
      }
      else
      {
         LogInfo(
            "Trade transaction: BREAKEVEN | Deal="
            + IntegerToString((long)deal)
         );
      }
   }
};

#endif
