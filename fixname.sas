/**
  @file fixname.sas
  @brief Creates a valid SAS name from an input text string.
  @details Spaces become underscores, invalid characters are removed, a
  leading digit is prefixed with an underscore, and the result is truncated
  to 32 characters.

      %put %fixname(1 bad table name!);

  @param [in] badname Text to convert. Required.

  @return A valid SAS name.

  @note Call %fixname(?) for a short syntax summary in the SAS log.

  @version 9.4
  @author Mark Jordan
**/
%macro fixname(badname);
%local MsgType;
%let MsgType=NOTE;
%if %superq(badname)=? %then %do;
   %PUT &MsgType: &SYSMACRONAME macro help:;
%Syntax:
   %PUT &MsgType-;
   %put &MsgType- Purpose: Create a valid SAS name from an input text string;
   %put &MsgType- Syntax: %nrstr(%%)&SYSMACRONAME(badname);
   %put &MsgType- badname: Text to be processed;
   %put ;
   %put &MsgType- Example: %nrstr(%%)&SYSMACRONAME(1 bad table name!);
   %put ;
   %put &MsgType- Use ? to print documentation to the SAS log.;
   %put;
   %return;
%end; 
%if %superq(badname)= %then %do; 
   %let MsgType=ERROR;
   %put;
   %PUT &MsgType: *&SYSMACRONAME ERROR *******************************;
   %put &MsgType- You must supply a name.;
   %put;
   %goto Syntax; 
%end;

   %if %datatyp(%substr(%superq(badname),1,1))=NUMERIC 
		%then %let badname=_%superq(badname);
   %let badname=
		%qsysfunc(compress(
			%qsysfunc(translate(%superq(badname),_,%str( ))),,kn));
    %if %length(%superq(badname))>32 %then %let badname=%substr(%superq(badname),1,32);
	%superq(badname)
%mend fixname;