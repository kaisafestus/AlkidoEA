#ifndef __ALKIDO_TRADE_IDENTITY_MQH__
#define __ALKIDO_TRADE_IDENTITY_MQH__

/*
   ALKIDOExpertAI
   Phase 25 - Trade Identity

   Centralizes identification of trades belonging to
   ALKIDOExpertAI.

   A trade is considered an ALKIDO trade when:
      1. Symbol matches the current EA symbol.
      2. Magic number matches the configured EA magic.
*/

class CTradeIdentity
{
private:

   long m_magicNumber;

public:

   CTradeIdentity()
   {
      /*
         Dedicated ALKIDOExpertAI magic number.

         Keep this unique from other EAs.
      */

      m_magicNumber=26081801;
   }

   void Configure(long magicNumber)
   {
      if(magicNumber>0)
         m_magicNumber=magicNumber;
   }

   long MagicNumber()
   {
      return m_magicNumber;
   }

   bool IsOurSymbol(string symbol)
   {
      return(symbol==_Symbol);
   }

   bool IsOurMagic(long magic)
   {
      return(magic==m_magicNumber);
   }

   bool IsOurDeal(ulong deal)
   {
      if(deal==0)
         return false;

      if(!HistoryDealSelect(deal))
         return false;

      string symbol=
         HistoryDealGetString(
            deal,
            DEAL_SYMBOL
         );

      long magic=
         HistoryDealGetInteger(
            deal,
            DEAL_MAGIC
         );

      return(
         IsOurSymbol(symbol) &&
         IsOurMagic(magic)
      );
   }

   bool IsOurPosition(ulong ticket)
   {
      if(ticket==0)
         return false;

      if(!PositionSelectByTicket(ticket))
         return false;

      string symbol=
         PositionGetString(
            POSITION_SYMBOL
         );

      long magic=
         PositionGetInteger(
            POSITION_MAGIC
         );

      return(
         IsOurSymbol(symbol) &&
         IsOurMagic(magic)
      );
   }

   bool IsOurOrder(ulong ticket)
   {
      if(ticket==0)
         return false;

      if(!OrderSelect(ticket))
         return false;

      string symbol=
         OrderGetString(
            ORDER_SYMBOL
         );

      long magic=
         OrderGetInteger(
            ORDER_MAGIC
         );

      return(
         IsOurSymbol(symbol) &&
         IsOurMagic(magic)
      );
   }
};

#endif
