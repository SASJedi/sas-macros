/***************************************************************************
  removemetadata.sas
  Purpose: Remove formats, informats, and/or labels from a data set.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: none
  Help: %removeMetadata(?)
 ***************************************************************************/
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