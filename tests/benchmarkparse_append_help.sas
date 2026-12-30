/***************************************************************************
  tests/benchmarkparse_append_help.sas
  %benchmarkparse(?) help must show positional APPEND, not APPEND=.
  Assumes this library is on SASAUTOS.
 ***************************************************************************/

filename _bplog temp;
proc printto log=_bplog new;
run;

%benchmarkparse(?)

proc printto;
run;

data _null_;
   infile _bplog end=eof truncover;
   length line $512;
   retain saw_colon 0 saw_equal 0 saw_help 0;
   input line $char512.;
   if index(line, 'APPEND:') then saw_colon=1;
   if index(line, 'APPEND=') then saw_equal=1;
   if index(upcase(line), 'MACRO HELP') then saw_help=1;
   if eof then do;
      if saw_help and saw_colon and not saw_equal then
         put 'NOTE: PASS benchmarkparse_append_help';
      else
         put 'ERROR: FAIL benchmarkparse_append_help help=' saw_help
             ' colon=' saw_colon ' equal=' saw_equal;
   end;
run;

filename _bplog clear;
