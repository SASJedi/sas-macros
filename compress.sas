/**
  @file compress.sas
  @brief Returns a character string with specified characters removed.
  @details Wraps the SAS COMPRESS function. The result is not quoted.
  See the SAS documentation for COMPRESS modifiers.

      %put %compress(a1b2c3d4,,ka);

  returns abcd.

  @param [in] source Source text to process. Required.
  @param [in] chars Characters to remove. Optional. Default: blank.
  @param [in] mod COMPRESS modifier characters. Optional.

  @return Unquoted text after the specified characters are removed.

  @note Call %compress(?) for a short syntax summary in the SAS log.

  @version 9.4
  @author Mark Jordan
**/
%macro compress(source,chars,mod);
%local MsgType;
%let MsgType=NOTE;
%if %superq(source)=? %then %goto Syntax;
%if %superq(source)= %then %do; 
   %let MsgType=ERROR;
   %put;
   %put &MsgType: &SYSMACRONAME Error:;
   %put &MsgType- You must supply the source text to be processed.;
   %put;
   %goto Syntax; 
%end;
%goto AfterHelp;
%Syntax:
   %put;
   %put &MsgType: &SYSMACRONAME macro help:;
   %put &MsgType- Purpose: Returns a character string with specified ;
   %put &MsgType-          characters removed from the original string.;
   %put &MsgType-          The resulting text is not quoted.;
   %put;
   %put &MsgType- Syntax: %nrstr(%%)&SYSMACRONAME(source<,chars><,mod>);
   %put &MsgType- source: Source text to be processed;
   %put &MsgType- chars:  list of characters (optional);
   %put &MsgType- mod:    function behavior modifier characters (Optional);
   %put ;
   %put &MsgType- See the SAS documentation for COMPRESS() for more info.;
   %put ;
   %put &MsgType- Example: %nrstr(%%)&SYSMACRONAME(a1b2c3d4,,ka);
   %put &MsgType- Result:  abcd;
   %put ;
   %put &MsgType- Use ? to print documentation to the SAS log.;
   %put;
   %return;
%AfterHelp:
	%if %superq(chars)= and %superq(mod)= %then %let chars=%str( );
	%sysfunc(compress(%superq(source),%superq(chars),%superq(mod)))
%mend compress;
