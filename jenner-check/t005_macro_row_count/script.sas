/* Adapted from Data-Quality-Check-SAS/Production Row Count.sas in
   isyingshen/CDC-NCIRD. The original row_count macro counts condition
   "11065" (COVID-19) rows in each of dozens of NNAD OLEDB views on a
   \\cdc.gov SQL Server. The macro body -- a PROC SQL count filtered on
   condition -- is copied unmodified below, including its %mend name typo
   (row_rount vs row_count) exactly as the author wrote it. The OLEDB
   libname is swapped for a small local mock table shaped like one NNAD
   view, and two representative %row_count calls stand in for the long
   list of per-view calls in the original. */

/*row counts*/

title justify=l"COVID Table Row Count (mock local data)";

/*macro to count the rows*/
%macro row_count(name_table);
proc sql;
   select count(*) as ct_&name_table
   from work.&name_table
   where condition = "11065";
quit;
%mend row_rount;

/* Mock stand-ins for two NNAD views the original script counts:
   COVID19_NNDSSCasesT1_vw and Stage4_11065_vw. */
data COVID19_NNDSSCasesT1_vw;
   length condition $5 caseid $8;
   input condition $ caseid $;
   datalines;
11065 C00001
11065 C00002
11065 C00003
10150 C00004
11065 C00005
;
run;

data Stage4_11065_vw;
   length condition $5 caseid $8;
   input condition $ caseid $;
   datalines;
11065 C10001
11065 C10002
10590 C10003
;
run;

%row_count(COVID19_NNDSSCasesT1_vw);
%row_count(Stage4_11065_vw);
