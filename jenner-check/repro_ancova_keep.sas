/* Simulated stand-in for fas_hba1c_null: 24 subjects, 3 arms, baseline and week-12 HbA1c */
data fas_hba1c_null;
  length actarmcd $1;
  do i=1 to 24;
    if i<=8 then actarmcd='A'; else if i<=16 then actarmcd='C'; else actarmcd='D';
    lbstresn=8.0+mod(i*3,7)*0.15;
    lbstresn_12=lbstresn+ifn(actarmcd='A',-0.6,ifn(actarmcd='C',-0.9,-0.1))+0.08*mod(i*5,7)-0.2;
    output;
  end;
  drop i;
run;

/* As written in the ANCOVA macro: KEEP lists lbstresn and t&var only */
%macro as_written(data=,var=);
data temp_x0; set &data; x=0; run;
proc transreg maxiter=0 nozeroconstant detail ss2 data=temp_x0;
   model boxcox(&var) = identity(x);
   output out=temp_bc;
run;
data trans_bc;
merge &data temp_bc;
keep actarmcd lbstresn t&var;
run;
proc sort data=trans_bc; by actarmcd; run;
title "As written: KEEP without &var";
proc reg data=trans_bc;
	model &var=lbstresn;
	by actarmcd;
run;
%mend as_written;

/* Same steps with &var added to KEEP */
%macro with_var_kept(data=,var=);
data temp_x0; set &data; x=0; run;
proc transreg maxiter=0 nozeroconstant detail ss2 data=temp_x0;
   model boxcox(&var) = identity(x);
   output out=temp_bc;
run;
data trans_bc;
merge &data temp_bc;
keep actarmcd lbstresn &var t&var;
run;
proc sort data=trans_bc; by actarmcd; run;
title "With &var kept";
proc reg data=trans_bc;
	model &var=lbstresn;
	by actarmcd;
run;
%mend with_var_kept;

%as_written(data=fas_hba1c_null,var=lbstresn_12)
%with_var_kept(data=fas_hba1c_null,var=lbstresn_12)
