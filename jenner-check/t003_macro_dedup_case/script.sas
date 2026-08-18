/* Caller for Macros/dedup_case.sas from isyingshen/CDC-NCIRD.
   The macro sorts NNAD-style case records by a derived match key
   (favoring HL7 records over NETSS duplicates, newer over older) and
   keeps one row per key. Note the macro references &&formout (a double
   ampersand) for its output dataset -- that means the "formout" argument
   must itself be a macro-variable name that already resolves to the real
   output dataset name. This bundle preserves that indirection exactly as
   written and supplies it via %let, rather than "fixing" it. */

/*************************************************************************************************/
/* Description: Deduplicate case and remove none case.  Part of                                  */
/*              Covid19_CovidMMG_Notification_Feedback_Report                                    */
/*                                                                                               */
/* Created by:  NNNNNNNNNN    mm/dd/yyyy                                                         */
/* Modified by: NNNNNNNNNN    mm/dd/yyyy                                                         */
/*************************************************************************************************/
%macro dedup_case(formin,formout);
/* DEDUPLICATION AND DATA CLEANING FOR NNAD STAGE4 DATA*/
data formin_11065 error_nokey;
   set &formin;
   if (source_system in (5,15)) then
      firstkey=cats(report_jurisdiction,compress(local_record_id)); /* For HL7 records, look at local_record_id */
   else if ((source_system=1) and (WSYSTEM=5)) then
      firstkey=cats(report_jurisdiction,compress(n_expandedcaseid)); /* For NETSS records created from MVPS, look at n_expandedcaseid */
   else if ((source_system=1) and (WSYSTEM NE 5)) then
      firstkey=cats(report_jurisdiction,compress(local_record_id),site,mmwr_year); /* For other NETSS records, look at local_record_id (CASEID), site, mmwr_year */

   output formin_11065;

   if (firstkey = '') then
      output error_nokey;
run;
proc sort tagsort data=formin_11065;
   by firstkey descending source_system descending n_cdcdate; /* Prefer HL7 record over NETSS duplicate, newer NETSS record over older */
run;

/* Duplicates by match of local_record_id/n_expandedcaseid are removed */
data &&formout formin_remove;
   set formin_11065;
   by firstkey;

   if ((first.firstkey) and (result_status NE 'X') and (case_status NE 'PHC178')) then
      output &&formout;
   else
      output formin_remove;
run;
%mend dedup_case;

/* Mock raw case extract: mixes HL7 (source_system=5) and NETSS
   (source_system=1) records, some sharing the same local_record_id to
   exercise the dedup/prefer-HL7 logic. */
data raw_cases;
   length report_jurisdiction $2 local_record_id $10 n_expandedcaseid $10
          site $2 result_status $1 case_status $10;
   input report_jurisdiction $ local_record_id $ n_expandedcaseid $
         source_system wsystem site $ mmwr_year n_cdcdate :yymmdd10.
         result_status $ case_status $;
   format n_cdcdate yymmdd10.;
   datalines;
GA REC0001 EXP0001 5 1 GA 2023 2023-04-01 . OK
GA REC0001 EXP0001 1 1 GA 2023 2023-03-15 . OK
NC REC0002 EXP0002 1 5 NC 2023 2023-05-01 . OK
NC REC0002 EXP0002 1 5 NC 2023 2023-05-10 . OK
TX REC0003 EXP0003 1 9 TX 2023 2023-06-01 . OK
TX REC0004 EXP0004 5 1 TX 2023 2023-07-01 X OK
FL REC0005 EXP0005 1 1 FL 2023 2023-08-01 . PHC178
;
run;

/* dedup_case references &&formout: "formout" must resolve to a macro
   variable that already names the real output dataset. */
%let clean_cases = clean_cases;
%dedup_case(raw_cases, clean_cases);

proc print data=clean_cases noobs;
   title "clean_cases after dedup_case(raw_cases, clean_cases)";
run;
