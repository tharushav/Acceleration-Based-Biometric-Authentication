clc
clear
% Initialize empty arrays to store results of statistical values for 
% fday and mday
fday_mean_values = [];
fday_variance_values = [];
fday_std_values = [];

mday_mean_values = [];
mday_variance_values = [];
mday_std_values = [];

for user = 1:10 % Used a for loop to iterate through all 10 users
    
    % Load dataset files for FDay and MDay for each user 
    % (Time and frequency domain features)
    fday = load(sprintf('U%02d_Acc_TimeD_FreqD_FDay.mat', user));
    mday = load(sprintf('U%02d_Acc_TimeD_FreqD_MDay.mat', user));
    
    % Calculate descriptive statistical values for each user(fday) 
    % (mean, variance, and standard deviation)
    % Compute values for all elements with default normalization (‘0’)
    mean_val_fday = mean(fday.Acc_TDFD_Feat_Vec,"all");
    variance_val_fday = var(fday.Acc_TDFD_Feat_Vec, 0, "all");
    std_val_fday = std(fday.Acc_TDFD_Feat_Vec, 0, "all");
    
    % Calculate descriptive statistical values for each user(mday) 
    mean_val_mday = mean(mday.Acc_TDFD_Feat_Vec,"all");
    variance_val_mday = var(mday.Acc_TDFD_Feat_Vec, 0, "all");
    std_val_mday = std(mday.Acc_TDFD_Feat_Vec, 0, "all");

    % Append calculated results to the relevant arrays (fday)
    fday_mean_values = [fday_mean_values, mean_val_fday];
    fday_variance_values = [fday_variance_values, variance_val_fday];
    fday_std_values = [fday_std_values, std_val_fday];
    
    % Append calculated results to the relevant arrays (mday)
    mday_mean_values = [mday_mean_values, mean_val_mday];
    mday_variance_values = [mday_variance_values, variance_val_mday];
    mday_std_values = [mday_std_values, std_val_mday];

    % Calculate the difference(absolute differences) between fday and mday
    mean_dif =  abs(mean_val_fday -  mean_val_mday);
    variance_dif = abs(variance_val_fday - variance_val_mday);
    std_dif = abs(std_val_fday - std_val_mday);
    
    % Print statistical results to the command window for each user (fday)
    fprintf('Number of user %d:\n', user);
    fprintf('First day(FDay)  - ')
    fprintf("Mean: %.2f, Variance:%.2f, Std Dev:%.2f\n", ...
        mean_val_fday,variance_val_fday,std_val_fday);

    % Print statistical results to the command window for each user (mday)
    fprintf('Second day(MDay) - ')
    fprintf("Mean: %.2f, Variance:%.2f, Std Dev:%.2f\n", ...
        mean_val_mday,variance_val_mday,std_val_mday);
    
    % Print statistical results to the command window for each user 
    % (differences between fday and mday)
    fprintf("Difference between (FDay) and (MDay) - Mean: %.2f, " + ...
        "Variance:%.2f, Std Dev:%.2f\n", ...
        mean_dif,variance_dif,std_dif);
    fprintf("=========================================================\n");
    fprintf("\n");
end

figure; % Create a figure window to visualize the results (Bar plots)
% Add a main title for the figure window
sgtitle(['Comparison of mean, variance, and standard deviation for all' ...
    ' 10 users'],'FontWeight','bold','FontSize', 20);

% Bar plot for mean values
subplot(3, 1, 1); % 3 sub plots 
bar([fday_mean_values; mday_mean_values]', 'grouped');%Plotting bar plot 1
title('Mean value comparison'); % Title of the figure
xlabel('Number of Users'); % X axis name
ylabel('Mean'); % Y axis name
legend('FDay', 'MDay'); % To find FDay and MDay seperately


% Bar plot for variance values
subplot(3, 1, 2);
bar([fday_variance_values; mday_variance_values]', 'grouped');
title('Variance value comparison');
xlabel('Number of Users');
ylabel('Variance');
legend('FDay', 'MDay');

% Bar plot for standard deviation values
subplot(3, 1, 3);
bar([fday_std_values; mday_std_values]', 'grouped');
title('Standard deviation value comparison');
xlabel('Number of Users');
ylabel('Standard Deviation');
legend('FDay', 'MDay');

