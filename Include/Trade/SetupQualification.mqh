#ifndef __SETUP_QUALIFICATION_MQH__
#define __SETUP_QUALIFICATION_MQH__

struct SetupQualificationResult
{
   bool Qualified;
   string Reason;

   bool HTFAligned;
   bool SweepFound;
   bool FVGFound;
   bool OrderBlockFound;
};

class CSetupQualification
{
public:

   SetupQualificationResult Evaluate(
      const ConfluenceResult &confluence)
   {
      SetupQualificationResult result;

      result.Qualified=confluence.Valid;
      result.Reason=confluence.Reason;

      result.HTFAligned=
         confluence.HTFAligned;

      result.SweepFound=
         confluence.SweepFound;

      result.FVGFound=
         confluence.FVGFound;

      result.OrderBlockFound=
         confluence.OrderBlockFound;

      return result;
   }
};

#endif
