/**
  @file translate.sas
  @brief Translates characters in text, wrapping the SAS TRANSLATE function.
  @details Each character in from is replaced by the corresponding character in to.

      %put %translate(Mr. Julia,s,r);

  returns Ms. Julia.

      %put %translate(angle,pp,ng);

  returns apple.

  @param [in] text Text to process. Required.
  @param [in] to Characters that replace the FROM characters. Required.
  @param [in] from Characters to replace. Required.

  @return Macro-quoted translated text.

  @note Call %translate(?) for a short syntax summary in the SAS log.

  @version 9.4
  @author Mark Jordan
**/
%macro translate(text,to,from);
   %let MsgType=NOTE;
   %if %superq(text)=? %then %do;
         %PUT &MSGTYPE: &SYSMACRONAME macro help:;
   %Syntax:
         %PUT &MSGTYPE-  SYNTAX: %NRSTR(%%)&sysmacroname%str(%(text,to,from%));
         %PUT &MSGTYPE-     text=Text to be processed; 
         %PUT &MSGTYPE-     to= the character which replaces the FROM character; 
         %PUT &MSGTYPE-     from=the character to be replaced; 
         %PUT &MSGTYPE-     ? produces this syntax help in the SAS log;
         %PUT ;
         %PUT &MSGTYPE-  Example: ;
         %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname%str(%(Mr. Julia,s,r%));
         %PUT &MSGTYPE-  Result: Ms. Julia;
         %PUT ;
         %PUT &MSGTYPE-  %NRSTR(%%)&sysmacroname%str(%(angle,pp,ng%));
         %PUT &MSGTYPE-  Result: apple;
         %PUT ;
         %PUT &MSGTYPE-  *************************************************************;
         %RETURN;
   %end;
   /* Produce the translated text*/
   %qsysfunc(translate(%superq(text),%superq(to),%superq(from)))
%mend;
