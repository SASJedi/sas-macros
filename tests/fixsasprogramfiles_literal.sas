/***************************************************************************
  tests/fixsasprogramfiles_literal.sas
  Check that FixSASProgramFiles replaces findme literally and
  case-insensitively, including text with regex metacharacters and $1.

  Assumes this library is already on the SASAUTOS autocall path.
 ***************************************************************************/

%let _fxdir=%sysfunc(dcreate(fxlit,%sysfunc(pathname(work))));

data _null_;
   file "&_fxdir/sample.sas" lrecl=32767;
   put 'filename in "C:\Temp\Data.csv (old)";';
   put 'x = ''c:\temp\data.csv (OLD)'';';
   put 'no match here';
run;

%FixSASProgramFiles(%superq(_fxdir), %nrstr(C:\Temp\Data.csv (old)), %nrstr(~/temp/data$1.csv))

data _null_;
   infile "&_fxdir/sample_mod.sas" lrecl=32767 truncover end=eof;
   length line $32767;
   retain n 0 bad 0;
   input line $char32767.;
   n+1;
   line=strip(line);
   if n=1 and line ne 'filename in "~/temp/data$1.csv";' then bad=1;
   if n=2 and line ne "x = '~/temp/data$1.csv';" then bad=1;
   if n=3 and line ne 'no match here' then bad=1;
   if bad then put "ERROR: FAIL fixsasprogramfiles line " n ": " line;
   if eof then do;
      if n=3 and not bad then put "NOTE: PASS fixsasprogramfiles literal replace";
      else if n ne 3 then put "ERROR: FAIL fixsasprogramfiles expected 3 lines, got " n;
   end;
run;
