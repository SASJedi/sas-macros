/**
  @file sysinfo.sas
  @brief Reports SAS system information.
  @details Writes a system information report.

      %sysinfo()

  @param [in] help Optional. Pass ? to print help. Leave blank to run the report.

  @note Call %sysinfo(?) for a short syntax summary in the SAS log.

  @version 9.4
  @author Mark Jordan
**/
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
