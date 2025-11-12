
********************************************************************************************************************************************************
* 
* MICROBIAL METABOLITES - R01: CHD Risk in SWMHS
*   - By JJ Sep. 2021 
* 
********************************************************************************************************************************************************;


*****************************************************************
* SMWHS
*****************************************************************;
data SMWHS; set m.SMWHS_METAB;
if GENDER=. then delete;  /*n=14*/

RACE=3;

if EDUCATION in (1,2,3,8) then EDU=1;else  /*less than high school*/
if EDUCATION=4 then EDU=2;else             /*completed high school*/
if EDUCATION=5 then EDU=3;else             /*vocational school or some college*/
if EDUCATION=6 then EDU=4;                 /*college or graduate school*/ 

if HX_DIAB=1 or MED_DIAB=1 then HX_MED_DIAB=1;else
if HX_DIAB=9 and MED_DIAB=9 then HX_MED_DIAB=9;else HX_MED_DIAB=0;

if HX_HTN=1 or MED_HTN=1 then HX_MED_HTN=1;else
if HX_HTN=9 and MED_HTN=9 then HX_MED_HTN=9;else HX_MED_HTN=0;

if HX_DYSLIP=1 or MED_DYSLIP=1 then HX_MED_DYSLIP=1;else
if HX_DYSLIP=9 and MED_DYSLIP=9 then HX_MED_DYSLIP=9;else HX_MED_DYSLIP=0;

if FH_CHD=. then FH_CHD=0;       /*n=26*/
if CHS=.    then CHS=33.5125096; /*n=3*/
if hds_base=. then hds_base=24.00; 
if TEA in (.,.M) then TEA=0;          /*n=1*/ 

if SMOKE_STATUS in (0,1)                       then SMOKE4=SMOKE_STATUS;else
if SMOKE_STATUS in (2) and SMOKE_INTENSITY<20  then SMOKE4=2;else
if SMOKE_STATUS in (2) and SMOKE_INTENSITY>=20 then SMOKE4=3;

*OBESITY;  if       BMI<18.5 then OBESITY=1;else 
           if 18.5<=BMI<25 then OBESITY=0;else 
           if 25  <=BMI<30 then OBESITY=2;else
           if 30  <=BMI<999 then OBESITY=3;
*COBESITY; if GENDER=1 and RACE^=3 then do;
               if       WHR<0.90 then COBESITY=0;else 
               if 0.90<=WHR<0.95 then COBESITY=1;else 
               if 0.95<=WHR<1.00 then COBESITY=2;else
               if 1.00<=WHR<999  then COBESITY=3;
           end;else
           if GENDER=1 and RACE=3 then do;
               if       WHR<0.85 then COBESITY=0;else 
               if 0.85<=WHR<0.90 then COBESITY=1;else 
               if 0.90<=WHR<0.95 then COBESITY=2;else
               if 0.95<=WHR<999  then COBESITY=3;
           end;else
           if GENDER=0 then do;
               if       WHR<0.75 then COBESITY=0;else 
               if 0.75<=WHR<0.80 then COBESITY=1;else 
               if 0.80<=WHR<0.85 then COBESITY=2;else
               if 0.85<=WHR<999  then COBESITY=3;
           end;

if GENDER=0 then do;
    if menopaus in (1,0) then MENO=menopaus*1;else if menopaus=. then MENO=0; 
    if HRT=1 then HRT=1; else HRT=0;end;else
if GENDER=1 then do;MENO=8; HRT=8; end;

*** ALCOHOL AND BEVERAGE ***;
if (GENDER=1 and ALC_ETOH=0)     or (GENDER=0 and ALC_ETOH=0) then ALCOHOL3=0;else
if (GENDER=1 and 0<ALC_ETOH<=28) or (GENDER=0 and 0<ALC_ETOH<=14) then ALCOHOL3=1;else
if (GENDER=1 and 28<ALC_ETOH)    or (GENDER=0 and 14<ALC_ETOH) then ALCOHOL3=2;

*** PHYSICAL ACTIVITY ***;  /*proc means data=m.SMWHS_METAB n nmiss mean q1 median q3 min max nolabels;var MET_TOTAL_WK;class GENDER;run;
proc univariate data=m.SMWHS_METAB  noprint;var MET_TOTAL_WK;output out=JJ pctlpts=33 67 pctlpre=MET_TOTAL_WK pctlname=p33 p67;proc print; run; */
   if 0<=MET_TOTAL_WK<=62.65      then PHYSACT_STATUS=0;else 
   if 62.65<MET_TOTAL_WK<=102.267 then PHYSACT_STATUS=1;else 
   if 102.267<MET_TOTAL_WK        then PHYSACT_STATUS=2;

*** Healthy Eating Index ***; /*proc means data=m.SMWHS_METAB n nmiss mean q1 median q3 min max nolabels;var CHS;class GENDER;run;
proc univariate data=m.SMWHS_METAB  noprint;var CHS;output out=JJ pctlpts=33 67 pctlpre=CHS pctlname=p33 p67;proc print; run; */
*HEI10  ;  if          CHS<31.4150  then HEI=0;else 
           if 31.4150<=CHS<35.5001  then HEI=1;else
           if 35.5001<=CHS          then HEI=2;

*** SAMPLE COLLECTION INFORMATION ***;
if fast_hour<8 then FASTED=0;else FASTED=1; 

*** LIPOPROTEIN ***;
NmrChdLipo_Plasma_TPCH_mgdL=tpch;
NmrChdLipo_Plasma_TPTG_mgdL=tptg;
NmrChdLipo_Plasma_LDCH_mgdL=ldch;
NmrChdLipo_Plasma_HDCH_mgdL=hdch;

if NmrChdLipo_Plasma_TPCH_mgdL>240 or NmrChdLipo_Plasma_LDCH_mgdL>160 then BIO_DYSLIP=1;else BIO_DYSLIP=0;

Years_Enroll_DX=CHD_year;

run;  /*598 observations and 1648 variables*/
proc freq data=SMWHS; tables GENDER RACE EDU HX_MED_DIAB DIABETES HYPERTENSION HX_MED_HTN HX_MED_DYSLIP Multi_Vitamin FH_CHD SMOKE_STATUS SMOKE4 OBESITY COBESITY MENO HRT ALCOHOL3 FASTED/list missing;run;
proc means data=SMWHS nmiss mean median min max; var 
                 SMOKE_INTENSITY SMOKE_PACKYRS PackYEar_SMK WAIST HIP WHR BMI ALCOHOL ALC_ETOH PA_MET MET_TOTAL_WK PHYSACT_METS_TOTAL  FAST_HOUR
                 DIET_KCAL KCAL Carbohydrate DIET_CARB DIET_PROTAN DIET_PROTPL DIET_PROT FAT_SAT DIET_SFAT DIET_MFAT DIET_PFAT Fiber DIET_FIBER DIET_MG DIET_CA DIET_SODIUM DIET_POTAS DIET_CHOL
                 FOOD_REDMEAT FOOD_PROCMEAT FOOD_POULTRY FOOD_MEAT FOOD_EGG FOOD_DAIRY FOOD_SWFISH FOOD_FWFISH FOOD_SHELLFISH FOOD_TFISH
                 FOOD_SOY FOOD_FERSOY FOOD_LEGUME AllVeg FOOD_VEG FOOD_CRUCIVEG FOOD_FRUIT FOOD_WHEAT FOOD_WGRAIN FRIED_FOOD FRIED_MEAT TEA
                 DIET_CHOLINEAN DIET_CHOLINEPL DIET_CHOLINE DIET_FCHOLINE DIET_PCHOLINE DIET_BETAINEAN DIET_BETAINEPL DIET_BETAINE 
                 DIET_CARNITINE DIET_TMAAN DIET_TMAPL GI GL HDS_BASE CHS CHS_BASE FOOD_REFINEDGRAIN;run;
proc freq data=SMWHS; tables STATUS*CVD_DEATH HX_MED_DYSLIP*BIO_DYSLIP/list missing;run;
proc freq data=SMWHS;tables STATUS GENDER*SEX RACE STATUS*RACE EDU EDU*EDUCATION INCOME1 HX_MED_DIAB HX_MED_HTN HX_MED_DYSLIP FH_CHD 
                            MENO HRT SMOKE_STATUS SMOKE4 PHYSACT_STATUS ALCOHOL3 OBESITY HEI FASTED /list missing;run;
proc means data=SMWHS n nmiss mean median min max nolabels;var AGE_INTV PHYSACT_METS_TOTAL ALC_ETOH BMI CHS;run;
proc means data=SMWHS n nmiss mean median min max nolabels;var NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL Years_Enroll_DX;run;
proc means data=SMWHS n nmiss mean median min max nolabels;var Years_Enroll_DX;class STATUS;run;


*****************************************************************
* SCCS
*****************************************************************;
data SCCS; set S.SCCS_METAB; 

if Case_Flag=1 then STATUS=1/*case*/;else if Case_Flag=0 then STATUS=2/*control*/;

*** GENERAL INFORMATION ***;
if sex='M' then GENDER=1; else if sex='F' then GENDER=0;

if RaceWhite=0 then RACE=1/*black*/;else
if RaceWhite=1 then RACE=2/*white*/; 

AGE_INTV=Enrollment_Age;

if EDUCATION in (.,8888,9999) then EDUCATION=3; /*unknown=9*/
if EDUCATION in (1,2) then EDU=1;else           /*less than high school*/
if EDUCATION=3 then EDU=2;else                  /*completed high school*/
if EDUCATION in (4,5) then EDU=3;else           /*vocational school or some college*/
if EDUCATION in (6,7,8) then EDU=4;             /*college or graduate school*/ 

if HHIncome in (.,8888,9999) then HHIncome=1;    /*unknown=23*/
if HHIncome in (1)   then INCOME1=1;else         /*Less than $15,000*/
if HHIncome in (2,3) then INCOME1=2;else
if HHIncome in (4,5) then INCOME1=3;            /*>$50,000*/

*** HISTORY OF DISEASE : BrainCancer or Stroke_TIA or Parkinsons or multiple scereosis cases were already excluded ***;
    *HX_DIAB;   if Diabetes=1 or Diabetes_Med=1 then HX_MED_DIAB=1;else HX_MED_DIAB=0; 
    *HX_HTN;    if Hypertension=1 or Hypertension_Med=1 then HX_MED_HTN=1;else HX_MED_HTN=0; 
    *HX_DYSLIP; if HyperChol=1 or HyperChol_Med=1 then HX_MED_DYSLIP=1;else HX_MED_DYSLIP=0;
		        if NmrChdLipo_Plasma_TPCH_mgdL>240 or NmrChdLipo_Plasma_LDCH_mgdL>160 then BIO_DYSLIP=1;else BIO_DYSLIP=0;
    *FAM_CHD;   if Br_MI_Bypass=1 or Mo_MI_Bypass=1 or Fa_MI_Bypass=1 or Si_MI_Bypass=1 then FH_CHD=1;else  FH_CHD=0;

if GENDER=0 then do;
    if Menopause in (1,0) then MENO=Menopause;else if Menopause=. then MENO=1; 
    if HRT_CURRENT=1 then HRT=1; else HRT=0;end;else
if GENDER=1 then do;MENO=8; HRT=8; end;

*** SMOKING ***;  /*proc means data=s.A n nmiss mean median min max nolabels;where SmokingStatus=3;var CigsPerDay;class SEX;run;*/
if SmokingStatus=1 then SMOKE_STATUS=2;else 
if SmokingStatus=2 then SMOKE_STATUS=1;else 
if SmokingStatus=3 then SMOKE_STATUS=0;else SMOKE_STATUS=1 /*unknown=202*/;

if SMOKE_STATUS in (0,1)                  then SMOKE4=SMOKE_STATUS;else
if SMOKE_STATUS in (2) and CigsPerDay<20  then SMOKE4=2;else
if SMOKE_STATUS in (2) and CigsPerDay>=20 then SMOKE4=3;

*** PHYSICAL ACTIVITY ***;  /*proc means data=s.A n nmiss mean q1 median q3 min max nolabels;var TotalActivityMetHr;class SEX;run;
proc univariate data=s.A  noprint;var TotalActivityMetHr;output out=JJ pctlpts=33 67 pctlpre=TotalActivityMetHr pctlname=p33 p67;proc print; run; */
if SEX="M" then do;
   if TotalActivityMetHr^=. then PHYSACT_METS_TOTAL=round(TotalActivityMetHr,0.01);else PHYSACT_METS_TOTAL=16.0857143; 
   if 0<=PHYSACT_METS_TOTAL<=10.3 then PHYSACT_STATUS=0;else 
   if 10.3<PHYSACT_METS_TOTAL<=24.1 then PHYSACT_STATUS=1;else 
   if 24.1<PHYSACT_METS_TOTAL    then PHYSACT_STATUS=2;end;else
if SEX="F" then do;
   if TotalActivityMetHr^=. then PHYSACT_METS_TOTAL=round(TotalActivityMetHr,0.01);else PHYSACT_METS_TOTAL=16.7857143; 
   if 0<=PHYSACT_METS_TOTAL<=10.3 then PHYSACT_STATUS=0;else 
   if 10.3<PHYSACT_METS_TOTAL<=24.1 then PHYSACT_STATUS=1;else 
   if 24.1<PHYSACT_METS_TOTAL    then PHYSACT_STATUS=2;end;

*** ALCOHOL AND BEVERAGE ***;
ALC_DRINK=AlcoholPerDay;/*Number of drinks per day; unknown=18*/ /*proc means data=s.A n nmiss mean q1 median q3 min max nolabels;var AlcoholPerDay;class SEX;run;*/
if SEX="M" and ALC_DRINK=. then ALC_DRINK=0.0880000;
if SEX="F" and ALC_DRINK=. then ALC_DRINK=0;

if (GENDER=1 and ALC_DRINK=0)    or (GENDER=0 and ALC_DRINK=0) then ALCOHOL3=0;else
if (GENDER=1 and 0<ALC_DRINK<=2) or (GENDER=0 and 0<ALC_DRINK<=1) then ALCOHOL3=1;else
if (GENDER=1 and 2<ALC_DRINK)    or (GENDER=0 and 1<ALC_DRINK) then ALCOHOL3=2;

*** OBESITY ***; /*proc means data=s.A n nmiss mean q1 median q3 min max nolabels;var BMI;class SEX;run;*/
if SEX="M" and BMI=. then BMI=27.2692154;
if SEX="F" and BMI=. then BMI=31.0592707;
*OBESITY;  if       BMI<18.5 then OBESITY=1;else 
           if 18.5<=BMI<25   then OBESITY=0;else 
           if 25  <=BMI<30   then OBESITY=2;else
           if 30  <=BMI      then OBESITY=3;

*** Healthy Eating Index ***; /*proc means data=s.A n nmiss mean q1 median q3 min max nolabels;var hei10;class SEX;run;
proc univariate data=s.A  noprint;var hei10;output out=JJ pctlpts=33 67 pctlpre=hei10 pctlname=p33 p67;proc print; run; */
if SEX="M" and hei10=. then hei10=53.4277123;
if SEX="F" and hei10=. then hei10=60.8197030;
*HEI10  ;  if          hei10<51.4607  then HEI=0;else 
           if 51.4607<=hei10<62.6154  then HEI=1;else
           if 62.6154<=hei10          then HEI=2;

*** SAMPLE COLLECTION INFORMATION ***;
if BloodFasting_GE8=1 then FASTED=1;else FASTED=0;
run; /*1194 observations and 1750 variables*/
proc freq data=SCCS;tables STATUS*Case_Flag GENDER*SEX RACE RACE*RaceWhite STATUS*RACE EDU EDU*EDUCATION INCOME1 INCOME1*HHIncome HX_MED_DIAB HX_MED_HTN HX_MED_DYSLIP FH_CHD 
                           FH_CHD*Br_MI_Bypass*Mo_MI_Bypass*Fa_MI_Bypass*Si_MI_Bypass MENO HRT SMOKE_STATUS SMOKE4 PHYSACT_STATUS ALCOHOL3 OBESITY HEI FASTED /list missing;run;
proc means data=SCCS n nmiss mean median min max nolabels;var AGE_INTV PHYSACT_METS_TOTAL ALC_DRINK BMI hei10;run;
proc means data=SCCS n nmiss mean median min max nolabels;var NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL Years_Enroll_DX;run;
proc freq data=SCCS;tables HX_MED_DYSLIP*BIO_DYSLIP/list missing;run;



*****************************************************************************
* SMWHS + SCCS 
*****************************************************************************;
data SMWHS_CHD_METAB; set SMWHS;
keep   SWQ_SHQ SAMPLE_ID PAIR STATUS GENDER RACE EDU INCOME1 SMOKE4 SMOKE_STATUS ALCOHOL3 PHYSACT_STATUS HEI OBESITY HX_MED_DIAB HX_MED_HTN HX_MED_DYSLIP FH_CHD FASTED MENO HRT AGE_INTV BMI log:
       NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL Years_Enroll_DX BIO_DYSLIP;
rename SWQ_SHQ=IDNumber; run; /*598 observations and 1532 variables*/
data SCCS_CHD_METAB; set SCCS;
keep   IDNumber /*SAMPLE_ID*/ PAIR Set_ID STATUS GENDER RACE EDU INCOME1 SMOKE4 SMOKE_STATUS ALCOHOL3 PHYSACT_STATUS HEI OBESITY HX_MED_DIAB HX_MED_HTN HX_MED_DYSLIP FH_CHD FASTED MENO HRT AGE_INTV BMI log:
       NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL Years_Enroll_DX BIO_DYSLIP;
SAMPLE_ID=substr(Set_ID, 22, 3); put SAMPLE_ID=; 
PAIR= SAMPLE_ID*1 +1000; run;    /*1194 observations and 1532 variables*/

data a.SCCS_SMWHS;set SCCS_CHD_METAB SMWHS_CHD_METAB;run; /*1792 observations and 1533 variables*/
proc freq data=a.SCCS_SMWHS;tables STATUS GENDER RACE EDU INCOME1 HX_MED_DIAB HX_MED_HTN HX_MED_DYSLIP BIO_DYSLIP FH_CHD MENO HRT SMOKE_STATUS SMOKE4 PHYSACT_STATUS ALCOHOL3 OBESITY HEI FASTED /list missing;run;
proc means data=a.SCCS_SMWHS n nmiss mean median min max nolabels;var AGE_INTV BMI NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL Years_Enroll_DX;run;



*************************************************************************************************************************************************************************
*
* DATA ANALYSIS - SMWHS + SCCS 
*
*************************************************************************************************************************************************************************;

*****************************************************************************
* Quality Control - coefficient of variation (CV)
*****************************************************************************;
proc freq data=a.QC;tables SAMPLE_ID/list missing;run;

*** POOLED CQV using Expotential values ***;
%macro CQV_EXP_POOLED(DATA);
%do i=1 %to 1503;
data &DATA; set a.QC; exp&i.=exp(log&i.);
if SAMPLE_ID in ("SH99089","SH99090","SH99091","SH99092","SH99093","SH99094") then STUDY=2;else 
if SAMPLE_ID in ("SW88465","SW88466","SW88467","SW88468","SW88469","SW88470") then STUDY=1;else STUDY=0;run;
proc means data=QC N mean std median Q1 Q3;var  exp&i.;output Out=OutStat mean=mean STD=std MEDIAN=median Q1=Q1 Q3=Q3;run;
     data QUARTILE; set OutStat;
     QCV=((Q3-Q1)/median)*100;       /*Quartile based Coefficient of Variation*/
     CQV=((Q3-Q1)/(Q3+Q1))*100;run;  /*Coefficient of Quartile Variation*/
data QUARTILE; length METAB $8.;set QUARTILE;METAB="exp&i.";run;
proc append data=QUARTILE base=CQV_EXP_POOLED force; run; 
proc delete data= OutStat QUARTILE QC;run; %end;
%mend CQV_EXP_POOLED;
%CQV_EXP_POOLED(QC);

*** POOLED CQV using Log-transformed values ***;
%macro CQV_LOG_POOLED(DATA);
%do i=1 %to 1503;
data QC; set a.QC; 
if SAMPLE_ID in ("SH99089","SH99090","SH99091","SH99092","SH99093","SH99094") then STUDY=2;else 
if SAMPLE_ID in ("SW88465","SW88466","SW88467","SW88468","SW88469","SW88470") then STUDY=1;else STUDY=0;run;
proc means data=QC N mean std median Q1 Q3;var  log&i.;output Out=OutStat mean=mean STD=std MEDIAN=median Q1=Q1 Q3=Q3;run;
     data QUARTILE; set OutStat;
     QCV=((Q3-Q1)/median)*100;
     CQV=((Q3-Q1)/(Q3+Q1))*100;run;
data QUARTILE; length METAB $8.;set QUARTILE;METAB="log&i.";run;
proc append data=QUARTILE base=CQV_LOG_POOLED force; run; 
proc delete data= OutStat QUARTILE QC;run; %end;
%mend CQV_LOG_POOLED;
%CQV_LOG_POOLED(QC);

*** BATCH INFORMATION ***;
proc freq data=c.SAMPLE_METADATA ;tables NEG*POLAR*POS_EARLY*POS_LATE/list missing;run;
data SAMPLE_METADATA; set c.SAMPLE_METADATA ;

  if NEG=209637 and POLAR=209629 and POS_EARLY=209645 and POS_LATE=209653 then BATCH=1;else
  if NEG=209931 and POLAR=209923 and POS_EARLY=209934 and POS_LATE=209947 then BATCH=2;else
  if NEG=209931 and POLAR=209923 and POS_EARLY=211504 and POS_LATE=209947 then BATCH=3;else
  if NEG=210282 and POLAR=210274 and POS_EARLY=210290 and POS_LATE=210298 then BATCH=4;else
  if NEG=210593 and POLAR=210585 and POS_EARLY=210601 and POS_LATE=210609 then BATCH=5;else
  if NEG=210593 and POLAR=210585 and POS_EARLY=210601 and POS_LATE=211506 then BATCH=6;else
  if NEG=210593 and POLAR=211513 and POS_EARLY=210601 and POS_LATE=210609 then BATCH=7;else
  if NEG=210847 and POLAR=210836 and POS_EARLY=210870 and POS_LATE=210881 then BATCH=8;else
  if NEG=211321 and POLAR=211313 and POS_EARLY=211329 and POS_LATE=211337 then BATCH=9;else
  if NEG=211321 and POLAR=212153 and POS_EARLY=211329 and POS_LATE=211337 then BATCH=10;else
  if NEG=211812 and POLAR=211808 and POS_EARLY=211816 and POS_LATE=211820 then BATCH=11;

if PARENT_SAMPLE_NAME in ("VAND-06743","VAND-06744","VAND-06829","VAND-06830","VAND-06897","VAND-06898","VAND-07053","VAND-07054","VAND-07103","VAND-07104",
"VAND-07161","VAND-07162","VAND-07315","VAND-07316","VAND-07419","VAND-07420","VAND-07477","VAND-07478","VAND-07565","VAND-07566","VAND-07635","VAND-07636",
"VAND-07761","VAND-07762","VAND-07817","VAND-07818","VAND-08025","VAND-08026","VAND-08133","VAND-08134","VAND-08177","VAND-08178","VAND-08351","VAND-08352",
"VAND-08403","VAND-08404","VAND-08471","VAND-08472") then QC=1;else QC=0;
run;
proc freq data=SAMPLE_METADATA ;tables BATCH*NEG*POLAR*POS_EARLY*POS_LATE QC/list missing;run;
proc freq data=SAMPLE_METADATA ;where QC=1;tables QC*BATCH/list missing;run;



**************************************************************************************************************************************************************************
*
* DATA ANALYSIS - DISCOVERY STAGE 
*
**************************************************************************************************************************************************************************;

*********************************************************************************
* Table 1. Baseline characteristics
*********************************************************************************;
%macro T1(STRATA);
proc means data=&DATA n nmiss mean std median nolabels;where &STRATA;var AGE_INTV BMI Years_Enroll_DX ;class STATUS;run;
proc ttest data=&DATA plots=none;where &STRATA; var AGE_INTV BMI ;class STATUS;run;quit;
proc freq data=&DATA;where &STRATA;tables (GENDER EDU INCOME1 OBESITY SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI HX_MED_DIAB HX_MED_HTN HX_MED_DYSLIP BIO_DYSLIP FH_CHD FASTED)*STATUS/chisq;run;
proc freq data=&DATA;where &STRATA and GENDER=0;tables (MENO)*STATUS/chisq;run;
%mend T1;
%let DATA=a.SCCS_SMWHS;
%T1(RACE in (1,2,3)); 
%T1(RACE in (3)); %T1(RACE in (1)); %T1(RACE in (2)); 


*********************************************************************************
* Table 2. Association of microbial metaboites with risk of CHD 
*********************************************************************************;

***** METABOLITES - STANDARDIZATION *****;
proc standard data=a.SCCS_SMWHS out=SCCS_SMWHS_STD mean=0 std=1; var log:; run;
proc means data=SCCS_SMWHS_STD n nmiss mean std skewness nolabels;  var log:; run;

***** CONDITIONAL LOGISTIC *****;
%macro OR(STRATA);
%do i=1 %to 1503;
ods output OddsRatios=OR1 ParameterEstimates=Pvar1;
proc logistic data=&DATA; where &STRATA;class &COVAR_CAT/param=ref ref=first;
              model STATUS(event='1')= log&i. &COVAR_CAT &COVAR_CON &GLU; 
              strata PAIR; run;quit;
data OR;  length Effect $35.; set OR1; keep Effect OddsRatioEst LowerCL UpperCL; where Effect contains 'log'; run;
data temp;format STRATA $50. COVAR_CAT $90. COVAR_CON $90. GLU $15.; STRATA="&STRATA";COVAR_CAT="&COVAR_CAT";COVAR_CON="&COVAR_CON"; GLU="&GLU";run;
data Pvar; length Effect $35.; set Pvar1(rename=(Variable=Effect)); keep Effect ProbChiSq; where Effect contains 'log'; run;
data OR_RAWP; merge OR Pvar temp;run;
proc append data=OR_RAWP base=OR_CHD force; run; 
proc delete data= OR1 Pvar1 OR Pvar temp OR_RAWP;run; %end; 
%mend OR;
%let DATA=SCCS_SMWHS_STD;
/*MODEL1*/
     %let COVAR_CAT= /*GENDER FASTED*/; %let COVAR_CON= AGE_INTV ; %let GLU= ;  %OR(RACE in (1,2,3));
     %let COVAR_CAT= /*GENDER FASTED*/; %let COVAR_CON= AGE_INTV ; %let GLU= ;  %OR(RACE in (1));
     %let COVAR_CAT= /*GENDER FASTED*/; %let COVAR_CON= AGE_INTV ; %let GLU= ;  %OR(RACE in (2));
     %let COVAR_CAT= /*GENDER FASTED*/; %let COVAR_CON= AGE_INTV ; %let GLU= ;  %OR(RACE in (3));
/*MODEL2*/
     /*TOTAL*/ %let COVAR_CAT= /*GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %OR(RACE in (1,2,3));
     /*BLACK*/ %let COVAR_CAT= /*GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %OR(RACE in (1));
     /*WHITE*/ %let COVAR_CAT= /*GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %OR(RACE in (2));
     /*CHINA*/ %let COVAR_CAT= /*GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %OR(RACE in (3));
     /*TIME<5*/   %let COVAR_CAT= /*GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %OR(TIME_INTERVAL<5);
     /*TIME5-10*/ %let COVAR_CAT= /*GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %OR(5<=TIME_INTERVAL<=10);
     /*TIME>10*/  %let COVAR_CAT= /*GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %OR(10<TIME_INTERVAL);
data r.OR_ALL_M1 r.OR_BLACK_M1 r.OR_WHITE_M1 r.OR_CHINA_M1 r.OR_ALL_M2 r.OR_BLACK_M2 r.OR_WHITE_M2 r.OR_CHINA_M2; set OR_CHD;
if STRATA in ("RACE in (1,2,3)") and COVAR_CAT in (" ") then output r.OR_ALL_M1;else
if STRATA in ("RACE in (1)")     and COVAR_CAT in (" ") then output r.OR_BLACK_M1;else
if STRATA in ("RACE in (2)")     and COVAR_CAT in (" ") then output r.OR_WHITE_M1;else 
if STRATA in ("RACE in (3)")     and COVAR_CAT in (" ") then output r.OR_CHINA_M1;else

if STRATA in ("RACE in (1,2,3)") and COVAR_CAT not in (" ") then output r.OR_ALL_M2;else
if STRATA in ("RACE in (1)")     and COVAR_CAT not in (" ") then output r.OR_BLACK_M2;else
if STRATA in ("RACE in (2)")     and COVAR_CAT not in (" ") then output r.OR_WHITE_M2;else 
if STRATA in ("RACE in (3)")     and COVAR_CAT not in (" ") then output r.OR_CHINA_M2;else

if STRATA in ("TIME_INTERVAL<5")      then output r.OR_TIME5_M2;else
if STRATA in ("5<=TIME_INTERVAL<=10") then output r.OR_TIME10_M2;else 
if STRATA in ("10<TIME_INTERVAL")     then output r.OR_TIME15_M2;
run;

***** UNCONDITIONAL LOGISTIC *****;
%macro UNCON_OR(STRATA);
%do i=1 %to 1503;
ods output OddsRatios=OR1 ParameterEstimates=Pvar1;
proc logistic data=&DATA; where &STRATA;class &COVAR_CAT/param=ref ref=first;
              model STATUS(event='1')= log&i. &COVAR_CAT &COVAR_CON &GLU; 
              /*strata PAIR;*/ run;quit;
data OR;  length Effect $35.; set OR1; keep Effect OddsRatioEst LowerCL UpperCL; where Effect contains 'log'; run;
data temp;format STRATA $50. COVAR_CAT $90. COVAR_CON $90. GLU $15.; STRATA="&STRATA";COVAR_CAT="&COVAR_CAT";COVAR_CON="&COVAR_CON"; GLU="&GLU";run;
data Pvar; length Effect $35.; set Pvar1(rename=(Variable=Effect)); keep Effect ProbChiSq; where Effect contains 'log'; run;
data OR_RAWP; merge OR Pvar temp;run;
proc append data=OR_RAWP base=OR_CHD force; run; 
proc delete data= OR1 Pvar1 OR Pvar temp OR_RAWP;run; %end;
%mend UNCON_OR;
%let DATA=SCCS_SMWHS_STD;
proc freq data=SCCS_SMWHS_STD;tables RACE GENDER FASTED HX_MED_DIAB HX_MED_HTN HX_MED_DYSLIP BIO_DYSLIP/list missing;run; 
/*NONDM*/ %let COVAR_CAT= GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %UNCON_OR(HX_MED_DIAB in (0)); 
/*DM*/    %let COVAR_CAT= GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %UNCON_OR(HX_MED_DIAB in (1)); 
/*NOHTN*/ %let COVAR_CAT= GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %UNCON_OR(HX_MED_HTN in (0)); 
/*HTN*/   %let COVAR_CAT= GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %UNCON_OR(HX_MED_HTN in (1)); 
/*NODYS*/ %let COVAR_CAT= GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %UNCON_OR(HX_MED_DYSLIP in (0)); 
/*DYS*/   %let COVAR_CAT= GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %UNCON_OR(HX_MED_DYSLIP in (1)); 
/*NODYS*/ %let COVAR_CAT= GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %UNCON_OR(BIO_DYSLIP in (0)); 
/*DYS*/   %let COVAR_CAT= GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; %UNCON_OR(BIO_DYSLIP in (1)); 
data r.OR_NONDM r.OR_DM r.OR_NONHTN r.OR_HTN r.OR_NONDYS r.OR_DYS r.OR_NONDYS_BIO r.OR_DYS_BIO; set OR_CHD;
if STRATA in ("HX_MED_DIAB in (0)") then output r.OR_NONDM;else
if STRATA in ("HX_MED_DIAB in (1)") then output r.OR_DM;else
if STRATA in ("HX_MED_HTN in (0)")  then output r.OR_NONHTN;else 
if STRATA in ("HX_MED_HTN in (1)")  then output r.OR_HTN;else
if STRATA in ("HX_MED_DYSLIP in (0)") then output r.OR_NONDYS;else
if STRATA in ("HX_MED_DYSLIP in (1)") then output r.OR_DYS;else
if STRATA in ("BIO_DYSLIP in (0)")  then output r.OR_NONDYS_BIO;else 
if STRATA in ("BIO_DYSLIP in (1)")  then output r.OR_DYS_BIO;
run;

%macro FDR(DATA,SURF);
data &DATA (rename=(ProbChiSq=RAW_P)); set r.&DATA;
if MM in (1,2);
put ProbChiSq pvalue10.8; 
proc sort; by RAW_P; 
proc multtest pdata=&DATA FDR ADAPTIVEFDR DEPENDENTFDR PFDR out=&DATA._MULTEST;run;
data &DATA._MULTEST;set &DATA._MULTEST;
rename OddsRatioEst=OR_&SURF. LowerCL=LCL_&SURF. UpperCL=UCL_&SURF. RAW_P=RAW_P_&SURF. afdr_p=afdr_p_&SURF. dfdr_p=dfdr_p_&SURF. fdr_p=fdr_p_&SURF. pfdr_p=pfdr_p_&SURF.;
proc sort data=&DATA._MULTEST;by Effect;run;
%mend FDR;
%FDR(OR_ALL_M1,A);  %FDR(OR_BLACK_M1,B);%FDR(OR_WHITE_M1,W); %FDR(OR_CHINA_M1,C); 
%FDR(OR_ALL_M2,A);  %FDR(OR_BLACK_M2,B);%FDR(OR_WHITE_M2,W); %FDR(OR_CHINA_M2,C);
%FDR(OR_NONDM,NDM); %FDR(OR_DM,DM);
%FDR(OR_NONHTN,NHTN); %FDR(OR_HTN,HTN); 
%FDR(OR_NONDYS,NDYS); %FDR(OR_DYS,DYS);
%FDR(OR_TIME5_M2,T5);
%FDR(OR_TIME10_M2,T10); 
%FDR(OR_TIME15_M2,T15);


*** SIGNIFICANT GUT-MICROBIAL METABOLITES ***;
%macro FDR_SIG(DATA);
data &DATA (rename=(ProbChiSq=RAW_P)); set r.&DATA;
if MM in (1,2);
put ProbChiSq pvalue10.8; 
proc sort; by RAW_P; 
proc multtest pdata=&DATA FDR ADAPTIVEFDR DEPENDENTFDR PFDR out=&DATA._MULTEST;run;
data &DATA._MULTEST_SIG;set &DATA._MULTEST;
if afdr_p<0.10 or (RAW_P<0.05 and OddsRatioEst>=1.5) or (RAW_P<0.05 and OddsRatioEst<=0.5);run;
proc sort data=&DATA._MULTEST_SIG;by Effect;run;
%mend FDR_SIG;
%FDR_SIG(OR_ALL_M1);  %FDR_SIG(OR_BLACK_M1); %FDR_SIG(OR_WHITE_M1); %FDR_SIG(OR_CHINA_M1); 
%FDR_SIG(OR_ALL_M2);  %FDR_SIG(OR_BLACK_M2); %FDR_SIG(OR_WHITE_M2); %FDR_SIG(OR_CHINA_M2);
%FDR_SIG(OR_NONDM); %FDR_SIG(OR_DM);
%FDR_SIG(OR_NONHTN); %FDR_SIG(OR_HTN); 
%FDR_SIG(OR_NONDYS); %FDR_SIG(OR_DYS);
%FDR_SIG(OR_TIME5_M2);
%FDR_SIG(OR_TIME10_M2); 
%FDR_SIG(OR_TIME15_M2);

data ALL_SIG_METAB; merge 
OR_ALL_M1_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_BLACK_M1_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_WHITE_M1_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_CHINA_M1_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)

OR_ALL_M2_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_BLACK_M2_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_WHITE_M2_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_CHINA_M2_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)

OR_NONDM_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_DM_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)

OR_NONHTN_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_HTN_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)

OR_NONDYS_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_DYS_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)

OR_TIME5_M2_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_TIME10_M2_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p)
OR_TIME15_M2_MULTEST_SIG (drop= OddsRatioEst--GLU afdr_p--pfdr_p);by Effect;

if Effect="log583" then delete; /*oxypurinol: no available data for Time interval >10 yrs*/
run; 

***** Monte Carlo simulation *****;
%macro SIMULATE(METAB);
proc logistic data=SCCS_SMWHS_STD; where RACE in (1,2,3);class EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI/param=ref ref=first;
              model STATUS(event='1')= &METAB EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI AGE_INTV BMI; 
              strata PAIR;
Estimate 'Metabolite' &METAB 1 /adjust=simulate seed=2052015;
run;quit;
%mend SIMULATE;
%SIMULATE(log127);%SIMULATE(log90);%SIMULATE(log650);%SIMULATE(log14);%SIMULATE(log101);%SIMULATE(log88);%SIMULATE(log98);
%SIMULATE(log289);%SIMULATE(log137);%SIMULATE(log56);%SIMULATE(log235);%SIMULATE(log131);%SIMULATE(log53);%SIMULATE(log102);
%SIMULATE(log170);%SIMULATE(log97);%SIMULATE(log31);%SIMULATE(log274);%SIMULATE(log1273);%SIMULATE(log25);%SIMULATE(log336);
%SIMULATE(log181);%SIMULATE(log345);%SIMULATE(log617);%SIMULATE(log349);%SIMULATE(log215);%SIMULATE(log219);%SIMULATE(log472);
%SIMULATE(log62);%SIMULATE(log1383);%SIMULATE(log138);%SIMULATE(log52);%SIMULATE(log132);%SIMULATE(log285);%SIMULATE(log12);
%SIMULATE(log1127);%SIMULATE(log227);%SIMULATE(log89);%SIMULATE(log645);%SIMULATE(log265);%SIMULATE(log96);%SIMULATE(log481);
%SIMULATE(log908);%SIMULATE(log1177);%SIMULATE(log38);%SIMULATE(log164);%SIMULATE(log520);%SIMULATE(log92);%SIMULATE(log892);
%SIMULATE(log886);%SIMULATE(log412);%SIMULATE(log534);%SIMULATE(log99);%SIMULATE(log10);%SIMULATE(log365);%SIMULATE(log114);
%SIMULATE(log337);%SIMULATE(log182);%SIMULATE(log2);%SIMULATE(log74);%SIMULATE(log1012);%SIMULATE(log70);%SIMULATE(log817);
%SIMULATE(log697);%SIMULATE(log1072);%SIMULATE(log45);%SIMULATE(log393);%SIMULATE(log169);%SIMULATE(log122);%SIMULATE(log71);
%SIMULATE(log556);%SIMULATE(log563);%SIMULATE(log717);
