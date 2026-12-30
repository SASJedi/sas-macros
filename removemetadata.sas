/**
  @file removemetadata.sas
  @brief Removes formats, informats, and/or labels from a data set.
  @details attribs is a combination of F, I, and L.

      %removeMetadata(work.cars)
      %removeMetadata(work.cars,LI)
      %removeMetadata(work.cars,L)

  @param [in] dsn Data set to modify. Required.
  @param [in] attribs Attributes to remove. Optional. Default: FIL.
  F=formats, I=informats, L=labels.

  @note Call %removeMetadata(?) for a short syntax summary in the SAS log.

  @version 9.4
  @author Mark Jordan
**/
%macro removeMetadata(dsn,attribs);
   %let MSGTYPE=NOTE;
   %if %superq(dsn)=? %then %goto Syntax;
   %if %SUPERQ(dsn)= %then
      %do;
         %let MSGTYPE=ERROR;
         %PUT &MSGTYPE:  *&sysmacroname ERROR ***************************************;
         %PUT &MSGTYPE-  You must specify the name of the data set to be modified;
         %PUT;

   %syntax:
         %PUT;
         %PUT &MSGTYPE: &SYSMACRONAME macro help:;
         %put;
         %PUT &MSGTYPE-  SYNTAX: %NRSTR(%%)&SYSMACRONAME(dsn<,attribs>);
         %PUT &MSGTYPE-        DSN=data set to be modified;
         %PUT &MSGTYPE-    attribs=(optional) attributes to be modified, default is FIL;
         %PUT &MSGTYPE-            F=formats;
         %PUT &MSGTYPE-            I=informats;
         %PUT &MSGTYPE-            L=Labels;
         %PUT;
         %PUT &MSGTYPE-  Example:;
         %PUT &MSGTYPE-  Remove all formats, informats and labels;
         %PUT &MSGTYPE-  %NRSTR(%%)&SYSMACRONAME(work.cars);
         %PUT;
         %PUT &MSGTYPE-  Remove informats and labels only;
         %PUT &MSGTYPE-  %NRSTR(%%)&SYSMACRONAME(work.cars,LI);
         %PUT;
         %PUT &MSGTYPE-  Remove only labels;
         %PUT &MSGTYPE-  %NRSTR(%%)&SYSMACRONAME(work.cars,L);
         %PUT;
         %PUT;
         %PUT &MSGTYPE-  *************************************************************;

         %RETURN;
      %end;
   %if %superq(attribs)= %then
      %let attribs=FIL;
   %else %let attribs=%qupcase(%superq(attribs));
   %let lib=%scan(%superq(dsn),1);
   %if %superq(lib)=%superq(dsn) %then
      %do;
         %let lib=WORK;
      %end;
   %else
      %do;
         %let dsn=%scan(%superq(dsn),-1);
      %end;

   proc datasets library=&lib nolist;
      modify &dsn;
      %if %index(%superq(attribs),F) %then
         %do;
            attrib _all_ format=;
         %end;
      %if %index(%superq(attribs),I) %then
         %do;
            attrib _all_ informat=;
         %end;
      %if %index(%superq(attribs),L) %then
         %do;
            attrib _all_ label="";
         %end;
   run;

   quit;

%mend;