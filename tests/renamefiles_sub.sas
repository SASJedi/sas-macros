/***************************************************************************
  tests/renamefiles_sub.sas
  Omitting sub must leave subdirectory files unchanged. sub=Y must include
  them. Uses TEST mode so XCMD is not required.
  Assumes this library is on SASAUTOS.
 ***************************************************************************/

%let _rfroot=%sysfunc(pathname(work));
%let _rftop=%sysfunc(dcreate(rftop,&_rfroot));
%let _rfsub=%sysfunc(dcreate(rfsub,&_rftop));

data _null_;
   file "&_rftop/a.sas";
   put '/* top */';
   file "&_rfsub/b.sas";
   put '/* sub */';
run;

filename _rflog temp;
proc printto log=_rflog new;
run;

%renameFiles(&_rftop, s/^a/z/, sas, , T)

proc printto;
run;

data _null_;
   infile _rflog end=eof truncover;
   length line $512;
   retain saw_top 0 saw_sub 0;
   input line $char512.;
   if index(line, 'Name=a.sas') then saw_top=1;
   if index(line, 'Name=b.sas') then saw_sub=1;
   if eof then do;
      if saw_top and not saw_sub then
         put 'NOTE: PASS renamefiles_sub_default';
      else
         put 'ERROR: FAIL renamefiles_sub_default top=' saw_top ' sub=' saw_sub;
   end;
run;

filename _rflog clear;

filename _rflog2 temp;
proc printto log=_rflog2 new;
run;

%renameFiles(&_rftop, s/^b/y/, sas, Y, T)

proc printto;
run;

data _null_;
   infile _rflog2 end=eof truncover;
   length line $512;
   retain saw_sub 0;
   input line $char512.;
   if index(line, 'Name=b.sas') then saw_sub=1;
   if eof then do;
      if saw_sub then put 'NOTE: PASS renamefiles_sub_yes';
      else put 'ERROR: FAIL renamefiles_sub_yes subdirectory file was not listed';
   end;
run;

filename _rflog2 clear;
