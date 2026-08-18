/* Adapted from Test-Message-Validation/Remove_content_after_equal_sign COVID v2.sas
   in isyingshen/CDC-NCIRD.
   Original PROC IMPORTs a jurisdiction's Test Message Review workbook from a
   \\cdc.gov UNC path and PROC EXPORTs the cleaned workbook back to xlsx. The
   substance of the script -- trimming each Test_Record_* value to whatever
   precedes a literal "=" or "^" (and handling the semicolon-joined two-part
   fields) -- is preserved verbatim below. The xlsx import/export is swapped
   for an inline mock dataset shaped like the "NCIRD Review" sheet, and the
   export is swapped for a PROC PRINT so the transform's result is visible
   without a filesystem/Excel dependency. */

/*Updated on 2021-10-1 added "^"*/

/* Mock of the "NCIRD Review" sheet PROC IMPORT would have produced --
   Test_Record_1/4/5 as free text, sometimes carrying "=" or "^" suffixes,
   sometimes semicolon-joined two-part values, just like real test-message
   review rows. */
data testMsgRev;
   length Test_Record_1 Test_Record_4 Test_Record_5 $60;
   input @1 Test_Record_1 $30. @31 Test_Record_4 $30. @61 Test_Record_5 $30.;
   datalines;
PID-3=112233^^^SS             PID-5=DOE^JANE                PID-8=F
PID-3^445566;PID-3^998877     PID-5=SMITH^JOHN              PID-8^M
PID-3=778899                  PID-5^BROWN^PAT               PID-8=U
;
run;

/*Define the sign = or ^*/
%let sign==^;

data testMsgRev1;
	set testMsgRev;
	if countc(Test_Record_1,";")=0 then
		Test_Record_1_2=scan(Test_Record_1,1,"&sign");
	else
	Test_Record_1_2=cats(scan(scan(Test_Record_1,1,";"),1,"&sign"),";",scan(scan(Test_Record_1,2,";"),1,"&sign"));

	if countc(Test_Record_4,";")=0 then
		Test_Record_4_2=scan(Test_Record_4,1,"&sign");
	else
	Test_Record_4_2=cats(scan(scan(Test_Record_4,1,";"),1,"&sign"),";",scan(scan(Test_Record_4,2,";"),1,"&sign"));

	if countc(Test_Record_5,";")=0 then
		Test_Record_5_2=scan(Test_Record_5,1,"&sign");
	else
	Test_Record_5_2=cats(scan(scan(Test_Record_5,1,";"),1,"&sign"),";",scan(scan(Test_Record_5,2,";"),1,"&sign"));

	drop Test_Record_1;
	rename Test_Record_1_2 =Test_Record_1;
	drop Test_Record_4;
	rename Test_Record_4_2 =Test_Record_4;
	drop Test_Record_5;
	rename Test_Record_5_2 =Test_Record_5;

run;

proc print data=testMsgRev1 noobs;
   var Test_Record_1 Test_Record_4 Test_Record_5;
   title "testMsgRev1 after stripping content after = or ^";
run;
