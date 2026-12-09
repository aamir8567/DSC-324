/* Simulated rows (n=90) with the variable names used in Assignment_6.sas. */
data churn_main;
  call streaminit(324);
  do i = 1 to 90;
    GENDER = ifc(rand('uniform') < 0.5, 'M', 'F');
    EDUCATION = 2 + floor(5 * rand('uniform'));
    AGE = 20 + floor(50 * rand('uniform'));
    TOT_ACTV_SRV_CNT = 1 + floor(5 * rand('uniform'));
    eta = -2 + 0.04 * AGE - 0.5 * (EDUCATION = 4) + 1.0 * (EDUCATION = 6);
    CHURN = (rand('uniform') < 1 / (1 + exp(-eta)));
    output;
  end;
  drop i eta;
run;

/* As written in Assignment_6.sas: each line overwrites EDUCATION. */
data as_written;
  set churn_main;
  education = (education = 2);
  education = (education = 3);
  education = (education = 4);
  education = (education = 5);
  education = (education = 6);
run;

title "As written: distinct values of EDUCATION after the dummy step";
proc freq data=as_written;
  tables education;
run;

title "As written: model with EDUCATION";
proc logistic data=as_written;
  model CHURN (event='1') = EDUCATION AGE TOT_ACTV_SRV_CNT;
run;

/* Separate dummy variables, as the later predict step already does. */
data fixed;
  set churn_main;
  education2 = (education = 2);
  education3 = (education = 3);
  education4 = (education = 4);
  education5 = (education = 5);
  education6 = (education = 6);
run;

title "Fixed: model with education3-education6 (level 2 is the reference)";
proc logistic data=fixed;
  model CHURN (event='1') = education3 education4 education5 education6 AGE TOT_ACTV_SRV_CNT;
run;
