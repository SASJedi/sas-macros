/***************************************************************************
  dsnlist.sas
  Purpose: Create global macro variables DSN1-DSNn and N for data sets in a library.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: none
  Help: %dsnlist(?)
 ***************************************************************************/
%macro dsnlist(lib);
   %local MSGTYPE;
   %let MSGTYPE=NOTE;
   %if %superq(lib)=? %then %do;
%syntax:
      %put;
      %put &MSGTYPE: &SYSMACRONAME macro help:;
      %put &MSGTYPE- Purpose: Create global macro variables DSN1-DSNn and N for the data sets in a library.;
      %put &MSGTYPE- Syntax:  %nrstr(%%)&SYSMACRONAME(lib);
      %put &MSGTYPE- lib: Libref whose member names are stored in DSN1-DSNn. Required.;
      %put &MSGTYPE-      N is set to the number of data sets found.;
      %put &MSGTYPE- Example: %nrstr(%%)&SYSMACRONAME(sashelp);
      %put &MSGTYPE- Use ? to print this help to the SAS log.;
      %put;
      %return;
   %end;
   %if %sysfunc(libref(&lib)) ne 0 %then %do;
      %put ERROR: the libref &lib has not been assigned.;
	  %put ERROR- The macro will stop execution now.;
	  %return;
   %end;
   %let lib=%upcase(&lib);
   data _null_;
      set sashelp.vtable end=last;
      where libname = "&lib";
      call symputx(cats('dsn',_n_), memname,'G'); 
      if last then call symputx('n', _n_,'G');
   run;
%mend dsnlist;
