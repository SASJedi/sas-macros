/***************************************************************************
  today.sas
  Purpose: Return today's date in a requested format.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: none
  Help: %today(?)
 ***************************************************************************/
%macro today(fmt);
   /* If the user requests help, supply documentation in the SAS log */
   %if %superq(fmt)=? %then
	%do;
         %let MsgType=NOTE;
         %PUT &MSGTYPE: &SYSMACRONAME macro help:;
   %Syntax:
         %PUT &MSGTYPE-  SYNTAX: %NRSTR(%%)&sysmacroname%str(%(<fmt>%));
         %PUT &MSGTYPE-     fmt= (Optional) format for the date value. Default is date9.;
         %PUT &MSGTYPE-     ? produces this syntax help in the SAS log;
         %PUT ;
         %PUT &MSGTYPE-  Example: ;
         %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname%str(%(MMDDYY10.%));
         %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname%str(%(downame.%));
         %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname%str(%(%));
         %PUT ;
         %PUT &MSGTYPE-  *************************************************************;
         %RETURN;
   %end;
   /* Set format to DATE9. default if user did not supply a format */
   %if %superq(fmt)= %then %let fmt=date9.;
   /* Validate that FMT is a valid SAS name */
   %if %qsysfunc(notname(%qsysfunc(compress(%superq(fmt),'.')))) %then %do;
      %let MsgType=ERROR;
      %PUT &MSGTYPE: &SYSMACRONAME macro error:;
      %PUT &MSGTYPE-  %superq(fmt) is not valid as a SAS numeric format name.;
      %goto Syntax;
   %end;

   /* Produce today's date in the requested format */
   %qsysfunc(strip(%qsysfunc(today(),%superq(fmt))))
%mend;
