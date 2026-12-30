/***************************************************************************
  tests/check_headers.sas
  Check Doxygen headers against each public macro signature and ? help.

  Set repo to the library folder before running this program:
      %let repo=~/sas-macro-test;

  A leading ~/ is expanded with the HOME environment variable.
  Files that still use the old header style are reported as
  NOTE: NOT CONVERTED and are not failures.
 ***************************************************************************/

%macro check_headers;
   %local i n file path filrf rc;

   %if %superq(repo)= %then %do;
      %put ERROR: Set repo to the library folder before running check_headers.sas.;
      %return;
   %end;

   %if %length(%superq(repo))>=2 and %substr(%superq(repo),1,2)=~/ %then
      %let repo=%sysget(HOME)%substr(%superq(repo),2);

   %let n=50;
   %let file1=benchmark.sas;
   %let file2=benchmarkparse.sas;
   %let file3=benchmarkreport.sas;
   %let file4=charcollength.sas;
   %let file5=charcollengths.sas;
   %let file6=compress.sas;
   %let file7=copyfile.sas;
   %let file8=copyfiles.sas;
   %let file9=data2datastep.sas;
   %let file10=deletemacvars.sas;
   %let file11=deletetree.sas;
   %let file12=droplist.sas;
   %let file13=dsnattr.sas;
   %let file14=dsnlist.sas;
   %let file15=endswith.sas;
   %let file16=exist.sas;
   %let file17=fdelete.sas;
   %let file18=fileattribs.sas;
   %let file19=filedate.sas;
   %let file20=fileexist.sas;
   %let file21=filemove.sas;
   %let file22=findfiles.sas;
   %let file23=fixname.sas;
   %let file24=fixsasprogramfiles.sas;
   %let file25=getpath.sas;
   %let file26=getproducts.sas;
   %let file27=listrepofiles.sas;
   %let file28=makeformat.sas;
   %let file29=optionreset.sas;
   %let file30=passinfo.sas;
   %let file31=pathname.sas;
   %let file32=prxmatch.sas;
   %let file33=qcompress.sas;
   %let file34=removemetadata.sas;
   %let file35=renamecol.sas;
   %let file36=renamefile.sas;
   %let file37=renamefiles.sas;
   %let file38=spdefilesize.sas;
   %let file39=splittable.sas;
   %let file40=sysinfo.sas;
   %let file41=today.sas;
   %let file42=translate.sas;
   %let file43=tranwrd.sas;
   %let file44=unpackzip.sas;
   %let file45=unpackzip2.sas;
   %let file46=varlistpattern.sas;
   %let file47=varnumlist.sas;
   %let file48=vartype.sas;
   %let file49=vlabel.sas;
   %let file50=whereami.sas;

   %do i=1 %to &n;
      %let file=&&file&i;
      %let path=&repo/&file;
      %let rc=%sysfunc(filename(filrf,&path));
      %if %sysfunc(fexist(&filrf))=0 %then %do;
         %put ERROR: FAIL &file cannot open &path;
         %let rc=%sysfunc(filename(filrf));
      %end;
      %else %do;
         %let rc=%sysfunc(filename(filrf));
         %check_one(&file,&path)
      %end;
   %end;
%mend check_headers;

%macro check_one(file,path);
   %local filrf rc;
   %let rc=%sysfunc(filename(filrf,&path));

   data _null_;
      infile &filrf truncover lrecl=32767 end=eof;
      length line $32767 header $32767 sig $32767 helpputs $32767 token $32767;
      length fileval parm $64 reason $200;
      length converted saw_macro in_sig saw_help saw_return 8;
      length nparm ntag i p h 8;
      array parms $64 parms1-parms40;
      array tags $64 tags1-tags40;
      retain header sig helpputs converted saw_macro in_sig saw_help saw_return
             nparm ntag;
      retain parms1-parms40 tags1-tags40;
      if _n_=1 then do;
         converted=0; saw_macro=0; in_sig=0; saw_help=0; saw_return=0;
         nparm=0; ntag=0;
      end;

      input line $char32767.;
      line=translate(line,' ','09'x);

      if not saw_macro then do;
         if index(line,'/**') and index(line,'/****')=0 then converted=1;
         header=catx(' ',header,strip(line));
         if prxmatch('/%macro\s+/i', line) then do;
            saw_macro=1;
            in_sig=1;
         end;
      end;

      if in_sig then do;
         sig=catx(' ',sig,strip(line));
         if index(sig,')') then in_sig=0;
      end;

      if not saw_help and prxmatch('/%superq\s*\([^)]+\)\s*=\s*\?/i', line) then
         saw_help=1;
      if saw_help and not saw_return then do;
         if prxmatch('/%put\b/i', line) then helpputs=catx(' ',helpputs,strip(line));
         if prxmatch('/%return\b/i', line) then saw_return=1;
      end;

      if eof then do;
         if not converted then do;
            put "NOTE: NOT CONVERTED &file";
            return;
         end;

         reason='';
         fileval='';
         if prxmatch('/@file\s+(\S+)/i', header) then
            fileval=prxposn(prxparse('/@file\s+(\S+)/i'),1,header);
         if fileval ne "&file" then
            reason=catx('; ',reason,'@file does not match the filename');
         if not prxmatch('/@brief\b/i', header) then
            reason=catx('; ',reason,'missing @brief');

         /* signature parameters */
         nparm=0;
         p=index(sig,'(');
         h=index(sig,')');
         if p=0 or h<=p then
            reason=catx('; ',reason,'could not read the macro signature');
         else do;
            token=substr(sig,p+1,h-p-1);
            /* drop inline comments */
            token=prxchange('s/\/\*.*?\*\///',-1,token);
            do i=1 to countw(token,',');
               parm=scan(token,i,',');
               parm=scan(parm,1,'=');
               parm=strip(parm);
               if parm ne '' then do;
                  nparm+1;
                  parms{nparm}=parm;
               end;
            end;
         end;

         /* @param names */
         ntag=0;
         do i=1 to countw(header,' ');
            if upcase(scan(header,i,' '))='@PARAM' then do;
               parm=scan(header,i+1,' ');
               if substr(parm,1,1)='[' then parm=scan(header,i+2,' ');
               parm=compress(parm,'=');
               if parm ne '' then do;
                  ntag+1;
                  tags{ntag}=parm;
               end;
            end;
         end;

         if ntag ne nparm then
            reason=catx('; ',reason,cats('expected ',nparm,' @param tags, found ',ntag));

         do i=1 to nparm;
            found=0;
            do h=1 to ntag;
               if upcase(parms{i})=upcase(tags{h}) then found=1;
            end;
            if not found then
               reason=catx('; ',reason,cats('missing @param ',parms{i}));
            if not prxmatch(cats('/(^|[^A-Za-z0-9_])',strip(parms{i}),'([^A-Za-z0-9_]|$)/i'), helpputs) then
               reason=catx('; ',reason,cats(parms{i},' missing from ? help %put lines'));
         end;

         if reason='' then put "NOTE: PASS &file";
         else put "ERROR: FAIL &file " reason;
      end;
   run;

   %let rc=%sysfunc(filename(filrf));
%mend check_one;

%check_headers
