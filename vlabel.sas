/**
  @file vlabel.sas
  @brief Returns a variable label, or the variable name if unlabeled.
  @details Opens the data set and reads the variable label.

      %put %vlabel(sashelp.cars,weight);

  @param [in] dsn Data set name. Required.
  @param [in] var Variable name whose label is returned. Required.

  @return Variable label, or the variable name if the variable has no label.

  @note Call %vlabel(?) for a short syntax summary in the SAS log.

  @version 9.4
  @author Mark Jordan
**/
%macro vlabel(dsn,var);
%let MSGTYPE=NOTE;
%if %superq(dsn)=? %then %goto Syntax;
%if %SUPERQ(dsn)= %then %do;
   %let MSGTYPE=ERROR;
   %PUT &MSGTYPE:  *&sysmacroname ERROR ***********************************************;
   %PUT &MSGTYPE-  You must specify the name of the data set from which to copy;
   %PUT &MSGTYPE-  the variable label;
   %goto Syntax;
%end;
%goto AfterHelp;
%syntax:
   %PUT &MSGTYPE: &SYSMACRONAME macro help:;
   %PUT &MSGTYPE-  This macro returns the text of the label associated with ;
   %PUT &MSGTYPE-  a variable or, if there is no label, the variable name;
   %put;
   %PUT &MSGTYPE-  SYNTAX: %NRSTR(%%)&sysmacroname%nrstr(%(dsn,var%));
   %PUT &MSGTYPE-     dsn=data set name;
   %PUT &MSGTYPE-     var=variable name for which to retrieve the label;
   %PUT ;
   %PUT &MSGTYPE-  Example:;
   %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname%nrstr(%(sashelp.cars,weight%));
   %PUT &MSGTYPE-  *************************************************************;
   %RETURN;
%AfterHelp:

   %local dsid vnum label rc i;
   %if %sysfunc(exist( %superq(dsn)))=0 %then %do;
      %put ERROR: (vlabel) Data set %superq(dsn) does not exist.;
      %return;
   %end;
   %let dsid=%sysfunc(open(%superq(dsn)));
   %if &dsid=0 %then %do;
      %put ERROR: (vlabel) Data set %superq(dsn) cannot be opened.;
      %return;
   %end;
   %let vnum=%sysfunc(varnum(&dsid,%superq(var)));
   %if &vnum=0 %then %do;
      %put ERROR: (vlabel) Variable %superq(var) does not exist in data set %superq(dsn).;
      %GoTo Exit;
   %end;
   %qsysfunc(VARLABEL(&dsid, &vnum));
   %Exit:
   %let rc=%sysfunc(close(&dsid));
%mend;
