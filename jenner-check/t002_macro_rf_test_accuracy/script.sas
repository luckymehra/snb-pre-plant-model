/* mock stand-in for the 'RF pred test_<n>.xlsx' prediction sheets */
data rfmock_1;
	input obs_dis pred_dis;
datalines;
5 8
12 15
44 38
61 52
3 6
28 33
35 29
8 10
50 47
19 22
33 41
2 4
27 24
70 58
15 18
41 36
9 12
31 26
6 9
55 49
;
run;
data rfmock_2;
	input obs_dis pred_dis;
datalines;
4 7
14 11
39 42
66 51
2 5
30 28
36 31
10 13
48 44
21 25
29 35
3 6
32 27
64 59
17 14
43 38
7 10
26 30
5 8
52 46
;
run;

%macro rf(ds_th=30, subset=1);
data snb;
	set rfmock_&subset;
run;
data snb1;
	set snb;
	if obs_dis < &ds_th then DSB=0;
	else DSB=1;
	if pred_dis < &ds_th then DSB_pred=0;
	else DSB_pred=1;
run;

ods pdf file= "MaxDS &ds_th th RF_&subset..pdf";

title1'prediction accuracy of RF on TEST DATA';
proc reg data=snb1;
	model obs_dis= pred_dis;
run;

proc freq data=snb1;
	table DSB*DSB_pred /out=cellcounts;
run;

data cellcounts;
	set cellcounts;
	match=0;
	if DSB=DSB_pred then match=1;
run;

title2'percent correct classification of test dataset';
proc means data=cellcounts mean;
	freq count;
	var match;
run;

title2'sensitivity (% or true positives)';
data cellcounts1;
	set cellcounts;
	if DSB=1;
run;
proc means data=cellcounts1 mean;
	freq count;
	var match;
run;

title2'specificity (% or true negatives)';
data cellcounts2;
	set cellcounts;
	if DSB=0;
run;
proc means data=cellcounts2 mean;
	freq count;
	var match;
run;
title;

ods pdf close;

%mend rf;

%rf(ds_th=30, subset=1);
%rf(ds_th=30, subset=2);
