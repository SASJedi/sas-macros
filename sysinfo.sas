/***************************************************************************
  sysinfo.sas
  Purpose: Report SAS system information.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: none
  Help: %sysinfo(?)
 ***************************************************************************/
%macro sysinfo(help);
   %let MSGTYPE=NOTE;
   %if %superq(help)=? %then
      %do;
   %syntax:
         %PUT;
         %PUT &MSGTYPE: &SYSMACRONAME macro help:;
         %PUT;
         %PUT &MSGTYPE- This macro reports on SAS sytem information.;
         %PUT;
         %PUT &MSGTYPE-  SYNTAX: %NRSTR(%%)&sysmacroname(<help>);
         %PUT &MSGTYPE-     help = (Optional) use ? to print these instructions in the log.;
         %PUT;
         %PUT &MSGTYPE-  Example:;
         %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname();
         %PUT &MSGTYPE-  *************************************************************;
         %PUT;
         %return;
      %end;
ods proclabel "SAS System Info";
proc sql;
title "Site Number: &SYSSITE";
title2 "SAS Version: &SYSVER - OS: &SYSSCP";
select Name, Value
   from dictionary.macros
   where name in
      (
       'SYSENCODING'
      ,'SYSENV'
      ,'SYSHOSTINFOLONG'
      ,'SYSPROCESSMODE'
      ,'SYSPROCESSNAME'
      ,'SYSSCPL'
      ,'SYSSITE'
      ,'SYSVLONG4'
      )
   ;
title;
quit;
%mend;
