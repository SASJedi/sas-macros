# sas-macros

## Selected useful macros from my personal SAS macro library

1. Clone this repository to a local path.
2. Add the local path to your SASAUTOS autocall path.
3. Call the macro by name with `?` as the first parameter to get syntax help in the log.

On Linux and UNIX, autocall file names must be lowercase. The files in this repository use lowercase names.

For example:

```sas
%data2datastep(?)
```

Produces help like this in the SAS log:

```
NOTE: DATA2DATASTEP macro help:
NOTE- Purpose: Writes a SAS DATA step that re-creates a data set.
NOTE- Syntax: %DATA2DATASTEP(dsn<,lib,outlib,file,obs,fmt,lbl>)
NOTE- dsn:    Name of the dataset to be converted. Required.
NOTE- lib:    LIBREF of the original dataset. (Optional)
NOTE- outlib: LIBREF for the output dataset. (Optional)
NOTE- file:   Fully qualified filename for DATA step code. (Optional)
NOTE-         Default is create_&outlib._&dsn._data.sas
NOTE-         in the SAS default directory.
NOTE- obs:    Max observations to include the created dataset.
NOTE-         (Optional) Default is MAX (all observations)
NOTE- fmt:    Copy numeric variable formats?
NOTE-         (YES|NO - Optional) Default is YES
NOTE- lbl:    Copy column labels?
NOTE-         (YES|NO - Optional) Default is YES
NOTE- CAVEATS:
NOTE- DATA2DATASTEP generates code and cannot be used in-line.
NOTE- Character formats are ignored.
```

`%macro(?)` prints help and returns without doing the macro's normal work.

Macros with no required inputs still take `?` as the first argument:

```sas
%whereAmI(?)
%sysinfo(?)
%getPath(?)
%passinfo(?)
```

`%passinfo` now has a dummy `help` parameter so `?` can be detected. Call it as `%passinfo()` or `%passinfo(?)`. `%passinfo()` runs the same session report as the old `%passinfo` call.

Further notes for `%data2datastep`:

* Every FORMAT in the original data must have a corresponding INFORMAT of the same name.
* Data set label is automatically re-created.
* Only numeric column formats can be re-created; character column formats are ignored.

To check `?` help for every public macro, run `tests/help_question.sas` with this library on SASAUTOS. That program also fails a help log that contains a Windows drive-letter path, a UNC path, or a backslash used as a path delimiter.

Every public macro uses a Doxygen `/** @file ... **/` header. To check those headers against the macro signature and the `?` help text, set the library folder and run `tests/check_headers.sas`:

```sas
%let repo=~/sas-macro-test;
%include "&repo/tests/check_headers.sas";
```

Files that still use the old header style are reported as `NOTE: NOT CONVERTED`.

To check that `%FixSASProgramFiles` replaces text literally, including `$1` in the replacement, run `tests/fixsasprogramfiles_literal.sas` with this library on SASAUTOS.
