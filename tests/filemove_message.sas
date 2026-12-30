/***************************************************************************
  tests/filemove_message.sas
  %fileMove error text must say the file is to be moved, and a WORK-path
  move must relocate the file.
  Assumes this library is on SASAUTOS.
 ***************************************************************************/

filename _fmlog temp;
proc printto log=_fmlog new;
run;

%fileMove()

proc printto;
run;

data _null_;
   infile _fmlog end=eof truncover;
   length line $512;
   retain saw_moved 0 saw_copied 0;
   input line $char512.;
   if index(lowcase(line), 'to be moved') then saw_moved=1;
   if index(lowcase(line), 'to be copied') then saw_copied=1;
   if eof then do;
      if saw_moved and not saw_copied then
         put 'NOTE: PASS filemove_message';
      else
         put 'ERROR: FAIL filemove_message moved=' saw_moved ' copied=' saw_copied;
   end;
run;

filename _fmlog clear;

%let _fmroot=%sysfunc(pathname(work));
%let _fmsrc=%sysfunc(dcreate(fmsrc,&_fmroot));
%let _fmtgt=%sysfunc(dcreate(fmtgt,&_fmroot));

data _null_;
   file "&_fmsrc/move_me.txt";
   put 'move me';
run;

%fileMove(move_me.txt, &_fmsrc, &_fmtgt)

data _null_;
   src=fileexist("&_fmsrc/move_me.txt");
   tgt=fileexist("&_fmtgt/move_me.txt");
   if src=0 and tgt=1 then put 'NOTE: PASS filemove_workpath';
   else put 'ERROR: FAIL filemove_workpath source=' src ' target=' tgt;
run;
