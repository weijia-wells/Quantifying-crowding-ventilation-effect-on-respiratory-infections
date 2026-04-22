
function [qin_male, qin_female, Fmale, Ffemale] = inhalationRateByAgeGender(met)
%INHALATIONRATEBYAGEGENDER  Percentile-specific inhalation rates by age and gender
%
%   [qin_male, qin_female, Fmale, Ffemale] = inhalationRateByAgeGender(met)
%   returns inhalation rates (m³/h) for males and females across 17 age groups
%   and 9 percentiles (5th to 95th), scaled to a user-specified metabolic rate.
%
%   This function implements the comprehensive anthropometric and physiological
%   dataset from the US EPA Exposure Factors Handbook (2011) and follows the
%   CO₂-based estimation method widely used in airborne infection risk modeling.
%
%   Inputs
%   ------
%    met : Activity level in METs (1 MET = resting)
%          e.g., 1.0 (sitting), 1.2 (standing), 1.8 (light office work)
%
%   Outputs
%   -------
%    qin_male/qin_female : tables (9 × 17) of inhalation rate [L/s]
%    Fmale/Ffemale       : struct of griddedInterpolant functions
%                          Example: Fmale.age_21_30y(0.75) → 75th percentile
%
%   Percentiles: 5th, 10th, 15th, 25th, 50th, 75th, 85th, 90th, 95th
%
%   Reference
%   ---------
%   1. U.S. EPA (2011). Exposure Factors Handbook: 2011 Edition. EPA/600/R-09/052F.
%   2. Schofield, W.N. (1985). Predicting basal metabolic rate, new standards and review of previous work. Human nutrition. Clinical Nutrition 39, 5-41.
%   3. Persily & de Jonge (2017) – Carbon dioxide generation rates for building occupants
%
%   Author
%   ------
%   Jia Wei
%   The University of Hong Kong
%   u3554086@connect.hku.hk
%
%   Cite:
%   ------
%   Jia, W., Cheng, P., Hang, J., Qian, H. and Li, Y., 2025. Quantifying crowding-ventilation effect on respiratory infections. 
%   https://doi.org/10.21203/rs.3.rs-7664648/v1
%
%   Last updated: 2025-12-08

    % Input validation
    if nargin < 1 || isempty(met)
        met = 1.0;  % default: seated quiet activity
    end
    if ~isscalar(met) || met <= 0
        error('MET value must be a positive scalar.');
    end
    
    % Percentiles and age group definitions
    p = [0.05, 0.10, 0.15, 0.25, 0.50, 0.75, 0.85, 0.90, 0.95];
    percentileLabels = arrayfun(@(x) sprintf('p%.2d', round(x*100)), p, 'UniformOutput', false);
    
    ageGroups = {...
        'age_0_1mo',   'age_1_3mo',   'age_3_6mo',   'age_6_12mo',  'age_1_2y', ...
        'age_2_3y',    'age_3_6y',    'age_6_11y',   'age_11_16y',  'age_16_21y',...
        'age_21_30y',  'age_30_40y',  'age_40_50y',  'age_50_60y',  'age_60_70y',...
        'age_70_80y',  'age_over80y'};
    
    % Body mass data (kg) – from US EPA 2011 (9 percentiles × 17 age groups)
    bodymass_male = ...
        [3.6	3.6	    4.0	    4.4	    4.8	    5.5	    5.8	    6.2	    6.8
        4.6	    5.0	    5.1	    5.4	    6.1	    6.8	    7.0	    7.2	    7.3
        5.9	    6.4	    6.6	    6.9	    7.5	    8.2	    8.6	    8.8	    9.1
        7.3	    7.9	    8.2	    8.5	    9.4	    10.3	10.6	10.8	11.5
        9.0	    9.7	    10.0	10.5	11.5	12.6	13.2	13.5	14.3
        11.4	12.0	12.2	12.8	14.0	15.2	15.9	16.4	17.0
        13.5	14.4	14.9	15.9	18.1	20.8	22.6	23.8	26.2
        20.0	21.8	22.9	24.8	29.6	36.4	41.2	45.2	51.4
        33.6	36.3	38.9	44.2	55.5	66.5	75.5	81.2	91.8
        54.5	57.6	60.0	63.9	73.1	86.0	96.8	104.0	113.0
        58.7	63.0	66.2	70.7	81.2	94.0	103.0	111.0	123.0
        61.1	65.7	68.7	73.8	84.0	96.5	104.0	110.0	124.0
        64.9	69.5	73.0	77.7	87.4	99.7	109.0	114.0	125.0
        64.1	68.8	71.4	77.0	87.8	99.8	107.0	112.0	123.0
        63.4	67.5	71.6	77.2	86.9	99.4	108.0	113.0	120.0
        60.6	64.6	68.3	73.1	82.1	93.8	98.6	104.0	113.0
        56.7	60.6	63.9	67.2	75.1	84.0	89.4	92.5	100.0].';
    
    bodymass_female = ...
        [3.6	4.0	    4.1	    4.2	    4.6	    4.9	    5.0	    5.2	    5.9
        4.3	    4.6	    4.74	5.1	    5.5	    6.4	    6.6	    6.9	    7.3
        5.5	    5.9	    6.2	    6.4	    7.2	    7.9	    8.2	    8.4	    9.0
        7.1	    7.3	    7.6	    8.0	    8.9	    9.8	    10.3	10.6	11.2
        8.7	    9.1	    9.4	    10.0	11.1	12.2	12.9	13.2	13.7
        10.5	11.0	11.5	12.1	13.2	14.6	15.5	16.2	17.1
        13.5	14.3	14.7	15.6	17.5	19.7	21.3	23.2	26.2
        19.3	20.9	22.0	23.9	29.0	37.3	43.1	46.7	53.4
        34.9	38.6	41.6	45.7	53.3	62.8	70.7	76.5	86.3
        46.2	48.6	51.1	54.5	61.5	73.3	83.4	89.9	99.7
        48.0	51.4	53.8	57.8	67.9	81.4	90.2	98.7	109.0
        50.9	54.0	56.2	60.0	70.2	85.0	95.1	104.0	113.0
        51.7	54.7	57.3	61.7	72.7	88.0	97.8	105.0	118.0
        52.2	55.7	57.9	62.8	73.6	87.7	97.7	105.0	117.0
        51.9	56.5	59.2	63.9	73.9	86.6	95.4	102.0	112.0
        49.6	53.3	55.7	60.3	69.0	79.4	85.6	91.4	98.2
        45.5	48.7	51.3	54.9	62.8	71.8	77.0	80.5	89.1].';
    
    %% Convert body mass → CO₂ production → inhalation rate (m³/h)
    % Constants from literature (Persily & de Jonge, 2017)
    RQ = 0.85;           % Respiratory quotient (average diet)
    F_eCO2 = 0.04;       % Exhaled CO₂ fraction at 1 MET
    conv = RQ * 294/101 * 0.000211;  % L/s
    
    % Schofield (1985) coefficients: BMR (MJ/day) = a×BM(kg) + b
    a_male   = [0.249  0.095  0.074  0.063  0.048  0.049];  % child + adult bands
    b_male   = [-0.127 2.110  2.754  2.896  3.653  2.459];
    a_female = [0.244  0.085  0.056  0.062  0.034  0.038];
    b_female = [-0.130 2.033  2.898  2.036  3.538  2.755];

    % Preallocate
    co2_male = zeros(9,17); 
    co2_female = zeros(9,17);
    
    % co2 emission (L/s)
    ageBands = {1:6, 7:8, 9, 10:11, 12:14, 15:17};
    for k = 1:length(ageBands)
        cols = ageBands{k};
        co2_male(:,cols)   = (bodymass_male(:,cols)   * a_male(k) + b_male(k)) * conv * met;
        co2_female(:,cols) = (bodymass_female(:,cols) * a_female(k) + b_female(k)) * conv * met;
    end
    
    % Final inhalation rate (L/s) = CO₂ production / F_eCO2 scaling
    qin_male   = array2table(co2_male   / F_eCO2, 'RowNames', percentileLabels, 'VariableNames', ageGroups);
    qin_female = array2table(co2_female / F_eCO2, 'RowNames', percentileLabels, 'VariableNames', ageGroups);
    
    %% Create fast interpolant functions (recommended for repeated use)
    Fmale   = struct();
    Ffemale = struct();
    
    for i = 1:17
        field = ageGroups{i};
        Fmale.(field) = griddedInterpolant(p, qin_male{:,i}, 'linear', 'linear');
        Ffemale.(field) = griddedInterpolant(p, qin_female{:,i}, 'linear', 'linear');
        % Fmale.(field)   = @(x) interp1(p, qin_male{:,i}, x, 'linear', 'extrap');
        % Ffemale.(field) = @(x) interp1(p, qin_female{:,i}, x, 'linear', 'extrap');
    end
end