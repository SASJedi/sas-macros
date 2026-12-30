/***************************************************************************
  fileexist.sas
  Purpose: Return 1 if an external file exists, 0 if not.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: none
  Help: %fileexist(?)
 ***************************************************************************/
%macro fileexist(fname);
   %let type=NOTE;
   %if %superq(fname)=? %then %goto syntax;
   %if %superq(fname)= %then
      %do;
         0
         %let type=ERROR;
         %PUT &TYPE:  *&SYSMACRONAME *********************************************;
         %PUT &TYPE-  You must specify a file name.;
         %PUT;

   %syntax:
         %PUT &TYPE: &SYSMACRONAME macro help:;
         %PUT &TYPE-;
         %PUT &TYPE-  Returns 1 if the external file exists, 0 if not;
         %PUT &TYPE-;
         %PUT &TYPE-  SYNTAX: %NRSTR(%%)&SYSMACRONAME(fname);
         %PUT &TYPE-     fname=fully qualified file name;
         %PUT;
         %PUT &TYPE-  Example:;
         %PUT &TYPE-  %NRSTR(%%)&SYSMACRONAME(/home/myid/myfile.csv);
         %PUT;
         %PUT &TYPE-  *************************************************************;

         %RETURN;
      %end;
   %sysfunc(fileexist(%superq(fname)))
%mend fileexist;