/***************************************************************************
  getpath.sas
  Purpose: Return the file system path to the current program file.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: none
  Help: %getPath(?)
 ***************************************************************************/
%macro getPath(help);
%local MsgType fileName myPath;
%let MsgType=NOTE;
%if %superq(help)=? %then %do;
%Syntax:
   %put &MsgType- ;
   %put &MsgType: &SYSMACRONAME macro help:;
   %put &MsgType- Purpose: Returns the file system path to the current program file.;
   %put &MsgType- Syntax: %nrstr(%%)&SYSMACRONAME(help);
   %put &MsgType- help:  Optional. Use ? to print this help to the SAS log;
   %put &MsgType- ;
   %put &MsgType- Example: %nrstr(%%)&SYSMACRONAME();
   %put &MsgType- ;
   %return;
%end; 
/* Do the work */
%let fileName =  %scan(&_sasprogramfile,-1,'/\');
%let myPath = %sysfunc(tranwrd(&_sasprogramfile, &fileName,));
&myPath
%mend getPath;