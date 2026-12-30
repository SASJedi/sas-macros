/***************************************************************************
  varnumlist.sas
  Purpose: Return variable names selected by column number.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: none
  Help: %VarNumList(?)
 ***************************************************************************/
%macro VarNumList(dsn,cols);
%LOCAL DSID RC MSGTYPE VARNUM I ThisName NameList;
%LET MSGTYPE=NOTE;
%if %superq(dsn)=? %then %goto Syntax;
%if %SUPERQ(DSN)= %then 
%do;
   %LET MSGTYPE=ERROR;
   %PUT &MSGTYPE: (&SYSMACRONAME) - Data set name required.;
   %PUT &MSGTYPE: (&SYSMACRONAME) - This macro creates a list of variable names you choose by column number.;
   %goto Syntax;
%end;
%let DSN=%qupcase(%superq(dsn));
%if %superq(cols)= %then 
%do;
   %LET MSGTYPE=ERROR;
   %PUT &MSGTYPE: (&SYSMACRONAME) - You must list the column numbers of the variables you want to list.;
   %goto Syntax;
%end;

%let DSID=%sysfunc(open(&dsn));
%if &DSID=0 %then 
%do;
   %LET MSGTYPE=ERROR;
   %PUT &MSGTYPE: (&SYSMACRONAME) - &DSN does not exist.;
   %goto Syntax;
%end;

%do i=1 %to %sysfunc(countw(%superq(cols)));
   %let varnum=%qscan(%superq(cols),&i);
   %let ThisName=%sysfunc(varname(&dsid,&varnum));
   %if %superq(thisname) ne %then %do;
      %let NameList=&Namelist &ThisName;
   %end;
%end;
/* Do the deed */
&NameList
%goto Exit;

%Syntax:
   %PUT;
   %PUT &MSGTYPE: &SYSMACRONAME macro help:;
   %PUT &MSGTYPE- Purpose: Return variable names selected by column number.;
   %PUT &MSGTYPE- Syntax: %NRSTR(%%)&SYSMACRONAME(DSN,cols);
   %PUT &MSGTYPE- DSN  - fully-qualified data set name (LIBREF.DATASET);
   %PUT &MSGTYPE- cols - a list of column numbers separated by spaces.;
   %PUT ;
   %PUT &MSGTYPE- This function uses OPEN to get a DSID for the data set named;
   %PUT;
   %PUT &MSGTYPE- Example: %NRSTR(%%)&SYSMACRONAME(sashelp.cars,1 2 5);
   %PUT &MSGTYPE- Use ? to print this help to the SAS log.;
   %PUT;
   %return;

%Exit:
%if &DSID >0 %then %do;
   %let RC=%sysfunc(close(&dsid));
   %if &RC ne 0 %then %do;
      %PUT WARNING: (&SYSMACRONAME) When closing the data set, return code was &RC.;
      %PUT WARNING- %superq(DSN) may still be locked.;
   %end;
%end;
%mend;

