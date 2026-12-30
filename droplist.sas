/**
  @file droplist.sas
  @brief Stores a delimited list of variables whose values are all missing.
  @details Writes the list to a global macro variable named by listvar.

      %droplist(orion.customer_dim,mylist)
      %droplist(orion.customer_dim,varlist,C)

  @param [in] dsn Data set name. Required.
  @param [out] listvar Name of the global macro variable that receives the list. Required.
  @param [in] delim List delimiter. Optional. S for space (default), C for comma.

  @return Sets the global macro variable named by listvar.

  @note Call %droplist(?) for a short syntax summary in the SAS log.

  @version 9.4
  @author Mark Jordan
**/
%macro droplist(dsn,listvar,delim);
   %local DropList DS LIB Rows;
   %let MSGTYPE=NOTE;
   %if %superq(dsn)=? %then %goto syntax;
   %if %SUPERQ(dsn)= %then
      %do;
         %let MSGTYPE=ERROR;
         %PUT;
         %PUT &MSGTYPE:  *&SYSMACRONAME MACRO ERROR ***************************************;
         %PUT &MSGTYPE-  You must specify a data set name.;

   %syntax:
         %PUT;
         %PUT &MSGTYPE: &SYSMACRONAME macro help:;
         %PUT;
         %PUT &MSGTYPE- This macro returns a delimited list containing the names of all;
         %PUT &MSGTYPE- variables in a data with all values missing.;
         %PUT;
         %PUT &MSGTYPE-  SYNTAX: %NRSTR(%%)&sysmacroname(dsn,listvar<,delim>);
         %PUT &MSGTYPE-         DSN = Data Set Name;
         %PUT &MSGTYPE-     listvar = Name of global macro variable to hold the list.;
         %PUT &MSGTYPE-       delim = (Optional) List delimiter. S for SPACE (default) C for comma.;
         %PUT;
         %PUT &MSGTYPE-  Example:;
         %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname(orion.customer_dim,mylist);
         %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname(orion.customer_dim,varlist,C);
         %PUT &MSGTYPE-  *************************************************************;
         %PUT;
         %return;
      %end;
   %global &listvar;
   %if %SUPERQ(listvar)= %then
      %do;
         %let MSGTYPE=ERROR;
         %PUT;
         %PUT &MSGTYPE:  *&SYSMACRONAME MACRO ERROR ***************************************;
         %PUT &MSGTYPE-  You must specify a global macro variable name to contain the list.;
         %goto syntax;
      %end;


   %if %QUPCASE(&delim)=C %then
      %let delim=%str(,);
   %else %let delim=%str( );

   %let DSN=%qupcase(&dsn);
   %let DS=%qscan(&dsn,-1);
   %if &ds=&dsn %then
      %let LIB=WORK;
   %else %let LIB=%qscan(&dsn,1);

   proc sql noprint;
      select Name
         into :Var1- 
         from dictionary.columns
         where LIBNAME="&LIB" and MEMNAME="&DS"
      ;
      %let Rows=&SQLOBS;
      select catx("%superq(delim)"
         %do i=1 %to &rows;
         ,
         case 
            when sum(missing(&&Var&i)) then "&&Var&i" 
            else " " 
         end
         %end;
         )
      into :&listvar
      from test
      ;
   quit;
%mend;