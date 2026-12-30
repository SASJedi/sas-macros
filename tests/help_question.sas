/***************************************************************************
  tests/help_question.sas
  Call every public macro with ? and check the SAS log.

  Assumes this library is already on the SASAUTOS autocall path.
  Does not hard-code a library path.

  Each call is wrapped as %let _hq_out=%name(?); so any text or code the
  help path emits is captured in _hq_out instead of being executed.

  A help log also fails if it contains a drive-letter path such as c:\ or
  s:/, a UNC path, or a backslash used as a path delimiter. Regex escapes
  such as \d, \w, and \. are allowed.
 ***************************************************************************/

%macro helpcheck(macro, call);
   %global _hq_out;
   %let _hq_out=;
   %let syscc=0;
   options obs=max replace nosyntaxcheck;

   filename _hqlog temp;
   proc printto log=_hqlog new;
   run;

   %unquote(&call)

   proc printto;
   run;

   /* A failed call can set OBS=0 and skip later DATA steps. */
   options obs=max replace nosyntaxcheck;

   data _null_;
      infile _hqlog end=eof truncover;
      length line $512 hq_out $32767 _prev _next $1;
      retain saw_help 0 saw_error 0 saw_warn 0 saw_code 0 saw_path 0;
      input line $char512.;
      up = upcase(line);
      if index(up, 'MACRO HELP') or index(up, 'SYNTAX') then saw_help=1;
      if line =: 'ERROR' then saw_error=1;
      if index(up, 'WARNING:') and
         (index(up, 'NOT RESOLVED') or index(up, 'APPARENT INVOCATION') or
          index(up, 'UNRESOLVED')) then saw_warn=1;
      if index(up, 'OPTIONS LS=100') or index(up, 'VARINITCHK=') or
         index(up, 'UNAME -N') or index(up, 'PASS HEADER BEGIN') then saw_code=1;
      /* Drive-letter paths such as c:\ or s:/, and UNC paths such as \\server. */
      if prxmatch('/(^|[^A-Za-z0-9_])[A-Za-z]:[\\\/]/', line) then saw_path=1;
      if prxmatch('/\\\\[A-Za-z0-9_.-]/', line) then saw_path=1;
      /* Backslash path delimiter. Regex escapes such as \d, \w, and \. stay allowed. */
      do _i = 1 to lengthn(line);
         if substr(line, _i, 1) = '\' then do;
            if _i > 1 then _prev = substr(line, _i-1, 1);
            else _prev = ' ';
            if _i < lengthn(line) then _next = substr(line, _i+1, 1);
            else _next = ' ';
            if indexc(_prev, 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_:')
               and indexc(_next, 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_')
            then saw_path=1;
         end;
      end;
      if eof then do;
         hq_out = symget('_hq_out');
         if strip(hq_out) ne '' then saw_code=1;
         if saw_help and not saw_error and not saw_warn and not saw_code and not saw_path then
            put "NOTE: PASS &macro";
         else
            put "ERROR: FAIL &macro help=" saw_help " error=" saw_error
                " warn=" saw_warn " code=" saw_code " path=" saw_path " out=" hq_out;
      end;
   run;

   filename _hqlog clear;
   %let syscc=0;
   options obs=max replace nosyntaxcheck;
%mend helpcheck;

%helpcheck(Benchmark, %nrstr(%let _hq_out=%Benchmark(?);));
%helpcheck(benchmarkparse, %nrstr(%let _hq_out=%benchmarkparse(?);));
%helpcheck(BenchmarkReport, %nrstr(%let _hq_out=%BenchmarkReport(?);));
%helpcheck(charColLength, %nrstr(%let _hq_out=%charColLength(?);));
%helpcheck(charColLengths, %nrstr(%let _hq_out=%charColLengths(?);));
%helpcheck(compress, %nrstr(%let _hq_out=%compress(?);));
%helpcheck(copyfile, %nrstr(%let _hq_out=%copyfile(?);));
%helpcheck(copyfiles, %nrstr(%let _hq_out=%copyfiles(?);));
%helpcheck(data2datastep, %nrstr(%let _hq_out=%data2datastep(?);));
%helpcheck(deletemacvars, %nrstr(%let _hq_out=%deletemacvars(?);));
%helpcheck(deletetree, %nrstr(%let _hq_out=%deletetree(?);));
%helpcheck(droplist, %nrstr(%let _hq_out=%droplist(?);));
%helpcheck(dsnattr, %nrstr(%let _hq_out=%dsnattr(?);));
%helpcheck(dsnlist, %nrstr(%let _hq_out=%dsnlist(?);));
%helpcheck(EndsWith, %nrstr(%let _hq_out=%EndsWith(?);));
%helpcheck(exist, %nrstr(%let _hq_out=%exist(?);));
%helpcheck(fdelete, %nrstr(%let _hq_out=%fdelete(?);));
%helpcheck(fileattribs, %nrstr(%let _hq_out=%fileattribs(?);));
%helpcheck(filedate, %nrstr(%let _hq_out=%filedate(?);));
%helpcheck(fileexist, %nrstr(%let _hq_out=%fileexist(?);));
%helpcheck(fileMove, %nrstr(%let _hq_out=%fileMove(?);));
%helpcheck(findfiles, %nrstr(%let _hq_out=%findfiles(?);));
%helpcheck(fixname, %nrstr(%let _hq_out=%fixname(?);));
%helpcheck(FixSASProgramFiles, %nrstr(%let _hq_out=%FixSASProgramFiles(?);));
%helpcheck(getPath, %nrstr(%let _hq_out=%getPath(?);));
%helpcheck(getProducts, %nrstr(%let _hq_out=%getProducts(?);));
%helpcheck(listRepoFiles, %nrstr(%let _hq_out=%listRepoFiles(?);));
%helpcheck(makeformat, %nrstr(%let _hq_out=%makeformat(?);));
%helpcheck(OptionReset, %nrstr(%let _hq_out=%OptionReset(?);));
%helpcheck(passinfo, %nrstr(%let _hq_out=%passinfo(?);));
%helpcheck(pathname, %nrstr(%let _hq_out=%pathname(?);));
%helpcheck(prxmatch, %nrstr(%let _hq_out=%prxmatch(?);));
%helpcheck(qcompress, %nrstr(%let _hq_out=%qcompress(?);));
%helpcheck(removeMetadata, %nrstr(%let _hq_out=%removeMetadata(?);));
%helpcheck(renameCol, %nrstr(%let _hq_out=%renameCol(?);));
%helpcheck(renameFile, %nrstr(%let _hq_out=%renameFile(?);));
%helpcheck(renameFiles, %nrstr(%let _hq_out=%renameFiles(?);));
%helpcheck(spdeFileSize, %nrstr(%let _hq_out=%spdeFileSize(?);));
%helpcheck(SplitTable, %nrstr(%let _hq_out=%SplitTable(?);));
%helpcheck(sysinfo, %nrstr(%let _hq_out=%sysinfo(?);));
%helpcheck(today, %nrstr(%let _hq_out=%today(?);));
%helpcheck(translate, %nrstr(%let _hq_out=%translate(?);));
%helpcheck(tranwrd, %nrstr(%let _hq_out=%tranwrd(?);));
%helpcheck(unpackZIP, %nrstr(%let _hq_out=%unpackZIP(?);));
%helpcheck(unpackZIP2, %nrstr(%let _hq_out=%unpackZIP2(?);));
%helpcheck(varListPattern, %nrstr(%let _hq_out=%varListPattern(?);));
%helpcheck(VarNumList, %nrstr(%let _hq_out=%VarNumList(?);));
%helpcheck(vartype, %nrstr(%let _hq_out=%vartype(?);));
%helpcheck(vlabel, %nrstr(%let _hq_out=%vlabel(?);));
%helpcheck(whereAmI, %nrstr(%let _hq_out=%whereAmI(?);));
