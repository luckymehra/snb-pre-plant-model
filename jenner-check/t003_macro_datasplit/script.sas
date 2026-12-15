/* mock stand-in for the standardized field-data workbook (snb1) */
data snb1;
	input maxdisM residuem hostres slati slongi;
datalines;
22.7 0.4 4 -1.283 0.108
25.6 0.28 4 -1.388 -0.199
4.9 0.32 6 -1.323 0.196
66.3 1.02 4 0.231 -0.31
68.3 0.26 4 -0.631 -1.067
8.2 0.6 4 -1.191 0.214
13.2 0.33 4 0.193 0.357
34.7 0.89 6 -0.103 1.27
25.3 0.52 4 0.597 -0.768
40.2 0.88 6 0.688 -0.636
68.6 0.35 6 -1.005 -0.474
65.3 0.75 4 0.794 0.219
61.3 0.61 6 0.283 0.24
31.9 1.29 6 -0.078 0.492
4.2 1.11 6 -0.646 -0.343
46.8 0.23 6 -0.434 0.333
34.6 0.48 6 -1.112 -0.757
27.4 1.33 4 -1.001 -0.295
19.4 0.38 6 1.092 -0.665
29.1 0.67 6 1.373 -1.047
12.3 0.5 4 -1.464 0.993
12.8 0.57 4 -0.243 -0.392
39.6 1.44 4 -0.13 1.113
66.6 1.08 6 -0.306 -0.318
33.7 0.72 4 -1.298 -0.874
11.4 0.64 4 -1.193 0.2
37.6 1.43 4 -1.289 -0.876
26.3 1.02 6 0.307 -0.078
8.1 0.83 6 -0.059 -0.564
10.1 1.17 6 -0.064 0.576
36.1 0.47 6 -1.06 0.13
1.9 0.89 4 0.589 -0.717
25.7 0.42 4 0.098 0.837
23.1 0.49 4 0.918 0.955
51.8 0.49 6 -0.433 -1.413
2.0 0.56 6 -0.919 0.315
24.1 1.25 6 1.365 -0.406
15.4 0.49 4 -0.487 -0.052
69.0 0.99 4 -0.062 0.459
56.0 0.31 4 1.229 0.847
52.5 0.82 4 -0.198 0.408
6.1 1.43 6 -0.111 0.73
5.9 0.41 4 -1.417 0.272
32.6 1.05 6 0.472 -0.449
38.4 0.37 4 0.898 0.679
7.2 1.17 4 -0.199 1.115
57.8 0.47 6 -0.862 0.003
53.5 0.62 6 1.003 -1.317
51.8 1.37 6 0.981 1.135
9.2 0.4 4 1.118 0.83
42.6 1.21 4 -0.983 -0.08
50.8 0.92 6 0.547 0.092
33.8 1.21 4 -0.755 -0.669
54.1 0.86 4 0.78 1.237
31.0 1.0 4 0.578 -0.143
37.3 0.82 4 0.598 1.13
66.0 0.54 4 1.02 -1.089
8.5 0.77 4 0.513 -0.215
14.9 0.59 4 1.191 -1.037
50.1 1.06 4 -0.741 -1.088
;
run;

%macro datasplit(data=,train=,testsplit=,partition=);
proc surveyselect data=&data samprate=&train out=training outall
	method=srs noprint;
run;

data model70 (drop=selected) model30 (drop=selected);
	set training;
	if selected=1 then output model70;
	else output model30;
run;

proc surveyselect data=model30 samprate=&testsplit out=test outall
	method=srs noprint;
run;

data model20 (drop=selected) model10 (drop=selected);
	set test;
	if selected=1 then output model20;
	else output model10;
run;

data model70;
	set model70;
	dataset=1;
run;
data model20;
	set model20;
	dataset=2;
run;
data model10;
	set model10;
	dataset=3;
run;

data &partition;
	set model70 model20 model10;
run;

/*Export the &partition data for JMP*/
proc export data=&partition
	outfile="SNB maxdis model &partition..xlsx"
	dbms=excel label replace;
	newfile=yes;
run;
%mend datasplit;

%datasplit(data=snb1,train=0.7,testsplit=0.67,partition=partition_1);
%datasplit(data=snb1,train=0.7,testsplit=0.67,partition=partition_2);
