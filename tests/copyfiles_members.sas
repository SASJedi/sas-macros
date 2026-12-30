/***************************************************************************
  tests/copyfiles_members.sas
  %copyfiles must copy a file with no extension and recurse into a directory
  whose name contains a dot.
  Assumes this library is on SASAUTOS.
 ***************************************************************************/

%let _cfroot=%sysfunc(pathname(work));
%let _cfsrc=%sysfunc(dcreate(cfsrc,&_cfroot));
%let _cfdst=%sysfunc(dcreate(cfdst,&_cfroot));
%let _cfdir=%sysfunc(dcreate(my.dir,&_cfsrc));

data _null_;
   file "&_cfsrc/README";
   put 'no extension';
   file "&_cfsrc/plain.sas";
   put '/* plain */';
   file "&_cfdir/inside.txt";
   put 'inside';
run;

%copyfiles(&_cfsrc, &_cfdst, YES)

data _null_;
   readme=fileexist("&_cfdst/README");
   plain=fileexist("&_cfdst/plain.sas");
   inside=fileexist("&_cfdst/my.dir/inside.txt");
   if readme and plain and inside then
      put 'NOTE: PASS copyfiles_members';
   else
      put 'ERROR: FAIL copyfiles_members readme=' readme
          ' plain=' plain ' inside=' inside;
run;
