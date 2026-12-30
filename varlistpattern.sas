/**
  @file varlistpattern.sas
  @brief Returns variable names from a data set that match a pattern.
  @details Pattern wildcards are * for zero or more characters and ? for
  exactly one character. Production mode writes the list into the SAS code.
  Debug mode writes the list to the log.

      %varListPattern(sashelp.mon1001,*9,N,D)
      %varListPattern(sashelp.class,?e?)

  @param [in] dsn Data set name. Required.
  @param [in] pattern Pattern for the variable names. Optional. Default: ?*.
  @param [in] varType Variable types to include: A, C, or N. Optional. Default: A.
  @param [in] runType P for production or D for debug. Optional. Default: P.

  @return Space-delimited list of matching variable names.

  @note Call %varListPattern(?) for a short syntax summary in the SAS log.

  @version 9.4
  @author Mark Jordan
**/
%macro varListPattern(dsn, pattern, varType,runType);
%local dsid prxPattern prxMatch rc nVars varname i _varType varlist ls;

%let MSGTYPE=NOTE;
%if %superq(dsn)=? %then %goto Syntax;
%if %sysevalf( %superq(dsn) = , boolean ) = 1 %then %do;
   %let MSGTYPE=ERROR;
   %PUT &MSGTYPE:  *&sysmacroname ERROR ***************************************;
   %PUT &MSGTYPE-  You must specify a data set name;
   %goto Syntax;
%end;
%goto AfterHelp;
%syntax:
   %PUT &MSGTYPE: &SYSMACRONAME macro help:;
   %put;
   %PUT &MSGTYPE-  SYNTAX: %NRSTR(%%)&SYSMACRONAME%NRSTR(%(dsn,pattern,varType,runType%));
   %PUT &MSGTYPE-     DSN:     Data set name (Required);
   %PUT &MSGTYPE-     pattern: Pattern describing the desired names;
   %PUT &MSGTYPE-              (Optional - Default is ?*);
   %PUT &MSGTYPE-              Wildcard characters:;
   %PUT &MSGTYPE-                 * = 0 or more characters;
   %PUT &MSGTYPE-                 ? = Exactly one character;
   %PUT &MSGTYPE-     varType: A|C|N Variable type(s) (Optional - Default: All);
   %PUT &MSGTYPE-             (All, Char, Num);
   %PUT &MSGTYPE-     runType: P|D - Production/Debug (Optional- Default: P);
   %PUT &MSGTYPE-              Production - writes the variable list into your SAS code;
   %PUT &MSGTYPE-              Debug      - writes the variable list to your SAS log;
   %PUT ;
   %PUT &MSGTYPE-  Example:;
   %PUT &MSGTYPE-  %NRSTR(%%)&SYSMACRONAME%NRSTR(%(sashelp.mon1001,*9,N,D%));
   %PUT &MSGTYPE-  %NRSTR(%%)&SYSMACRONAME%NRSTR(%(sashelp.class,?e?%));
   %PUT &MSGTYPE-  *************************************************************;
   %PUT ;
   %RETURN;
%AfterHelp:

/* If pattern not specified, get all variables */
%if %sysevalf( %superq(pattern) = , boolean ) = 1 or %superq(pattern)= %str(*)  %then %do;
  %let pattern=?*;
%end;

/* If variable type not specified, get all variable types */
%if %sysevalf( %superq(varType) = , boolean ) = 1 %then %let varType =CN;
%else %let varType=%qupcase(%superq(varType));
%if %superq(varType) =A %then %let varType =CN;

/* If incorrect variable type specification, throw ERROR */
%if not(%index(ACN,%superq(varType))) %then 
%do;
   %let MSGTYPE=ERROR;
   %put &MSGTYPE: (&sysmacroname) Invalid VARTYPE %superq(VARTYPE) ;
   %put &MSGTYPE- Valid VARTYPE is A(ll), C(har) or N(um);
   %goto Syntax;
%end;

/* If data set doesn't exist, throw ERROR */
%if %eval( %sysfunc( exist(&dsn, DATA) ) or %sysfunc( exist(&dsn, VIEW) ) ) = 0 %then 
%do;
   %let MSGTYPE=ERROR;
   %put &MSGTYPE: (&sysmacroname) &dsn does not exist;
   %RETURN;
%end;

/* Open the data set, find number of variables */
%let dsid = %sysfunc(open(&dsn));
%let nvars = %sysfunc( attrn(&dsid, NVARS) );

/* Get all of the variable names, keep those of interest */
%let prxPattern = %sysfunc( tranwrd(&pattern, *, .*) );
%let prxPattern = %sysfunc( tranwrd(&prxPattern, ?, .) );
%let prxPattern = %upcase(&prxPattern);

%do i = 1 %to &nvars;
   %let varname = %upcase(%sysfunc( varname(&dsid, &i) ));
   %let t_varType = %upcase(%sysfunc( vartype(&dsid, &i) ));
   %let prxMatch = %sysfunc(prxmatch(/^&prxPattern$/, &varname ));
   %if &prxMatch > 0 and %index(&varType, &t_varType) %then
      %let varlist = &varlist &varname;
%end;

/* Close the data set! */
%let dsid = %sysfunc( close(&dsid) );

/* If no variables of interest found, issue WARNING */
%if %sysevalf( %superq(Varlist) = , boolean ) = 1 %then 
   %put WARNING: (&sysmacroname) No variables matching your criteria were found in %superq(dsn).;
/* If in DEBUG mode, just write the list to the SAS log */
%else %if %superq(runType)=D %then 
%do;
   %put NOTE: (&sysmacroname) &=i &=dsn &=varname &=t_varType &=prxPattern &=prxMatch;
   %put NOTE- &=varlist;
%end;
/* Otherwise, in PRODUCTION mode - produce the list in-line with the SAS code */
%else %superq(varlist);
%mend;
