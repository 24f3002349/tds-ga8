% GA8 Q4 - The Formaliser's Gauntlet
% instance FG-886EEBFCF5
% MiniZinc constraint model (solver: Gecode / OR-Tools / Chuffed).
% Jobs J1..J18 assigned to packing lines (machines) M1..M6 at minimum running cost.
% Reconciled per Sections A-H: Section F (J11 barred from M2) is WAIVED by governing Section G;
% the stale 'data' export (Section H) is ignored in favour of the prose brief;
% Section E ("use >=4 lines") is guidance only and is NOT encoded; Section E2 (M1 == 3) is a hard equality.

int: nJ = 18;            % J1..J18
int: nM = 6;             % M1..M6 ; machine number == priority tier
set of int: J = 1..nJ;
set of int: M = 1..nM;

% Running cost[j,m]
array[J,M] of int: cost = array2d(J,M, [
 13,1,10,10,8,8,   2,7,9,8,10,13,   13,9,9,10,2,12,   9,1,12,11,7,7,
 13,9,12,8,12,3,   11,12,12,3,12,8, 9,12,1,7,8,8,     7,9,12,7,8,1,
 10,13,9,7,7,1,    12,7,1,12,9,9,   11,1,12,10,7,11,  3,11,9,10,9,13,
 10,1,10,2,10,7,   12,7,7,3,10,11,  10,7,8,12,1,10,   8,1,12,9,10,11,
 7,10,1,12,10,9,   1,9,9,9,13,12 ]);

% Section B clearances (eligibility), with Section F waived by G (J11 keeps M2).
array[J] of set of int: clear = [
 {2,3,4,6}, {1,3,5,6}, {2,4,5}, {2,4}, {2,6}, {2,3,4,5},
 {1,3,4,5}, {3,4,5,6}, {2,6}, {3,4,5}, {2,3,4,5}, {1,2,3,6},
 {1,2,4,6}, {3,4,5}, {1,3,5}, {2,5,6}, {2,3,4,5}, {1,5,6} ];

array[J] of var M: a;    % a[j] = line for job j

% Clearances
constraint forall(j in J)( a[j] in clear[j] );

% Section A: no line runs more than 4 jobs
constraint forall(m in M)( sum(j in J)(a[j] == m) <= 4 );

% Section E2 (HARD): line M1 runs exactly 3 jobs
constraint sum(j in J)(a[j] == 1) == 3;

% Section C: separations (never share a line)
constraint a[12] != a[17];
constraint a[16] != a[17];
constraint a[14] != a[9];
constraint a[17] != a[2];
constraint a[1]  != a[9];

% Section D: tier precedence (strictly lower machine/tier number = higher priority)
constraint a[1]  < a[13];
constraint a[11] < a[14];
constraint a[1]  < a[10];
constraint a[11] < a[5];

var int: total = sum(j in J)( cost[j, a[j]] );
constraint total <= 29;      % objective target
solve minimize total;

output ["instance FG-886EEBFCF5\n", "total=", show(total), "\n"] ++
       [ "J\(j)=M\(fix(a[j]))\n" | j in J ];
