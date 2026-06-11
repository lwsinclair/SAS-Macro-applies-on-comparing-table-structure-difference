/* Adapted from Compare.sas
   Original: uses get_var_dist macro to compare SASHELP.HEART vs a modified
   version (heart_2) with different variable lengths and labels.
   Adaptation: uses positional macro parameters (SAS-compatible invocation style)
   to work with Jenner's current macro parameter handling. The SELECT statement
   controlling message classification is rewritten as if/else-if for portability.
*/

data heart_2;
length AgeCHDdiag 3 DeathCause $30;
set sashelp.heart(rename=(ageatdeath=Agedeath ageatstart=Agestart));
label sex='Gender';
run;

%macro get_var_dist(data_1, data_2);

proc contents data=&data_1. out=_content(keep=Name Type length label); run;
proc contents data=&data_2. out=_2content(keep=Name Type length label); run;

data comparision;
    merge
        _content(in=in1 rename=(Type=typ1 length=len1 label=lab1))
        _2content(in=in2 rename=(Type=typ2 length=len2 label=lab2));
    by name;
    ds1=1; ds2=1;
    if in1 and not in2 then ds2=0;
    else if in2 and not in1 then ds1=0;
    length MSG $200;
    if ds1=ds2=1 then do;
        if Typ1 ne Typ2 then do;
            ds1=2; ds2=2; MSG=catx(' ','Type1=',typ1,'; Type2=',typ2,';');
        end;
        else if Len1 ne Len2 then do;
            ds1=3; ds2=3; MSG=catx(' ','Length1=',Len1,'; Length2=',Len2,';');
        end;
        else if Lab1 ne Lab2 then do;
            ds1=4; ds2=4; MSG=catx(' ','label1=',lab1,'; label2=',lab2,';');
        end;
    end;
    label
        Name='Column Name'
        ds1='SASHELP.heart'
        ds2='WORK.heart2'
        ;
run;

title 'Compare table structure difference';
proc print data=comparision label noobs;
    var Name;
    var ds1 ds2;
    var msg;
run;

%mend get_var_dist;

options symbolgen mlogic mprint;

%get_var_dist(sashelp.heart, heart_2);
