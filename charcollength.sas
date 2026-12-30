/***************************************************************************
  charcollength.sas
  Purpose: Shorten a character column to fit the largest actual value.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: none
  Help: %charColLength(?)
 ***************************************************************************/
%macro charColLength(dsn, col);
   %local length msgtype;
   %let msgtype=NOTE;
   %if %superq(dsn)=? %then %goto syntax;
   %if %superq(dsn)= %then %do;
      %let msgtype=ERROR;
      %put &msgtype: You must specify a data set name;
      %put;
   %syntax:
      %put;
      %put &msgtype: &SYSMACRONAME macro help:;
      %put &msgtype- Purpose: Shortens a specified character column;
      %put &msgtype-          to fit the largest actual value.;
      %put &msgtype- Syntax: %nrstr(%%)&SYSMACRONAME(dsn,col);
      %put &msgtype- dsn:    Name of the dataset.;
      %put &msgtype- col:    Name of the column to be modified.;
      %put;
      %put NOTE: &SYSMACRONAME cannot be used in-line - it generates code.;
      %put NOTE- Use ? to print these notes.;
      %put;
      %return;
   %end; 
   %if %superq(col)= %then %do;
      %let msgtype=ERROR;
      %put &msgtype: You must specify a column name;
      %put;
      %goto syntax;
   %end;
proc sql noprint;
select max(length(&col)) 
   into :Length
  from &dsn
;
quit;

proc sql;
alter table &dsn
  modify &col char(&length);
quit;
%mend;
