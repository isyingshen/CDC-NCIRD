/* Caller for Macros/validate_date.sas from isyingshen/CDC-NCIRD.
   The macro compares the legacy NETSS-stage encoding of a date field
   against the HL7-stage encoding for the same case, classifying each
   pair as both-missing, NETSS-only, HL7-only, unknown, or a value
   disagreement. It reads its column-name pair from var_list and applies
   the comparison to mapping_validation. Both are mocked below with the
   shape the macro expects; the macro body is copied unmodified. */

/*************************************************************************************************/
/* Description: This macro extracts Stage2 and Stage3 Date variables from                        */
/*              master variable list and validate the result                                     */
/*                                                                                               */
/* Created by:  Hannah Fast   10/08/2019                                                         */
/* Modified by: Anu Bhatta    11/13/2019  -Standardized the code.                                */
/*************************************************************************************************/
%macro validate_date;
proc sql noprint;
   select stg2netss, stg3netss
   into :stg2netss1-, :stg3netss1-
   from var_list
   where format_type = 'DATE'
   ;
   %let total = &sqlobs;
quit;

data mapping_validation;
   %do i=1 %to &total;
      length results_&&stg2netss&i.. $20;
   %end;
   set mapping_validation;

   %do i=1 %to &total;
      if (&&stg3netss&i = '#M') then
         results_&&stg2netss&i.. = 'Date_#M';
      else if (&&stg2netss&i in ('99999999','99/99/99')) then
         results_&&stg2netss&i.. = 'Date_Unknown';
      else if (&&stg2netss&i in ('','.',' ./ ./ .','./ ./ .','. /. /. ') and &&stg3netss&i = '') then
         results_&&stg2netss&i.. = 'Date_Both missing';
      else if (&&stg2netss&i not in ('','.','99999999','99/99/99',' ./ ./ .','./ ./ .','. /. /. ')) and
         &&stg3netss&i = '' then
         results_&&stg2netss&i.. = 'Date_NETSS only';
      else if (&&stg2netss&i = ' ' and &&stg3netss&i NE '') then
         results_&&stg2netss&i.. = 'Date_HL7 only';
      else
         results_&&stg2netss&i.. = 'Date_Both values';
   %end;
run;

%mend validate_date;

/* var_list: the mapping table the macro looks up column names from. */
data var_list;
   length format_type $10 stg2netss $20 stg3netss $20;
   input format_type $ stg2netss $ stg3netss $;
   datalines;
DATE netss_onset_dt hl7_onset_dt
;
run;

/* mapping_validation: one row per case, netss_onset_dt character-coded
   the way legacy NETSS extracts dates (including the '99999999' unknown
   sentinel), hl7_onset_dt as the HL7-stage counterpart. */
data mapping_validation;
   length caseid $8 netss_onset_dt $10 hl7_onset_dt $10;
   input caseid $ netss_onset_dt $ hl7_onset_dt $;
   datalines;
C00001 20230401 20230401
C00002 99999999 20230502
C00003 . .
C00004 20230115 .
C00005 . 20230228
C00006 20230601 20230615
;
run;

%validate_date;

proc print data=mapping_validation noobs;
   title "mapping_validation after validate_date";
run;
