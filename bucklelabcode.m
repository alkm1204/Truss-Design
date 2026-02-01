%% Compiling the trial data as vectors
Pmeas_8inch = [48 50.35 52.4 50.25 49.15 53.95 51.85 49.25];
Pmeas_11inch = [34.05 33 32.09 33.2 29 33.5 26.3 28.29 30.4];
Pmeas_15inch = [14.95 14.3 14.4 13.65 15.2 14.8 14.75 13.6 14.45];

% For the length of 8 inches, tiral 6, is considered an outlier and will
% not be accounted into the average, standard deviation and plotting


%% Calculating the average and standard deviation
length = [8 11 15];
ave_Pmeas = [mean(Pmeas_8inch) mean(Pmeas_11inch) mean(Pmeas_15inch)]
std_Pmeas = [std(Pmeas_8inch) std(Pmeas_11inch) std(Pmeas_15inch)]
fprintf('Average:\nPmeas 8-inch avg: %f oz\nPmeas 11-inch avg: %f oz\nPmeas 15-inch avg: %f oz\n\n', ave_Pmeas(1), ave_Pmeas(2), ave_Pmeas(3))
fprintf('Standard deviation:\nPmeas 8-inch stdv: %f oz\nPmeas 11-inch stdv: %f oz\nPmeas 15-inch stdv: %f oz\n\n', std_Pmeas(1), std_Pmeas(2), std_Pmeas(3))


%% Plotting a linear fit and Analysis with measured data
figure(1)
scatter(length, ave_Pmeas, 'k*')
xlim([5 16]);
ylim([0 100]);
xticks([0:1:16]);
hold on
d = polyfit(length, ave_Pmeas, 1);
x1 = 0:16;
y1 = d(1)*x1 + d(2);
plot(x1,y1, 'b')
errorbar(length, ave_Pmeas, std_Pmeas, 'LineStyle','none', 'Color','k')
title('P measure (oz) vs. Length (inches) Best Linear Fit')
xlabel('Length (inches)')
ylabel('P measure (oz)')
eq = sprintf('Pcrit(L) = %f * L + %f', d(1), d(2));
text(9,70, eq)
hold off
legend('Averaged Pmeas data point','Best linear fit', 'Error bars (Stdv)')

error_diff_8 = abs((d(1)*(8) + d(2)) - ave_Pmeas(1));
error_diff_11 = abs((d(1)*(11) + d(2)) - ave_Pmeas(2));
error_diff_15 = abs((d(1)*(15) + d(2)) - ave_Pmeas(3));
error_diff = [error_diff_8 error_diff_11 error_diff_15];
fprintf('Linear fit error:\nPmeas 8-inch VD: %f oz\nPmeas 11-inch VD: %f oz\nPmeas 15-inch VD: %f oz\n\n', error_diff(1), error_diff(2), error_diff(3))


%% Deriving the Proportionality function
log_length = log(length);
log_ave_pmeas = log(ave_Pmeas);

figure(2)
scatter(log_length, log_ave_pmeas, 'k*')
xlim([0 3]);
ylim([0 10]);
xticks([0:1:3]);
hold on
d2 = polyfit(log_length, log_ave_pmeas, 1);
x2 = 0:3;
y2 = d2(1)*(x2) + d2(2);
plot(x2,y2, 'b')
title('log P measure (oz) vs. log Length (inches) Linear Proportionality Function')
xlabel('Log-Length (inches)')
ylabel('Log-P measure (oz)')
eq_2 = sprintf('ln(Pcrit(L)) = %f * ln(L) + %f', d2(1), d2(2));
text(1,9, eq_2)
hold off


%% Analyzing the Proportionality function with measured data
c = exp(d2(2));
p = d2(1);
l = linspace(5,16);
y3 = c*((l).^p);
figure(3)
plot(l, y3, 'r')
xlim([5 16]);
ylim([0 100]);
xticks([0:1:16]);
hold on 
scatter(length, ave_Pmeas, 'k*')
errorbar(length, ave_Pmeas, std_Pmeas, 'LineStyle','none', 'Color','k')
title('P measure (oz) vs. Length (inches) Proportionality Function')
xlabel('Length (inches)')
ylabel('P measure (oz)')
eq_3 = sprintf('Pcrit(L) = %f * L power(%f) ', c, p);
text(8.5,60, eq_3)
hold off
legend('Derived proportionality function data point','Averaged Pmeas data point', 'Error bars (Stdv)')

Perror_diff_8 = abs(c*(8^p) - ave_Pmeas(1));
Perror_diff_11 = abs(c*(11^p) - ave_Pmeas(2));
Perror_diff_15 = abs(c*(15^p) - ave_Pmeas(3));
Perror_diff = [Perror_diff_8 Perror_diff_11 Perror_diff_15];
fprintf('Proportional fit error:\nPmeas 8-inch VD: %f \nPmeas 11-inch VD: %f \nPmeas 15-inch VD: %f\n', Perror_diff(1), Perror_diff(2), Perror_diff(3))


%% Error of the linear fit by determining the average vertical distance from your data point to the fit
% VD_8inch_l = zeros(1,numel(Pmeas_8inch));
% for i=1:numel(Pmeas_8inch)
%     VD_8inch_l(i) = abs((d(1)*(8) + d(2))-Pmeas_8inch(i));
% end
% avg_VD_8inch_l = mean(VD_8inch_l)
% 
% VD_11inch_l = zeros(1,numel(Pmeas_11inch));
% for j=1:numel(Pmeas_11inch)
%     VD_11inch_l(j) = abs((d(1)*(11) + d(2))-Pmeas_11inch(j));
% end
% avg_VD_11inch_l = mean(VD_11inch_l)
% 
% VD_15inch_l= zeros(1,numel(Pmeas_15inch));
% for k=1:numel(Pmeas_15inch)
%     VD_15inch_l(k) = abs((d(1)*(15) + d(2))-Pmeas_15inch(k));
% end
% avg_VD_15inch_l = mean(VD_15inch_l)


%% Error of proportional fit by determining the average vertical distance from your data point to the fit
% VD_8inch_p = zeros(1,numel(Pmeas_8inch));
% for i=1:numel(Pmeas_8inch)
%     VD_8inch_p(i) = abs(c*(8^p)-Pmeas_8inch(i));
% end
% avg_VD_8inch_p = mean(VD_8inch_p)
% 
% VD_11inch_p = zeros(1,numel(Pmeas_11inch));
% for j=1:numel(Pmeas_11inch)
%     VD_11inch_p(j) = abs(c*(11^p)-Pmeas_11inch(j));
% end
% avg_VD_11inch_p = mean(VD_11inch_p)
% 
% VD_15inch_p = zeros(1,numel(Pmeas_15inch));
% for k=1:numel(Pmeas_15inch)
%     VD_15inch_p(k) = abs(c*(15^p)-Pmeas_15inch(k));
% end
% avg_VD_15inch_p = mean(VD_15inch_p)