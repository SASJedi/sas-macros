/***************************************************************************
  tests/run_bugfix_tests.sas
  Run the bug-fix tests. Upload this file and the four tests it includes
  to the folder named by testdir.

  Assumes this library is already on the SASAUTOS autocall path.
 ***************************************************************************/

%let testdir=~/bugfix-tests;

%include "&testdir/benchmarkparse_append_help.sas";
%include "&testdir/filemove_message.sas";
%include "&testdir/renamefiles_sub.sas";
%include "&testdir/copyfiles_members.sas";
