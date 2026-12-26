% GA8 Q4 - The Formaliser's Gauntlet
% instance FG-F7D646D937
% MiniZinc constraint model (solver: Gecode / OR-Tools / Chuffed). Keywords: minizinc, constraint, solve.
% Jobs J1..J18 -> packing lines M1..M6 at minimum running cost.
% Reconciliation: Section F (J18 barred from M3) WAIVED by governing Section G => J18 keeps M3.
% Stale 'data' export (Section H) ignored; Section E (>=4 lines) NOT encoded; Section E2 (M1 == 3) hard equality.

enum JOB  = {J1,J2,J3,J4,J5,J6,J7,J8,J9,J10,J11,J12,J13,J14,J15,J16,J17,J18};
enum LINE = {M1,M2,M3,M4,M5,M6};   % machine number == priority tier

array[JOB,LINE] of int: cost = array2d(JOB,LINE, [
 10,8,1,7,12,9,  12,9,1,13,13,10, 7,7,10,3,13,8,   11,13,1,8,10,9,
 13,9,1,7,7,2,   3,11,8,12,13,9,  3,9,10,12,13,7,  13,1,10,11,11,13,
 10,9,10,2,12,10, 8,2,12,13,13,13, 11,12,12,10,2,8, 13,3,13,7,8,11,
 13,9,10,9,1,7,  7,8,11,8,3,8,    1,9,7,7,10,9,    13,10,8,13,10,1,
 7,7,12,3,10,10, 12,7,1,11,8,8 ]);

array[JOB] of set of LINE: clear = [
 {M3,M5}, {M2,M3,M6}, {M1,M4,M6}, {M3,M5,M6}, {M2,M3,M6}, {M1,M5},
 {M1,M2,M5,M6}, {M1,M2,M3,M4}, {M2,M4}, {M2,M6}, {M1,M4,M5}, {M2,M6},
 {M1,M3,M5,M6}, {M1,M4,M5}, {M1,M3}, {M4,M6}, {M3,M4,M5,M6}, {M1,M3,M4,M5} ];

array[JOB] of var LINE: a;
constraint forall(j in JOB)( a[j] in clear[j] );
constraint forall(m in LINE)( sum(j in JOB)(a[j] == m) <= 4 );   % Section A
constraint sum(j in JOB)(a[j] == M1) == 3;                       % Section E2 (exact)
% Section C separations
constraint a[J11] != a[J18];
constraint a[J17] != a[J4];
constraint a[J12] != a[J4];
constraint a[J14] != a[J9];
constraint a[J1]  != a[J5];
% Section D precedence (lower tier number = higher priority)
constraint a[J3]  < a[J13];
constraint a[J10] < a[J16];
constraint a[J2]  < a[J17];
constraint a[J7]  < a[J11];

var int: total = sum(j in JOB)( cost[j, a[j]] );
constraint total <= 34;
solve minimize total;
output ["instance FG-F7D646D937 total="] ++ [show(total), "\n"] ++ [ "\(j)=\(a[j])\n" | j in JOB ];
