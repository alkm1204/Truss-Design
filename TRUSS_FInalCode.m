clear
C = [1 1 0 0 0 0 0 0 0 0 0 0 0;
     1 0 1 1 0 0 0 0 0 0 0 0 0;
     0 1 1 0 1 1 0 0 0 0 0 0 0;
     0 0 0 1 1 0 1 1 0 0 0 0 0;
     0 0 0 0 0 0 0 1 1 1 0 0 0;
     0 0 0 0 0 1 1 0 1 0 1 1 0;
     0 0 0 0 0 0 0 0 0 1 1 0 1;
     0 0 0 0 0 0 0 0 0 0 0 1 1];
Sx = [1 0 0;
      0 0 0;
      0 0 0;
      0 0 0;
      0 0 0;
      0 0 0;
      0 0 0;
      0 0 0];
Sy = [0 1 0;
      0 0 0;
      0 0 0;
      0 0 0;
      0 0 0;
      0 0 0;
      0 0 0;
      0 0 1];
X = [0 5.2 11 14.4 22.6 22 30 34];
Y = [0 6.2 0 10.1 10.1 0 7 0];
L = [0 0 0 0 0 0 0 0 0 0 0 0 0 69.768089 0 0]';
save('FinalTrussDesign_MEA_C1.mat','C','Sx','Sy','X','Y','L');

%% PLEASE LOAD THE MAT FILE CONSISTING OF THE REQUIRED TRUSS PARAMETER FOR THIS CODE TO COMPUTE
load('FinalTrussDesign_MEA_C1.mat')

%% Computing member force, reactions forces & total length of truss 
% Obtaining the dimension of matrix C
[r, c] = size(C); 

% Setting the new dimension for matrix A
a = 2*r;
b = c+3;

% Computing matrix A
Ax = zeros(r,c);
Ay = zeros(r,c);
tlength = zeros(1,c);
for i = 1:c
    pos = find(C(:,i)==1); 
    matAx = Ax(:,i);
    matAy = Ay(:,i);
    mag = sqrt((Y(pos(1))-Y(pos(2)))^2 + (X(pos(1))-X(pos(2)))^2);
    fx = (X(pos(2))-X(pos(1)))/mag;
    fy = (Y(pos(2))-Y(pos(1)))/mag;
    matAx(pos(1)) = fx;
    matAx(pos(2)) = -fx;
    matAy(pos(1)) = fy;
    matAy(pos(2)) = -fy;
    Ax(:,i) = matAx;
    Ay(:,i) = matAy;
    tlength(i) = mag;
end

% Concatenating for matrix A
n_coeff = horzcat(vertcat(Ax,Ay),vertcat(Sx,Sy));

% Total length of the entire truss
total_l = sum(tlength);

% Computing the force of each member and the reaction force
T = (inv(n_coeff))*L;

%% Computing length of each member
memb_length = zeros(1,c);
for i = 1:c
   ind = find(C(:,i)==1);
   memb_length(i) =  sqrt((X(ind(1))-X(ind(2)))^2 + (Y(ind(1))-Y(ind(2)))^2);
end

%% Compute Rm

% Filtering out the reaction force to obtain member force only
T_m = T(1:end-3);

% locating the weight and its value
locw = find(L~=0);
w = L(locw);

% Deriving Rm
Rm = zeros(1,c);
for i = 1:c
    Rm(i) = T_m(i)/w;
    if Rm(i) > 0     % To set tension to be 0, since Pcrit happens under compression
        Rm(i)=0;
    end
end

%% Computing PCritical Member
% Choose either coefficient or decay.
% Option 1
n_coeff = (3.6524)*(10^3);
decay = -2;
% Option 2
% n_coeff = 1.7033*(10^3);
% decay = -1.6628;
Pcrit = zeros(1,c);
for i = 1:c
    Pcrit(i) = n_coeff*((memb_length(i))^(decay));
end

%% Known PCritical data
% Length, Pcrit Avg, StDev
% 8 inches, 52.05,   4.75
% 9 inches, 44.51,   5.22
% 10 inches, 38.56,  2.58
% 11 inches, 36.52,  3.75
% 12 inches, 23.13,  4.32
% 13 inches, 30.61,  4.79
% 14 inches, 17.87,  1.84
% 15 inches, 16.89,  3.50

%% Computing PCritical Error Upper & Lower

% Lower Coefficient
% Option 1
l_coeff = 3.5598*(10^3);
decay_l = -2;

% Option 2
% l_coeff = 1.2043*(10^3);
% decay_l = -1.7910;

Pcrit_l = zeros(1,c);
for i = 1:c
    Pcrit_l(i) = l_coeff*((memb_length(i))^decay_l);
end

% Upper Coefficient
% Option 1
u_coeff = 3.7450*(10^3);
decay_u = -2;

% Option 2
% u_coeff = 2.2024*(10^3);
% decay_u = -1.5347;

Pcrit_u = zeros(1,c);
for i = 1:c
    Pcrit_u(i) = u_coeff*((memb_length(i))^decay_u);
end

%% Computing Maximum load: W_f = force of critical member 
max_l = zeros(1,c);
for i = 1:c
    max_l(i) = -Pcrit(i)/Rm(i);
    if max_l(i) == -Inf
        max_l(i) = NaN; % Assuming that buckling would exist
    end
end
max_l = abs(max_l);
Crit_member_l = min(max_l);
mem_ind = find(max_l == min(max_l));

%% Computing the error of Maximum load 
max_l_lower = zeros(1,c);
for i = 1:c
    max_l_lower(i) = -Pcrit_l(i)/Rm(i);
    if max_l_lower(i) == -Inf
        max_l_lower(i) = NaN; % Assuming that buckling would exist
    end
end

max_l_lower = abs(max_l_lower);
Crit_member_l_lower = min(max_l_lower);
mem_ind_lower = find(max_l_lower == min(max_l_lower));

max_l_upper = zeros(1,c);
for i = 1:c
    max_l_upper(i) = -Pcrit_u(i)/Rm(i);
    if max_l_upper(i) == -Inf
        max_l_upper(i) = NaN; % Assuming that buckling would exist
    end
end
max_l_upper = abs(max_l_upper);
Crit_member_l_upper = min(max_l_upper);
mem_ind_upper = find(max_l_upper == min(max_l_upper));

fitrange = Crit_member_l_upper - Crit_member_l_lower;

%% Computing the span of truss
trussspan = (max(X)-min(X));

%% Truss Cost
cost = total_l*1 + r*10;

%% Load to Cost ratio
ltcr = Crit_member_l/cost;

%% Printing Results 
fprintf('EK301, Section C1, Group 3: Madeline Malloy, Enzo Luh, Alexander Leong, 08/05/2024\n')
fprintf('Load: %f oz\n',w)
fprintf('Member forces in oz\n')
for i = 1:c
    if T(i) <0
        fprintf('m%d: %f (%s)\n',i,T(i),'C')
    elseif T(i) >0
        fprintf('m%d: %f (%s)\n',i,T(i),'T')
    else
        fprintf('m%d: %f\n',i,T(i))
    end
end

fprintf('Reaction forces in oz:\n')
rxnf = T(end-2:end);
fprintf('Sx1: %f\n',rxnf(1))
fprintf('Sy1: %f\n',rxnf(2))
fprintf('Sy2: %f\n',rxnf(3))
fprintf('Cost of truss: $%.2f\n',cost)
fprintf('Truss has a span of %f in\n', trussspan)
fprintf('Truss members has a sum length of %f inches\n',total_l)
fprintf('Nominal theoretical max weight: %f oz\n',abs(Crit_member_l))
fprintf('Weak(lower) theoretical max weight: %f oz\n',abs(Crit_member_l_lower))
fprintf('Strong(upper) theoretical max weight: %f oz\n',abs(Crit_member_l_upper))
fprintf('Range of the theoretical max weight: %f oz\n',fitrange)
for i = 1:numel(mem_ind)
    fprintf('Member %d will buckle first when the theoretical max weight is %f oz\n',mem_ind(i), abs(Crit_member_l))
end
fprintf('The Load %f oz will be applied at joint %d, %d inches from fixed point\n',w,locw-r, X(locw-r))
fprintf('Theoretical max load/cost ratio in oz/$: %f\n',ltcr)

%% Checking Truss Criteria 
if cost>=325
    fprintf('Cost of truss $%f is more than $325, DOES NOT MEET BUDGET CRITERIA\n',cost)
end

trussspan = max(X)-min(X);
if trussspan>34 || trussspan<34
    fprintf('Truss span %f is more than 34 in, DOES NOT MEET TRUSS CRITERIA\n', trussspan)
end

for i = 1:numel(memb_length)
    if memb_length(i)<8 || memb_length(i)>15
        fprintf('Member length %d at %f inches not within 8 to 15 inches\n',i,memb_length(i))
    end
end

if abs(Crit_member_l) < 32
    fprintf('Truss does not meet load criteria of 32oz\n')
end

if X(locw-r)<19 && X(locw-r)>22
    fprintf('Load is positioned at %f; not within the 19-22 inches range from the fixed point\n', X(locw-r))
end


%% Plotting uncertainty model
x = linspace(8,15);
y1 = n_coeff*(x.^decay);
plot(x,y1,'LineWidth',1)
% legend('Nominal case')
hold on
y2 = l_coeff*(x.^decay_l);
plot(x,y2,'LineWidth',1)
% legend('Weak case')
hold on
y3 = u_coeff*(x.^decay_u);
plot(x,y3,'LineWidth',1)
% Legend('Strong case')
hold off
xlabel('Length (inches)')
ylabel('P critical (oz)')
legend('Nominal case','Weak case','Strong case')
title('Uncertainty Model 1 Graph')