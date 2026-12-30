/***************************************************************************
  fixsasprogramfiles.sas
  Purpose: Find and replace text in SAS program files in a folder tree.
  Created by Mark Jordan
  Last Modified: 2026-12-30
  AUTOCALL: yes
  Dependencies: exist.sas, fileattribs.sas, findfiles.sas, translate.sas
  Help: %FixSASProgramFiles(?)
 ***************************************************************************/
%macro FixSASProgramFiles(dir,findme,fixme,inencoding,outencoding)/minoperator;
%local type i;
%let type=NOTE;
%if %superq(dir)=? %then
   %do;
      %let type=NOTE;
%syntax:
      %PUT ;
      %PUT &TYPE: &SYSMACRONAME macro help:;
      %PUT &TYPE-;  
      %PUT &TYPE-  For SAS program files within an folder and all sub folders,;
      %PUT &TYPE-  finds existing text you specify (findme) and replaces it ;
      %PUT &TYPE-  with alternate text you specify (fixme).;
      %PUT &TYPE-  findme is matched literally and case-insensitively.;
      %PUT &TYPE-;
      %PUT &TYPE-  SYNTAX: %NRSTR(%%)&SYSMACRONAME(dir,findme,fixme<,inencoding,outencoding>);
      %PUT &TYPE-    dir        =fully qualified starting directory dir;
      %PUT &TYPE-    findme     =literal text to find, matched case-insensitively;
      %PUT &TYPE-    fixme      =the text to insert in place of the existing text.;
      %PUT &TYPE-    inencoding =(optional) encoding of the input file.;
      %PUT &TYPE-    outencoding=(optional) encoding of the output file.;
      %PUT ;
      %PUT &TYPE-  Example: ;
      %PUT &TYPE-  %NRSTR(%%)&SYSMACRONAME(~/temp,bad text,good text,WLATIN1,UTF-8);
      %PUT ;
      %PUT &TYPE-  *************************************************************;
      %PUT ;
      %RETURN;
   %end;
%if %superq(dir) = %then %do;
   %let type=ERROR;
   %put &TYPE: (&sysmacroname) You must specify a directory.;
   %goto Syntax;
%end;
%if %superq(findme) = %then %do;
   %let type=ERROR;
   %put &TYPE: (&sysmacroname) You must specify the text string you are searching for.;
   %goto Syntax;
%end;
%if %superq(fixme) = %then %do;
   %let type=ERROR;
   %put &TYPE: (&sysmacroname) You must specify the replacement text string.;
   %goto Syntax;
%end;
%if %superq(inencoding) ne %then %do;
   %let inencoding=encoding="%superq(inencoding)";
%end;
%if %superq(outencoding) ne %then %do;
   %let outencoding=encoding="%superq(outencoding)";
%end;

%FindFiles(%superq(dir),sas,work.pgm_files)

proc sql noprint;
select catx('/',path,filename)
      ,catx('/',path,cats(scan(filename,1,'.'),'_mod.sas'))
      into :readme1-
          ,:writeme1-
   from work.pgm_files
;
quit;
%do i=1 %to &sqlobs;
filename readme "&&readme&i" &inencoding;
filename writeme "&&writeme&i" &outencoding;
data _null_;
   length _find _fix _pattern $32767;
   retain _rx;
   if _n_=1 then do;
      /* Escape regex metacharacters, @, and the ~ delimiter so values stay literal.
         SAS PRX treats $name and @name as variable or array references, so $ and @
         are written as \$ and \@. In the replacement, \$ and \@ produce a literal
         $ or @; an unescaped $1 would insert capture buffer 1. */
      _error_=0;
      _find=prxchange('s/([\\\^\$\.\|\?\*\+\(\)\[\]\{\}\~\/\@])/\\$1/', -1, trim(symget('findme')));
      if _error_ or (trim(symget('findme')) ne '' and _find='') then do;
         putlog 'ERROR: (FixSASProgramFiles) Could not escape findme for a literal match.';
         stop;
      end;
      _error_=0;
      _fix=prxchange('s/([\\\$\~\@])/\\$1/', -1, trim(symget('fixme')));
      if _error_ or (trim(symget('fixme')) ne '' and _fix='') then do;
         putlog 'ERROR: (FixSASProgramFiles) Could not escape fixme for a literal replacement.';
         stop;
      end;
      if lengthn(_find) + lengthn(_fix) + 5 > 32767 then do;
         putlog 'ERROR: (FixSASProgramFiles) findme/fixme are too long after regex escaping.';
         stop;
      end;
      _pattern=cats('s~', _find, '~', _fix, '~i');
      _rx=prxparse(_pattern);
      if missing(_rx) then do;
         putlog 'ERROR: (FixSASProgramFiles) Could not compile the find/replace pattern.';
         stop;
      end;
   end;
   infile readme lrecl=32767 truncover;
   file   writeme lrecl=32767;
   input;
   _infile_=prxchange(_rx, -1, _infile_);
   put _infile_;
run;

filename readme clear;
filename writeme clear;
%end;
%mend;
