# Acceleration-Based Biometric Authentication

A machine learning project investigating smartphone-based user authentication using accelerometer data and neural networks.

## 🎯 Project Overview

This project explores the feasibility of continuous user authentication using acceleration patterns captured from smartphone sensors. The research compares same-day versus cross-day authentication scenarios and evaluates different feature selection optimization techniques.

## 📊 Key Findings

- **Same-Day Authentication**: Achieved 2.93% Equal Error Rate (EER) with 97.64% average accuracy (Before Optimization)
- **Cross-Day Authentication**: Achieved 2.95% EER with 94.89% average accuracy (Before Optimization)
- **Feature Optimization**: ReliefF and MRMR feature selection methods improved performance by reducing EER to 1.57% (same-day) and 1.10% (cross-day)

## 🔬 Methodology

### Dataset
- **Participants**: 10 users
- **Data Collection**: 2 days (36 samples per day per user)
- **Features**: 131 total (88 time-domain, 43 frequency-domain)
- **Focus**: Time-domain features showed superior performance

### Machine Learning Pipeline
1. **Data Preprocessing**: Feature extraction from accelerometer signals
2. **Scenario Testing**: Same-day (70/30 split) vs Cross-day (train on day 1, test on day 2)
3. **Feature Selection**: ReliefF and MRMR optimization techniques
4. **Classification**: Feedforward Multi-Layer Perceptron (20 neurons)
5. **Evaluation**: EER, F1-score, accuracy, precision, recall

### Authentication Framework
- **Genuine User Samples**: Labeled as class 1
- **Imposter Samples**: Other users' data labeled as class 0  
- **Template Creation**: Reference templates for each user with genuine/imposter ratio optimization

## 📈 Results Summary

| Scenario | Before Optimization | After Optimization | Improvement |
|----------|-------------------|-------------------|-------------|
| Same-Day | 2.93% EER | 1.57% EER | 46% reduction |
| Cross-Day | 2.95% EER | 1.10% EER | 63% reduction |

## 🛠️ Technical Stack

- **Platform**: MATLAB
- **Neural Network**: feedforwardnet (Deep Learning Toolbox)
- **Feature Selection**: relieff(), fscmrmr()
- **Evaluation**: Custom metrics calculation with threshold optimization

## 📁 Repository Structure

```
├── data/                   # Accelerometer datasets (U01-U10)
├── src/
│   ├── EDA/                # Exploratory Data Analysis
│   ├── feature_selection/  # ReliefF and MRMR implementations  
│   └── classification/     # Neural network training/testing
│  
├── results/                # Experimental outputs and visualizations
├── docs/                   # Documentation and research paper
└── README.md
```

## 🚀 Getting Started

### Prerequisites
- MATLAB R2021a or later
- Deep Learning Toolbox
- Statistics and Machine Learning Toolbox


## 📊 Performance Metrics

The system evaluates authentication performance using:
- **Equal Error Rate (EER)**: Point where FAR equals FRR
- **False Acceptance Rate (FAR)**: Imposter acceptance rate
- **False Rejection Rate (FRR)**: Genuine user rejection rate
- **F1-Score**: Harmonic mean of precision and recall

## 🔍 Research Contributions

1. **Cross-temporal Analysis**: First comprehensive study comparing same-day vs cross-day authentication scenarios
2. **Feature Optimization**: Systematic evaluation of ReliefF vs MRMR for biometric feature selection

## ⚠️ Limitations

- Small dataset (10 users) may limit generalizability
- Controlled data collection environment
- Limited neural network architecture exploration

## 🔮 Future Work

- [ ] Expand dataset with more users and longer time periods
- [ ] Implement deep learning architectures (LSTM, CNN)
- [ ] Multi-modal sensor fusion (gyroscope, magnetometer)
- [ ] Real-time mobile application deployment
- [ ] Privacy-preserving authentication mechanisms

## 📚 Related Work

This research builds upon behavioral biometrics and continuous authentication literature, with particular focus on gait-based user identification using smartphone sensors.