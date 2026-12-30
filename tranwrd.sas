/***************************************************************************
  tranwrd.sas
  Purpose: Replace a character string in text, wrapping the SAS TRANWRD function.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: none
  Help: %tranwrd(?)
 ***************************************************************************/
%macro tranwrd(text,from,to);
   %let MsgType=NOTE;
   %if %superq(text)=? %then %do;
         %PUT &MSGTYPE: &SYSMACRONAME macro help:;
   %Syntax:
         %PUT &MSGTYPE-  SYNTAX: %NRSTR(%%)&sysmacroname%str(%(text,from,to%));
         %PUT &MSGTYPE-     text=Text to be processed; 
         %PUT &MSGTYPE-     from=the character string to be replaced; 
         %PUT &MSGTYPE-     to= the character string which replaces the FROM character string; 
         %PUT &MSGTYPE-     ? produces this syntax help in the SAS log;
         %PUT ;
         %PUT &MSGTYPE-  Example: ;
         %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname%str(%(The lazy fox,lazy,sly%));
         %PUT &MSGTYPE-  Result: The sly fox;
         %PUT ;
         %PUT &MSGTYPE-  *************************************************************;
         %RETURN;
   %end;
   /* Produce the translated text*/
   %qsysfunc(tranwrd(%superq(text),%superq(from),%superq(to)))
%mend;
