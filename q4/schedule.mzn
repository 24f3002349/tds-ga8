% GA8 Q4 - The Formaliser's Gauntlet
% instance FG-886EEBFCF5
% MiniZinc constraint model (solver: Gecode / OR-Tools / Chuffed). Keyword: minizinc, constraint, solve.
% Jobs J1..J18 -> packing lines M1..M6 at minimum running cost.
% Reconciliation: Section F (J11 barred from M2) WAIVED by governing Section G => J11 keeps M2.
% Stale 'data' export (Section H) ignored; Section E (>=4 lines) NOT encoded (guidance);
% Section E2 (M1 == 3) encoded as a hard equality.

enum JOB  = {J1,J2,J3,J4,J5,J6,J7,J8,J9,J10,J11,J12,J13,J14,J15,J16,J17,J18};
enum LINE = {M1,M2,M3,M4,M5,M6};   % machine number == priority tier (M1 highest)

% running cost[job, line]
array[JOB,LINE] of int: cost = array2d(JOB,LINE, [
 13,1,10,10,8,8,  2,7,9,8,10,13,  13,9,9,10,2,12,  9,1,12,11,7,7,
 13,9,12,8,12,3,  11,12,12,3,12,8, 9,12,1,7,8,8,    7,9,12,7,8,1,
 10,13,9,7,7,1,   12,7,1,12,9,9,   11,1,12,10,7,11, 3,11,9,10,9,13,
 10,1,10,2,10,7,  12,7,7,3,10,11,  10,7,8,12,1,10,  8,1,12,9,10,11,
 7,10,1,12,10,9,  1,9,9,9,13,12 ]);

% Section B clearances (eligibility); J11 cleared for {M2,M3,M4,M5} per F-waived-by-G.
array[JOB] of set of LINE: clear = [
 {M2,M3,M4,M6}, {M1,M3,M5,M6}, {M2,M4,M5}, {M2,M4}, {M2,M6}, {M2,M3,M4,M5},
 {M1,M3,M4,M5}, {M3,M4,M5,M6}, {M2,M6}, {M3,M4,M5}, {M2,M3,M4,M5}, {M1,M2,M3,M6},
 {M1,M2,M4,M6}, {M3,M4,M5}, {M1,M3,M5}, {M2,M5,M6}, {M2,M3,M4,M5}, {M1,M5,M6} ];

array[JOB] of var LINE: a;   % a[job] = assigned line

constraint forall(j in JOB)( a[j] in clear[j] );

% Section A: no line runs more than 4 jobs
constraint forall(m in LINE)( sum(j in JOB)(a[j] == m) <= 4 );

% Section E2 (HARD): line M1 runs exactly 3 jobs
constraint sum(j in JOB)(a[j] == M1) == 3;

% Section C: separations
constraint a[J12] != a[J17];
constraint a[J16] != a[J17];
constraint a[J14] != a[J9];
constraint a[J17] != a[J2];
constraint a[J1]  != a[J9];

% Section D: tier precedence (strictly lower tier number = higher priority)
constraint a[J1]  < a[J13];
constraint a[J11] < a[J14];
constraint a[J1]  < a[J10];
constraint a[J11] < a[J5];

var int: total = sum(j in JOB)( cost[j, a[j]] );
constraint total <= 29;   % objective target
solve minimize total;

output ["instance FG-886EEBFCF5  total="] ++ [show(total), "\n"] ++
       [ "\(j)=\(a[j])\n" | j in JOB ];
