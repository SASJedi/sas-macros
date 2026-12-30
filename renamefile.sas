/**
  @file renamefile.sas
  @brief Renames a file in a directory.
  @details Uses the operating system RENAME command through SYSEXEC.

      %renameFile(~/temp,myfile.txt,yourfile.txt)

  @param [in] dir Fully qualified directory path. Required.
  @param [in] oldname Current file name. Required.
  @param [in] newname New file name. Required.

  @note Call %renameFile(?) for a short syntax summary in the SAS log.

  @version 9.4
  @author Mark Jordan
**/
%macro renameFile(dir,oldname, newname);
 %local command rc slash;
   %let MSGTYPE=NOTE;
   %if %superq(dir)=? %then %goto syntax;
   %if %superq(dir)= %then
      %do;
         %let MSGTYPE=ERROR;
         %PUT;
         %PUT &MSGTYPE: &SYSMACRONAME ERROR: DIR parameter is required.;
         %put &MSGTYPE- &=dir &=oldname &=newname;

   %syntax:
         %PUT;
         %PUT &MSGTYPE: &SYSMACRONAME macro help:;
         %PUT &MSGTYPE-;
         %PUT &MSGTYPE-  Renames a file in a directory.;
         %PUT &MSGTYPE-;
         %PUT &MSGTYPE-  SYNTAX: %NRSTR(%%)%superq(sysmacroname)(dir,oldname,newname%));
         %PUT &MSGTYPE-     dir     = fully qualified directory path;
         %PUT &MSGTYPE-     oldname = current name of file;
         %PUT &MSGTYPE-     newname = file new name;
         %PUT;
         %PUT &MSGTYPE-  Example:;
         %PUT &MSGTYPE-  %NRSTR(%%)%superq(sysmacroname)(~/temp,myfile.txt,yourfile.txt);
         %PUT;
         %PUT &MSGTYPE- *************************************************************;
         %PUT;

         %RETURN;
      %end;
   %if %superq(oldname)= %then
      %do;
         %let MSGTYPE=ERROR;
         %PUT;
         %PUT &MSGTYPE: &SYSMACRONAME ERROR: OLDNAME parameter is required.;
         %put &MSGTYPE- &=dir &=oldname &=newname;
         %goto syntax;
      %end;
   %if %superq(newname)= %then
      %do;
         %let MSGTYPE=ERROR;
         %PUT;
         %PUT &MSGTYPE: &SYSMACRONAME ERROR: NEWNAME parameter is required.;
         %put &MSGTYPE- &=dir &=oldname &=newname;
         %goto syntax;
      %end;
   %if %superq(sysscp)=WIN %then
      %let slash=\;
   %else %let slash=/;
   %if not %fileexist(%superq(dir)%superq(slash)%superq(oldname)) %then
      %do;
         %put ERROR: &SYSMACRONAME reports file %superq(dir)%superq(slash)%superq(oldname) does not exist.;

         %return;
      %end;

   %let command=rename "%superq(dir)%superq(slash)%superq(oldname)" "%superq(newname)";
   options noxwait;

   %sysexec(%superq(command));
   options xwait;
   %if &SYSRC ne 0 %then
      %do;
         %put ERROR: &SYSMACRONAME reports command=%superq(command) produced return code &SYSRC;
         %put ERROR- %superq(oldname) probably did not get renamed properly.;
         %put;
      %end;
%mend renameFile;