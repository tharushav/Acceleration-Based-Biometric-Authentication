clc
clear

% Initialize empty arrays to store variance results
fday_all_variance_values=[];
mday_all_variance_values=[];

for user = 1:10 % Use for loop to iterate through 10 users

    % Load dataset files for FDay and MDay for each user 
    % (Time and frequency domain features)
    fday = load(sprintf('U%02d_Acc_TimeD_FreqD_FDay.mat', user));
    mday = load(sprintf('U%02d_Acc_TimeD_FreqD_MDay.mat', user));

    %Find variance values for each feature of the fday dataset
    % (For each user)
    variance_val_fday = var(fday.Acc_TDFD_Feat_Vec, 0, 1);
    
    %Find variance values for each feature of the mday dataset
    % (For each user)
    variance_val_mday = var(mday.Acc_TDFD_Feat_Vec, 0, 1);
    
    % Append calculated variance values into the empty arrays
    fday_all_variance_values=[fday_all_variance_values;variance_val_fday];
    mday_all_variance_values=[mday_all_variance_values;variance_val_mday];
end

% Display heatmap of variances for FDay and MDay
figure(2); % 2nd main figure window (Heatmap)

% Main title of the figure window
sgtitle(['Comparison of inter user variance for all 10 users' ...
    ' using heatmap'],'FontWeight','bold','FontSize', 20);

% Plot heatmap for FDay
subplot(1, 2, 1); % 1st subplot
h1 = heatmap(fday_all_variance_values); % plot 1st heatmap
h1.Title = 'Inter User Variance FDay'; % figure title (fday)
h1.XLabel = 'Features'; % x axis name
h1.YLabel = 'Users'; % y axis name
h1.GridVisible = 'on'; % Display gridlines
h1.ColorbarVisible = 'on'; % Display color bar
colormap(h1, hot); % Apply 'hot' color filter for heatmap

% Plot heatmap for MDay
subplot(1, 2, 2);
h2 = heatmap(mday_all_variance_values);
h2.Title = 'Inter User Variance MDay'; % figure title (mday)
h2.XLabel = 'Features';
h2.YLabel = 'Users';
h2.GridVisible = 'on';
h2.ColorbarVisible = 'on';
colormap(h2, hot); % Apply the 'hot' colormap

figure(1); % 1st main figure window (Paired line plot)
% Main title of the figure window
sgtitle(['Comparison of inter user variance for all 10 users using' ...
    ' paired line plot'],'FontWeight','bold','FontSize', 20);

% Use for loop to iterate through 10 users and create a paired line plot
% for each user
for user = 1:10
    % Create a subplot for each user(2*5 figure layout)
    subplot(2, 5, user);
    
    % Plotting FDay variance values('-o as marker') 
    plot(fday_all_variance_values(user, :), '-o');
    hold on; % Hold the plot to add MDay variance values
    
    % Plotting MDay variance values ('-o as marker') 
    plot(mday_all_variance_values(user, :), '-o');
    
    title(['User ', num2str(user)]); % User number(from 1 to 10)
    xlabel('Features'); % Label name for x axis
    ylabel('Variance'); % Label for for y axis
    
    % Add a legend to find FDay and MDay seperately
    legend('FDay', 'MDay');
end