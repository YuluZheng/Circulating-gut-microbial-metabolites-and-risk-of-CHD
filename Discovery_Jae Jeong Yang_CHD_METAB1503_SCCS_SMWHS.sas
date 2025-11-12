
********************************************************************************************************************************************************
* 
* MICROBIAL METABOLITES 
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
* METABOLITES SELECTION & PREDICTION : USING ALL 1503 METABOLITES IN METABOLON PLATFORMS
*
*************************************************************************************************************************************************************************;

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
%macro FDR_ALL(DATA,SURF);
data &DATA (rename=(ProbChiSq=RAW_P)); set r.&DATA;
put ProbChiSq pvalue10.8; 
proc sort; by RAW_P; 
proc multtest pdata=&DATA ADAPTIVEFDR FDR out=&DATA._ALL;run;
data &DATA._ALL;set &DATA._ALL;
rename OddsRatioEst=OR_&SURF. LowerCL=LCL_&SURF. UpperCL=UCL_&SURF. RAW_P=RAW_P_&SURF. afdr_p=afdr_p_&SURF. fdr_p=fdr_p_&SURF.;
proc sort data=&DATA._ALL;by Effect;run;
%mend FDR_ALL;
%FDR_ALL(OR_ALL_M1,A);  %FDR_ALL(OR_BLACK_M1,B);%FDR_ALL(OR_WHITE_M1,W); %FDR_ALL(OR_CHINA_M1,C); 
%FDR_ALL(OR_ALL_M2,A);  %FDR_ALL(OR_BLACK_M2,B);%FDR_ALL(OR_WHITE_M2,W); %FDR_ALL(OR_CHINA_M2,C);
%FDR_ALL(OR_NONDM,NDM); %FDR_ALL(OR_DM,DM);
%FDR_ALL(OR_NONHTN,NHTN); %FDR_ALL(OR_HTN,HTN); 
%FDR_ALL(OR_NONDYS,NDYS); %FDR_ALL(OR_DYS,DYS);
%FDR(OR_TIME5_M2,T5);
%FDR(OR_TIME10_M2,T10); 
%FDR(OR_TIME15_M2,T15);



********************************************************
* PROC GLMSELECT: ELASTICNET 10-FOLD VALIDATION
********************************************************;
%macro GLMSELECTELASTICNET(DATA);
proc glmselect data=a.&DATA;
               class  GENDER FASTED RACE;
               model CHD = log: GENDER FASTED RACE AGE_INTV/
               selection = ELASTICNET(stop=CV)
               CVMETHOD=RANDOM(10) cvDetails=all;
			   ods output ParameterEstimates=r.&DATA._ELAST10;run;
%mend GLMSELECTELASTICNET;
/*FDR<0.05*/  %GLMSELECTELASTICNET(FDR);
/*rawP<0.05*/ %GLMSELECTELASTICNET(RAWP);
/*ALL 1503*/  %GLMSELECTELASTICNET(ALL);


***********************************************************************************************************************************************
*
* MET SCORES & RISK PREDICTION
*
************************************************************************************************************************************************;
/*ELASTIC10-aFDR*/proc print data=r.FDR_ELAST10; var Effect Estimate;run;
                                 /*Obs    Effect         Estimate
                                    1    Interce        0.500000
                                    2    log51          0.007846
                                    3    log88         -0.000242
                                    4    log127        -0.006534
                                    5    log251        -0.033534
                                    6    log418        -0.013632
                                    7    log476         0.003642
                                    8    log477         0.002057
                                    9    log650         0.007153
                                   10    log663         0.014585
                                   11    log721         0.009301
                                   12    log1176        0.002664
                                   13    log1235       -0.006666
                                   14    log1259        0.012229
                                   15    log1262        0.008800
                                   16    log1436        0.013763
                                   17    log1439        0.001478*/
/*ELASTIC10-rawP*/proc print data=r.RAWP_ELAST10; var Effect Estimate;run;
                                 /*   Obs    Effect         Estimate
                                    1    Interce        0.500000
                                    2    log51          0.010413
                                    3    log88         -0.002557
                                    4    log127        -0.008501
                                    5    log251        -0.029817
                                    6    log418        -0.013650
                                    7    log476         0.004890
                                    8    log477         0.003588
                                    9    log650         0.008062
                                   10    log663         0.015318
                                   11    log693         0.001643
                                   12    log721         0.010106
                                   13    log860         0.002116
                                   14    log1176        0.004245
                                   15    log1235       -0.007962
                                   16    log1259        0.011960
                                   17    log1262        0.008484
                                   18    log1433        0.001524
                                   19    log1436        0.013800
                                   20    log1439        0.003591*/
/*ELASTIC10-all*/proc print data=r.ALL_ELAST10; var Effect Estimate;run;
                                 /* Obs    Effect         Estimate
                                    1    Interce        0.500000
                                    2    log51          0.011527
                                    3    log88         -0.003943
                                    4    log127        -0.009281
                                    5    log251        -0.033213
                                    6    log418        -0.015274
                                    7    log476         0.005811
                                    8    log477         0.003175
                                    9    log650         0.009522
                                   10    log663         0.015400
                                   11    log692         0.002073
                                   12    log693         0.002966
                                   13    log718         0.000625
                                   14    log721         0.012116
                                   15    log860         0.002603
                                   16    log1176        0.005137
                                   17    log1235       -0.009033
                                   18    log1259        0.013269
                                   19    log1262        0.009294
                                   20    log1433        0.002256
                                   21    log1436        0.013493
                                   22    log1439        0.004628*/



***************************************
* CALCULATING MET-SCORES 
***************************************;
***** METABOLITES - STANDARDIZATION *****;
proc standard data=a.SCCS_SMWHS out=SCCS_SMWHS_STD mean=0 std=1; var log:; run;
proc means data=SCCS_SMWHS_STD n nmiss mean std skewness nolabels;  var log:; run;
data ALL; set SCCS_SMWHS_STD;if STATUS=2 then CHD=0;else if STATUS=1 then CHD=1;run; /*1792 observations and 1535 variables*/proc freq;tables STATUS*CHD/list missing;run;
data MET_SCORE; set ALL;
ELAST10_FDR=   log51      *    0.007846
             + log88      *   -0.000242
             + log127     *   -0.006534
             + log251     *   -0.033534
             + log418     *   -0.013632
             + log476     *    0.003642
             + log477     *    0.002057
             + log650     *    0.007153
             + log663     *    0.014585
             + log721     *    0.009301
             + log1176    *    0.002664
             + log1235    *   -0.006666
             + log1259    *    0.012229
             + log1262    *    0.008800
             + log1436    *    0.013763
             + log1439    *    0.001478;
ELAST10_RAWP=   log51     *     0.010413
             +  log88     *    -0.002557
             +  log127    *    -0.008501
             +  log251    *    -0.029817
             +  log418    *    -0.013650
             +  log476    *     0.004890
             +  log477    *     0.003588
             +  log650    *     0.008062
             +  log663    *     0.015318
             +  log693    *     0.001643
             +  log721    *     0.010106
             +  log860    *     0.002116
             +  log1176   *     0.004245
             +  log1235   *    -0.007962
             +  log1259   *     0.011960
             +  log1262   *     0.008484
             +  log1433   *     0.001524
             +  log1436   *     0.013800
             +  log1439   *     0.003591;
ELAST10_ALL=    log51     *     0.011527
             +  log88     *    -0.003943
             +  log127    *    -0.009281
             +  log251    *    -0.033213
             +  log418    *    -0.015274
             +  log476    *     0.005811
             +  log477    *     0.003175
             +  log650    *     0.009522
             +  log663    *     0.015400
             +  log692    *     0.002073
             +  log693    *     0.002966
             +  log718    *     0.000625
             +  log721    *     0.012116
             +  log860    *     0.002603
             +  log1176   *     0.005137
             +  log1235   *    -0.009033
             +  log1259   *     0.013269
             +  log1262   *     0.009294
             +  log1433   *     0.002256
             +  log1436   *     0.013493
             +  log1439   *     0.004628;
run; /*1792 observations and 1538 variables*/
proc means data=MET_SCORE n nmiss mean STD median min max; var ELAST10_FDR ELAST10_RAWP ELAST10_ALL;run;

*** MET SCORE CATEGORIZATION ***;
data MET_SCORE2; set MET_SCORE;run;
%macro GROUP(var);
proc univariate data=&DATA noprint;where STATUS=2/*control*/;var &var;output out=JJ pctlpts=25 50 75 13 38 63 88 pctlpre=&var pctlname=p25 p75 p50 p13 p38 p63 p88; run;
data &DATA; set &DATA; 
     if _n_=1 then set JJ;
if           &var<&var.p25 then do; &var.Q4ALL=0; &var.QM4ALL=&var.p13; output; end;else
if &var.p25=<&var<&var.p50 then do; &var.Q4ALL=1; &var.QM4ALL=&var.p38; output; end;else
if &var.p50=<&var<&var.p75 then do; &var.Q4ALL=2; &var.QM4ALL=&var.p63; output; end;else
if &var.p75=<&var          then do; &var.Q4ALL=3; &var.QM4ALL=&var.p88; output; end;
drop &var.p10 &var.p20 &var.p30 &var.p40 &var.p50 &var.p60 &var.p70 &var.p80 &var.p90 &var.p25 &var.p75 &var.p13 &var.p38 &var.p63 &var.p88; run;
proc freq data=&DATA; tables &var.Q4ALL*&var.QM4ALL/list missing;run;
proc delete data=JJ;run;
proc freq data=&DATA;tables &var.Q4ALL /list missing;run;
%mend GROUP;
%let data=MET_SCORE2; %GROUP(ELAST10_FDR); %GROUP(ELAST10_RAWP); %GROUP(ELAST10_ALL); 
data a.MET_SCORE; set MET_SCORE2;run; 
     

*********************************************************************************
* Table 1. Baseline characteristics
*********************************************************************************;
%macro T1(STRATA);
proc means data=&DATA n nmiss mean std median nolabels;where &STRATA;var AGE_INTV BMI Years_Enroll_DX ;class STATUS;run;
proc ttest data=&DATA plots=none;where &STRATA; var AGE_INTV BMI ;class STATUS;run;quit;
proc freq data=&DATA;where &STRATA;tables (GENDER EDU INCOME1 OBESITY SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI HX_MED_DIAB HX_MED_HTN HX_MED_DYSLIP BIO_DYSLIP )*STATUS/chisq;run;
%mend T1;
%let DATA=a.MET_SCORE;
%T1(RACE in (1,2,3)); 
%T1(RACE in (3)); %T1(RACE in (1)); %T1(RACE in (2)); 


*********************************************************************************
* Tables 3-5. Association of Metabolite Scores and risk of CHD
*********************************************************************************;
proc standard data=a.MET_SCORE out=MET_SCORE2_STD mean=0 std=1;     var ELAST10_FDR ELAST10_RAWP ELAST10_ALL; run;
proc means data=MET_SCORE2_STD n nmiss mean std skewness nolabels;  var ELAST10_FDR ELAST10_RAWP ELAST10_ALL; run;
%macro OR_METS(VAR);
proc freq data=&DATA; where &STRATA; tables &var.Q4ALL*STATUS/chisq;title "&STRATA";run;
proc logistic data=&DATA; where &STRATA;class &var.Q4ALL &COVAR_CAT/param=ref ref=first;
              model CHD(event='1')= &var.Q4ALL &COVAR_CAT &COVAR_CON &GLU; 
              strata PAIR; run;
proc logistic data=&DATA; where &STRATA;class &COVAR_CAT/param=ref ref=first;
              model CHD(event='1')= &var.Q4ALL &COVAR_CAT &COVAR_CON &GLU; 
              strata PAIR; run;
proc logistic data=&DATA; where &STRATA;class &COVAR_CAT/param=ref ref=first;
              model CHD(event='1')= &var &COVAR_CAT &COVAR_CON &GLU; 
              strata PAIR; run;
%mend OR_METS;
%let DATA=MET_SCORE2_STD;
%let STRATA = RACE in (1,2,3);
/*MODEL1*/ %let COVAR_CAT= /*RACE GENDER FASTED*/; %let COVAR_CON= AGE_INTV ; %let GLU= ; 
           %OR_METS(ELAST10_FDR); %OR_METS(ELAST10_RAWP); %OR_METS(ELAST10_ALL);

/*MODEL2*/ %let COVAR_CAT= /*RACE GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; 
           %OR_METS(ELAST10_FDR); %OR_METS(ELAST10_RAWP); %OR_METS(ELAST10_ALL);

/*MODEL3*/ %let COVAR_CAT= /*RACE GENDER FASTED*/; %let COVAR_CON= AGE_INTV ; %let GLU= NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL; 
           %OR_METS(ELAST10_FDR); %OR_METS(ELAST10_RAWP); %OR_METS(ELAST10_ALL);

/*MODEL4*/ %let COVAR_CAT= /*RACE GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; 
           %let GLU= NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL; 
           %OR_METS(ELAST10_FDR); %OR_METS(ELAST10_RAWP); %OR_METS(ELAST10_ALL);


*****************************************************************
* Table 4. Association of metabolite risk score and incident CHD 
*****************************************************************;
%let DATA=MET_SCORE2_STD;
/*MODEL1*/ %let COVAR_CAT= /*RACE GENDER FASTED*/; %let COVAR_CON= AGE_INTV ; %let GLU= ; 
           /*TOTAL*/ %let STRATA = RACE in (1,2,3); %OR_METS(ELAST10_FDR);
           /*BLACK*/ %let STRATA = RACE in (1);     %OR_METS(ELAST10_FDR);
           /*WHITE*/ %let STRATA = RACE in (2);     %OR_METS(ELAST10_FDR); 
           /*CHINA*/ %let STRATA = RACE in (3);     %OR_METS(ELAST10_FDR); 
 
/*MODEL2*/ %let COVAR_CAT= /*RACE GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; %let GLU= ; 
           /*TOTAL*/ %let STRATA = RACE in (1,2,3); %OR_METS(ELAST10_FDR);
           /*BLACK*/ %let STRATA = RACE in (1);     %OR_METS(ELAST10_FDR);
           /*WHITE*/ %let STRATA = RACE in (2);     %OR_METS(ELAST10_FDR); 
           /*CHINA*/ %let STRATA = RACE in (3);     %OR_METS(ELAST10_FDR); 

/*MODEL3*/ %let COVAR_CAT= /*RACE GENDER FASTED*/; %let COVAR_CON= AGE_INTV ; %let GLU= NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL; 
           /*TOTAL*/ %let STRATA = RACE in (1,2,3); %OR_METS(ELAST10_FDR); 
           /*BLACK*/ %let STRATA = RACE in (1);     %OR_METS(ELAST10_FDR);
           /*WHITE*/ %let STRATA = RACE in (2);     %OR_METS(ELAST10_FDR);
           /*CHINA*/ %let STRATA = RACE in (3);     %OR_METS(ELAST10_FDR); 

/*MODEL4*/ %let COVAR_CAT= /*RACE GENDER FASTED*/ EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; 
           %let GLU= NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL; 
           /*TOTAL*/ %let STRATA = RACE in (1,2,3); %OR_METS(ELAST10_FDR); 
           /*BLACK*/ %let STRATA = RACE in (1);     %OR_METS(ELAST10_FDR); 
           /*WHITE*/ %let STRATA = RACE in (2);     %OR_METS(ELAST10_FDR);  
           /*CHINA*/ %let STRATA = RACE in (3);     %OR_METS(ELAST10_FDR); 


****************************************************************************************
* Table 5. Association of metabolite risk score and incident CHD: Stratified analysis
****************************************************************************************;
%macro OR_METS2(VAR);
proc freq data=&DATA; where &STRATA; tables &var.Q4ALL*STATUS/chisq;title "&STRATA";run;
proc logistic data=&DATA; where &STRATA;class &var.Q4ALL &COVAR_CAT/param=ref ref=first;
              model CHD(event='1')= &var.Q4ALL &COVAR_CAT &COVAR_CON &GLU; 
              /*strata PAIR;*/run; 
proc logistic data=&DATA; where &STRATA;class &COVAR_CAT/param=ref ref=first;
              model CHD(event='1')= &var.Q4ALL &COVAR_CAT &COVAR_CON &GLU; 
              /*strata PAIR;*/run;
proc logistic data=&DATA; where &STRATA; class &COVAR_CAT/param=ref ref=first;
              model CHD(event='1')= &var &COVAR_CAT &COVAR_CON &GLU; 
              /*strata PAIR;*/ run;
%mend OR_METS2;
%let DATA=MET_SCORE2_STD;
/*MODEL4*/ %let COVAR_CAT= RACE GENDER FASTED   EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; 
           %let GLU= NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL; 
%let STRATA = RACE in (1,2,3);       %OR_METS2(ELAST10_FDR);
%let STRATA = RACE in (1);           %OR_METS2(ELAST10_FDR); 
%let STRATA = RACE in (2);           %OR_METS2(ELAST10_FDR);  
%let STRATA = RACE in (3);           %OR_METS2(ELAST10_FDR); 
%let STRATA = AGE_INTV<=55;          %OR_METS2(ELAST10_FDR); 
%let STRATA = AGE_INTV>55;           %OR_METS2(ELAST10_FDR); 
%let STRATA = GENDER in (1)/*men*/;  %OR_METS2(ELAST10_FDR); 
%let STRATA = GENDER in (0)/*women*/;%OR_METS2(ELAST10_FDR); 
%let STRATA = OBESITY in (0,1);      %OR_METS2(ELAST10_FDR); 
%let STRATA = OBESITY in (2);        %OR_METS2(ELAST10_FDR); 
%let STRATA = OBESITY in (3);        %OR_METS2(ELAST10_FDR); 
%let STRATA = SMOKE4 in (0);         %OR_METS2(ELAST10_FDR); 
%let STRATA = SMOKE4 in (1);         %OR_METS2(ELAST10_FDR); 
%let STRATA = SMOKE4 in (2);         %OR_METS2(ELAST10_FDR); 
%let STRATA = SMOKE4 in (3);         %OR_METS2(ELAST10_FDR); 
%let STRATA = ALCOHOL3 in (0);       %OR_METS2(ELAST10_FDR); 
%let STRATA = ALCOHOL3 in (1);       %OR_METS2(ELAST10_FDR); 
%let STRATA = ALCOHOL3 in (2);       %OR_METS2(ELAST10_FDR); 
%let STRATA = PHYSACT_STATUS in (0); %OR_METS2(ELAST10_FDR); 
%let STRATA = PHYSACT_STATUS in (1); %OR_METS2(ELAST10_FDR); 
%let STRATA = PHYSACT_STATUS in (2); %OR_METS2(ELAST10_FDR); 
%let STRATA = HEI in (0);            %OR_METS2(ELAST10_FDR); 
%let STRATA = HEI in (1);            %OR_METS2(ELAST10_FDR); 
%let STRATA = HEI in (2);            %OR_METS2(ELAST10_FDR); 
%let STRATA = HX_MED_DIAB in (0);    %OR_METS2(ELAST10_FDR); 
%let STRATA = HX_MED_DIAB in (1);    %OR_METS2(ELAST10_FDR); 
%let STRATA = HX_MED_HTN in (0);     %OR_METS2(ELAST10_FDR); 
%let STRATA = HX_MED_HTN in (1);     %OR_METS2(ELAST10_FDR); 
%let STRATA = HX_MED_DYSLIP in (0);  %OR_METS2(ELAST10_FDR); 
%let STRATA = HX_MED_DYSLIP in (1);  %OR_METS2(ELAST10_FDR); 
%let STRATA = TIME_INTERVAL<5;      %OR_METS2(ELAST10_FDR); 
%let STRATA = TIME_INTERVAL>=5;       %OR_METS2(ELAST10_FDR); 
*** INTERACTION ***;
data INTERACTION;set MET_SCORE2_STD; 
if AGE_INTV<=55 then AGE_C=0;else AGE_C=1;
if OBESITY in (0,1) then OBESITY_C=1;else OBESITY_C=OBESITY;
if TIME_INTERVAL<5 then TIME_C=0;else TIME_C=1; 
proc freq data=INTERACTION;tables AGE_C OBESITY_C OBESITY_C*OBESITY TIME_C/list missing;run;
%macro INTERACTION(interaction);
ods output GlobalTests = GlobalTests_NOINTER;
proc logistic data=INTERACTION; where &STRATA; class &INTERACTION &COVAR_CAT/param=ref ref=first;
              model CHD(event='1')= &var &INTERACTION &COVAR_CAT &COVAR_CON &GLU; title "&INTERACTION";
              /*strata PAIR;*/ run;
data _null_; set GlobalTests_NOINTER;
   if Test = 'Likelihood Ratio' then do;
      call symput('ChiSq_NOINTER', ChiSq);
      call symput('df_NOINTER', DF);
   end;
run;
ods output GlobalTests = GlobalTests_ADDINTER;
proc logistic data=INTERACTION; where &STRATA; class &INTERACTION &COVAR_CAT/param=ref ref=first;
              model CHD(event='1')= &var|&INTERACTION &COVAR_CAT &COVAR_CON &GLU; title "&INTERACTION";
              /*strata PAIR;*/ run; 
data _null_; set GlobalTests_ADDINTER;
   if Test = 'Likelihood Ratio' then do;
      call symput('ChiSq_ADDINTER', ChiSq);
      call symput('df_ADDINTER', DF);
   end;
run;
data result; 
     LR = &ChiSq_ADDINTER - &ChiSq_NOINTER;
     df = &df_ADDINTER - &df_NOINTER;
     p = 1-probchi(LR,df);
     label LR = 'Likelihood Ratio'; run;
proc print data=result label noobs; title "&interaction";run;
proc delete data= GlobalTests_ADDINTER GlobalTests_NOINTER RESULT;run;
%mend INTERACTION;
/*MODEL4*/ %let COVAR_CAT= RACE GENDER FASTED   EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; %let COVAR_CON= AGE_INTV BMI ; 
           %let GLU= NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL; 
%let VAR = ELAST10_FDR;
%INTERACTION(RACE);
%INTERACTION(AGE_C);
%INTERACTION(GENDER);
%INTERACTION(OBESITY_C);
%INTERACTION(SMOKE4);
%INTERACTION(ALCOHOL3);
%INTERACTION(PHYSACT_STATUS);
%INTERACTION(HEI);
%INTERACTION(HX_MED_DIAB);
%INTERACTION(HX_MED_HTN);
%INTERACTION(HX_MED_DYSLIP);
%INTERACTION(TIME_C);



******************************************************************************************
* Figure 1. Predictive performance of metabolomic signatures for CHD risk
******************************************************************************************;
***** META_SCORES + CHD RISK FACTORS *****;
%macro AUC_UNCON(META_SCORE);
ods graphics on;
/*RISK FACT*/ proc logistic data=&DATA rocoptions(crossvalidate) /*plots(only)=roc*/; where &STRATA; class GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI/param=ref ref=first;
              LogisticModel: model CHD(event='1')= AGE_INTV BMI GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; 
			  output out=&META_SCORE.1 predicted=MODEL1; 
              /*strata PAIR*/; run;
/*RISK+LIPID*/proc logistic data=&DATA rocoptions(crossvalidate) /*plots(only)=roc*/; where &STRATA; class GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI/param=ref ref=first;
              LogisticModel: model CHD(event='1')= AGE_INTV BMI GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI 
                                                   NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL; 
			  output out=&META_SCORE.2 predicted=MODEL2; 
              /*strata PAIR*/; run;
/*SCORE ONLY*/proc logistic data=&DATA rocoptions(crossvalidate) /*plots(only)=roc*/; where &STRATA; class GENDER FASTED RACE/param=ref ref=first;
              LogisticModel: model CHD(event='1')= &META_SCORE GENDER FASTED RACE AGE_INTV; 
			  output out=&META_SCORE.3 predicted=MODEL3; 
              /*strata PAIR*/; run;
/*SCORE+RISK*/proc logistic data=&DATA rocoptions(crossvalidate) /*plots(only)=roc*/; where &STRATA;class GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI/param=ref ref=first;
              LogisticModel: model CHD(event='1')= &META_SCORE AGE_INTV BMI GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI; 
			  output out=&META_SCORE.4 predicted=MODEL4; 
              /*strata PAIR*/; run;
/*FULL MODEL*/proc logistic data=&DATA rocoptions(crossvalidate) /*plots(only)=roc*/; where &STRATA;class GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI/param=ref ref=first;
              LogisticModel: model CHD(event='1')= &META_SCORE AGE_INTV BMI GENDER FASTED RACE EDU INCOME1 SMOKE4 ALCOHOL3 PHYSACT_STATUS HEI 
                                                   NmrChdLipo_Plasma_TPCH_mgdL NmrChdLipo_Plasma_TPTG_mgdL NmrChdLipo_Plasma_LDCH_mgdL NmrChdLipo_Plasma_HDCH_mgdL; 
			  output out=&META_SCORE.5 predicted=MODEL5; 
              /*strata PAIR*/; run;
data &META_SCORE.12; set &META_SCORE.1(keep=IDNumber CHD MODEL1); proc sort; by IDNumber;run;
data &META_SCORE.22; set &META_SCORE.2(keep=IDNumber CHD MODEL2); proc sort; by IDNumber;run;
data &META_SCORE.32; set &META_SCORE.3(keep=IDNumber CHD MODEL3); proc sort; by IDNumber;run;
data &META_SCORE.42; set &META_SCORE.4(keep=IDNumber CHD MODEL4); proc sort; by IDNumber;run;
data &META_SCORE.52; set &META_SCORE.5(keep=IDNumber CHD MODEL5); proc sort; by IDNumber;run;
data &META_SCORE; merge &META_SCORE.12 &META_SCORE.22 &META_SCORE.32 &META_SCORE.42 &META_SCORE.52;by IDNumber;run;
proc logistic data=&META_SCORE;
              model CHD(event='1') = MODEL1 MODEL2 MODEL3 MODEL4 MODEL5/nofit;
              roc 'MODEL1' pred=MODEL1;
              roc 'MODEL2' pred=MODEL2;
			  roc 'MODEL3' pred=MODEL3;
			  roc 'MODEL4' pred=MODEL4;
			  roc 'MODEL5' pred=MODEL5;
              *ods select ROCOverlay;
			 roccontrast reference('MODEL1')/ESTIMATE=ALLPAIRS;
run;
proc delete data= &META_SCORE.1 &META_SCORE.2 &META_SCORE.3 &META_SCORE.4 &META_SCORE.5 &META_SCORE &META_SCORE.12 &META_SCORE.22 &META_SCORE.32 &META_SCORE.42 &META_SCORE.52;run;
%mend AUC_UNCON;
%let DATA=MET_SCORE2_STD;
%let STRATA = RACE in (1,2,3);%AUC_UNCON(ELAST10_FDR); 

