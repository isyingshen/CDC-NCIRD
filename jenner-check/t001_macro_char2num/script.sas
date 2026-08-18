/* Caller for Macros/char2num.sas from isyingshen/CDC-NCIRD.
   The macro itself is copied unmodified below; this bundle adds a small
   mock dataset and a call so the macro's logic runs standalone. */

/*************************************************************************************************/
/* Description: change format from character to number.  Part of                                 */
/*              Covid19_CovidMMG_Notification_Feedback_Report                                    */
/*                                                                                               */
/* Created by:  NNNNNNNNNN    mm/dd/yyyy                                                         */
/* Modified by: NNNNNNNNNN    mm/dd/yyyy                                                         */
/*************************************************************************************************/
%macro char2num(formn,charclm);
data &formn;
   set &formn;
   temp_column = input (&charclm, 2.);
   attrib temp_column format= 2. informat=2.;
   drop &charclm;
   rename temp_column=&charclm;
run;
%mend char2num;

/* Mock case-report style dataset: an age field stored as 2-char text,
   the shape char2num is built to convert. */
data case_extract;
   length caseid $8 age_char $2;
   input caseid $ age_char $;
   datalines;
C00001 34
C00002 07
C00003 62
C00004 45
C00005 19
C00006 88
C00007 51
C00008 23
;
run;

%char2num(case_extract, age_char);

proc print data=case_extract noobs;
   title "case_extract after char2num(age_char)";
run;
