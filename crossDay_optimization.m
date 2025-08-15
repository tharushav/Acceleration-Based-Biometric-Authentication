% Clear workspace
clear
clc
close all

%% Split between Training and Testing
% Use a for loop to iterate through 10 users
for userNum = 1:10
    % Load Day 1 and Day 2 datasets (FDay and MDay - Time domain data)
    FDayDataFile_TD = load(sprintf('U%02d_Acc_TimeD_FDay.mat', userNum));
    MDayDataFile_TD = load(sprintf('U%02d_Acc_TimeD_MDay.mat', userNum));

    % Store FDay and MDay data seperately
    Temp_FDayData_TD = FDayDataFile_TD.Acc_TD_Feat_Vec(1:36,1:88);
    Temp_MDayData_TD = MDayDataFile_TD.Acc_TD_Feat_Vec(1:36,1:88);
    Acc_TD_FDay{userNum} = Temp_FDayData_TD;
    Acc_TD_MDay{userNum} = Temp_MDayData_TD;

    % Split data into training and testing
    % FDay data for training and MDay data for testing
    train_data{userNum} = Acc_TD_FDay{userNum}; % Training
    test_data{userNum} = Acc_TD_MDay{userNum}; % Testing
end

%% ======================== Reference Template =========================
% Create reference templates for each user
for userNum = 1:10 % Use for loop to iterate through 10 users
    
    % Import training data for target(Genuine) user and label them as 1
    % And store training samples and training labels seperately
    pos_train_samples = train_data{userNum}(1:36, :); % (36 samples)
    pos_train_labels = ones(size(pos_train_samples, 1), 1); % Label = 1 
    
    % Import training data for other(imposter) users and label them as 0
    % And store training samples and training labels seperately
    % Initialize empty array to store  other users training samples
    neg_train_samples = []; 
    for otherUser = 1:10
        if otherUser ~= userNum % Use if conditoion to find other users
            % Append other users data into the array (20 samples)
            neg_train_samples = ...
                [neg_train_samples; train_data{otherUser}(1:20, :)];
        end
    end
    % Label as 0 for other users
    neg_train_labels = zeros(size(neg_train_samples, 1), 1); 
    
    % Combine target(Genuine) user and imposter user samples together
    reference_templates_data{userNum} = ...
        [pos_train_samples; neg_train_samples];
    % Combine target user and other user labels together
    reference_templates_labels{userNum} = ...
        [pos_train_labels; neg_train_labels];
end
%% ======================= Test Template ========================
% Create test templates for each user
for userNum = 1:10 % Use for loop to iterate through 10 users
    
    % Import testing data for target(Genuine) user and label them as 1
    % And store testing samples and testing labels seperately
    pos_test_samples = test_data{userNum}; % 36 samples
    pos_test_labels = ones(size(pos_test_samples, 1), 1); % Label = 1
    
    % Import testing data for other(imposter) users and label them as 0
    % And store testing samples and testing labels seperately
    % Initialize empty array to store  other users testing samples
    neg_test_samples = [];
    for otherUser = 1:10
        if otherUser ~= userNum % Use if conditoion to find other users
            % Append other users data into the array (11 samples)
            neg_test_samples = [neg_test_samples; test_data{otherUser}];
        end
    end
    % Label as 0 for other users
    neg_test_labels = zeros(size(neg_test_samples, 1), 1);
    
    % Combine target(Genuine) user and imposter user samples together
    test_templates_data{userNum} = [pos_test_samples; neg_test_samples];
    % Combine target user and other user labels together
    test_templates_labels{userNum} = [pos_test_labels; neg_test_labels];

    % Combine both training and testing data samples together
    combined_data_set{userNum} = ...
        [reference_templates_data{userNum}; test_templates_data{userNum}];
    % Combine both training and testing labels together
    combined_label_set{userNum} = [reference_templates_labels{userNum};...
        test_templates_labels{userNum}];
end

%% Either use ReliefF or MRMR (MRMR is better for CD)
 %% Apply ReliefF Separately for Each User
% for userNum = 1:10
%     % Combine data and labels for the current user
%     user_data = combined_data_set{userNum};
%     user_labels = combined_label_set{userNum};
% 
%     % Apply ReliefF for the current user
%     [idx, weights] = relieff(user_data, user_labels, 10);
% 
%     % Select top number of features
%     num_features = 50; % Number of top features
%     selected_features = idx(1:num_features); % Selected ranked features
% 
%     % Filter the data to keep only the selected features
%     combined_data_set{userNum} = user_data(:, selected_features);
% 
%     % Display selected features for each user
%     fprintf('User %d: Selected Features (Top %d):\n', ...
%         userNum, num_features);
%     disp(selected_features);
% end

%% Apply MRMR Separately for Each User
% Number of features that you want to choose
num_features = 60;

for userNum = 1:10 % for loop to iterate through 10 users
    % Combine data and labels for the current user
    user_data = combined_data_set{userNum}; % user samples
    user_labels = combined_label_set{userNum}; % user labels

    % Apply MRMR for the current user
    idx = fscmrmr(user_data, user_labels); % Rank features using MRMR

    % Select top number of features
    selected_features = idx(1:num_features);

    % Keep only the top selected features
    combined_data_set{userNum} = user_data(:, selected_features);

    % Display selected features for each user
    fprintf('User %d: Selected Features (Top %d):\n', ...
        userNum, num_features);
    disp(selected_features);
end

%% Neural Network(NN) Training
hidden_layer_size = 20; % Hidden layer size
for userNum = 1:10
    % Input matrix and target matrix for NN
    trainX = combined_data_set{userNum}'; % Transpose for NN input
    trainY = combined_label_set{userNum}'; % Transpose for NN target
    
    % Configure NN
    net = feedforwardnet(hidden_layer_size); % Use feefforwardnet NN
    % Use to split between training and testing
    net.divideFcn = 'divideind'; % Divide function
    net.divideParam.trainInd = 1:216; % Training split
    net.divideParam.testInd = 217:576; % Testing split
    net.trainParam.showWindow = false; % Training window open/close
    
    %Train NN
    [net, tr] = train(net, trainX, trainY);
    networks{userNum} = net; % Store net data seperately for each user
    train_record{userNum} = tr; % Store tr data seperately for each user
    % Display user number after NN train
    fprintf('Training completed for User %d\n', userNum);
end

%% Neural Network Testing and Evaluation Metrics Calculation

thresholds = 0:0.01:1; % Define threshold values

for userNum = 1:10
    % Use test data and labels to evaluate each NN model for each user
    testX = combined_data_set{userNum}(tr.testInd, :)'; % Test data
    testY = combined_label_set{userNum}(tr.testInd, :)'; % Test labels
    
    net = networks{userNum}; % Get NN predictions
    outputs = net(testX); % Get prediction scores
    
    % Default threshold for binary classification
    % (Find Genuine user or not)
    predictions = double(outputs > 0.5);
    
    % Find confusion matrix values
    TN = sum((predictions == 0) & (testY == 0)); % True Negatives
    FP = sum((predictions == 1) & (testY == 0)); % False Positives
    FN = sum((predictions == 0) & (testY == 1)); % False Negatives
    TP = sum((predictions == 1) & (testY == 1)); % True Positives

    % Calculate confusion matrix
    C = confusionmat(testY, predictions);
    confusion_matrices{userNum} = C;
    
    % Calculate evaluation metrics
    accuracy = sum(predictions == testY) / length(testY) * 100;
    precision = TP / (TP + FP);
    recall = TP / (TP + FN);
    % Convert to percentage
    f1_score = 2 * (precision * recall) / (precision + recall) * 100;
    FAR = FP / (FP + TN);
    FRR = FN / (FN + TP);
    
    % Store evaluation metrics results for each user
    accuracies(userNum) = accuracy;
    precision_scores(userNum) = precision * 100; % Convert to percentage
    recall_scores(userNum) = recall * 100;       % Convert to percentage
    f1_scores(userNum) = f1_score;              
    FARs(userNum) = FAR * 100;                   % Convert to percentage
    FRRs(userNum) = FRR * 100;                   % Convert to percentage
    
    % Threshold based EER calculation
    FARsThresh = zeros(length(thresholds), 1);
    FRRsThresh = zeros(length(thresholds), 1);
    for i = 1:length(thresholds)
        threshold = thresholds(i);
        thresholdPredictions = double(outputs > threshold);
        TN = sum((thresholdPredictions == 0) & (testY == 0));
        FP = sum((thresholdPredictions == 1) & (testY == 0));
        FN = sum((thresholdPredictions == 0) & (testY == 1));
        TP = sum((thresholdPredictions == 1) & (testY == 1));
        FARsThresh(i) = FP / (FP + TN);
        FRRsThresh(i) = FN / (FN + TP);
    end
    [~, eerIndex] = min(abs(FARsThresh - FRRsThresh));
    % Convert EER to percentage
    EERs(userNum) = ...
        (FARsThresh(eerIndex) + FRRsThresh(eerIndex)) / 2 * 100; 
    
    % Display results for current user
    fprintf('\nUser %d Results:\n', userNum);
    fprintf('Accuracy: %.2f%%\n', accuracy);
    fprintf('Confusion Matrix:\n');
    disp(C);
    fprintf('Precision: %.2f%%\n', precision * 100);
    fprintf('Recall: %.2f%%\n', recall * 100);
    fprintf('F1-Score: %.2f%%\n', f1_score);
    fprintf('False Acceptance Rate (FAR): %.2f%%\n', FAR * 100);
    fprintf('False Rejection Rate (FRR): %.2f%%\n', FRR * 100);
    fprintf('EER: %.2f%%\n', EERs(userNum));
    fprintf('==================================================\n');
end

% Display overall performance of the system
fprintf('\nOverall System Performance:\n');
fprintf('Average Accuracy: %.2f%%\n', mean(accuracies));
fprintf('Average Precision: %.2f%%\n', mean(precision_scores));
fprintf('Average Recall: %.2f%%\n', mean(recall_scores));
fprintf('Average F1-Score: %.2f%%\n', mean(f1_scores));
fprintf('Average FAR: %.2f%%\n', mean(FARs));
fprintf('Average FRR: %.2f%%\n', mean(FRRs));
fprintf('Average EER: %.2f%%\n', mean(EERs));

% Visualization for each metric
figure; % Main figure window
subplot(3, 2, 1); % 1st sub plot
bar(accuracies); % accuracy results for each user
title('Accuracy by User'); % figure title
xlabel('User Number'); % x axis label
ylabel('Accuracy (%)'); % y axis label
grid on;

subplot(3, 2, 2);
bar(precision_scores);
title('Precision by User');
xlabel('User Number');
ylabel('Precision (%)');
grid on;

subplot(3, 2, 3);
bar(recall_scores);
title('Recall by User');
xlabel('User Number');
ylabel('Recall (%)');
grid on;

subplot(3, 2, 4);
bar(f1_scores);
title('F1-Score by User');
xlabel('User Number');
ylabel('F1-Score (%)');
grid on;

subplot(3, 2, 5);
bar(EERs);
title('EER by User');
xlabel('User Number');
ylabel('EER (%)');
grid on;