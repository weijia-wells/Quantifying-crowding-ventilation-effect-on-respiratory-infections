%% INTAKE FRACTION TIME (iFt) vs SPACIOUSNESS: Population-level analysis
% 
% This script performs a Monte Carlo simulation of age- and sex-specific
% inhalation rates across the U.S. population, then computes the intake
% fraction time (iFt) as a function of spaciousness (Vp) under two extreme
% ventilation scenarios (very low vs very high) and three activity levels
% (MET = 1, 2, 4).
%
% The results clearly demonstrate:
%   • At high ventilation (qc ≈ 100 L/s·p), iFt is nearly independent of Vp
%     in crowded spaces — a hallmark of clean air equivalent dominance.
%   • At low ventilation (qc = 0.5 L/s·p), iFt collapses dramatically with Vp,
%     showing the power of VTAC.
%   • Activity level (MET) has a linear effect on iFt — doubling MET doubles risk.
%
% This figure is a supplementary figure for Figure 2a in Jia et al. (2025)
%
% Author
% ------
% Jia Wei
% The University of Hong Kong
% u3554086@connect.hku.hk
%
% Cite:
% ------
% Jia, W., Cheng, P., Hang, J., Qian, H. and Li, Y., 2025. Quantifying crowding-ventilation effect on respiratory infections. 
% https://doi.org/10.21203/rs.3.rs-7664648/v1
%
% Last updated: 2025-12-09

% Initialization
clc; close all; clear;

%% 1. Load age- and sex-specific inhalation rates
met_base = 1.0; % Base activity level (all scaling is relative to this)
[qin_male, qin_female, Fmale, Ffemale] = inhalationRateByAgeGender(met_base);

% Extract field names (17 age groups, valid MATLAB identifiers)
ageGroups = fieldnames(Fmale);

%% 2. Monte Carlo sampling across U.S. population demographics
nSamples = 50000;      % High resolution for smooth statistics

% U.S. age distribution (2023), https://censusreporter.org/profiles/01000US-united-states/
% 0 to 9 years: 0.11;   10 to 19 years: 0.13; 20 to 29 years: 0.13;     
% 30 to 39 years: 0.14; 40 to 49 years: 0.13; 50 to 59 years: 0.12
% 60 to 69 years: 0.12; 70 to 79 years:0.08;  over 80 years: 0.04
agePop = [0.11/10/12*1;         ... % Birth to 1 month
    0.11/10/12*2;               ... % 1 to <3 months
    0.11/10/12*3;               ... % 3 to <6 months
    0.11/10/12*6;               ... % 6 to <12 months
    0.11/10*1;                  ... % 1 to <2 years
    0.11/10*1;                  ... % 2 to <3 years
    0.11/10*3;                  ... % 3 to <6 years
    0.11/10*4 + 0.13/10*1;      ... % 6 to <11 years
    0.13/10*5;                  ... % 11 to <16 years
    0.13/10*4 + 0.13/10*1;      ... % 16 to <21 years
    0.13/10*9;                  ... % 20 to 29 years: 0.13
    0.14;                       ... % 30 to 39 years: 0.14
    0.13;                       ... % 40 to 49 years: 0.13
    0.12;                       ... % 50 to 59 years: 0.12
    0.12;                       ... % 60 to 69 years: 0.12
    0.08;                       ... % 70 to 79 years:0.08
    0.04];                      ... % over 80 years: 0.04
agePop = agePop(:) / sum(agePop);  % Normalize

% Pre-allocate inhalation rate samples
qin_samples = zeros(nSamples, 1);

rng(42);  % For reproducibility
idx = randsample(1:17, nSamples, true, agePop);  % Sample age groups by population weight

for i = 1 : 17
    mask = (idx == i);
    n = sum(mask);
    if n == 0, continue; end

    p = rand(n, 1);                    % Random percentile (0–1)
    q_male   = Fmale.(ageGroups{i})(p);
    q_female = Ffemale.(ageGroups{i})(p);

    gender = randi(2, n, 1);           % 50/50 male/female
    q = q_male .* (gender == 1) + q_female .* (gender == 2);
    
    qin_samples(mask) = q;      % L/s at MET = 1.0
end

%% 3. Define simulation parameters
delta_t = 1;                                        % Exposure duration [h]
Vp = logspace(log10(2), log10(1e5), 200);           % Spaciousness [m³/person]
qc_low  = 0.5;                                      % Very low ventilation  [L/s·p]
qc_high = 100;                                      % Extremely high ventilation [L/s·p]
METs = [1, 2, 4];

%% 4. Compute effective clean flow rate qe for both qc values
qe_low = calcEffectiveCleanFlowrate(qc_low, Vp, delta_t);
qe_high = calcEffectiveCleanFlowrate(qc_high, Vp, delta_t);

%% 5. Compute intake fraction time iFt = (q_inh × MET × Δt) / qe
iFt = struct();
for k = 1:3
    met = METs(k);
    q_inh = qin_samples * met;  % Scale inhalation rate linearly with MET

    iFt.(['low_met' num2str(met)])  = q_inh * delta_t ./ qe_low;
    iFt.(['high_met' num2str(met)]) = q_inh * delta_t ./ qe_high;
end

%% 6. Generate publication-quality figure
figure('Position', [100, 100, 800, 640], 'Color', 'w');
hold on; grid on; box on;

% Colors (colorblind-friendly palette)
colors  = [0 0 1;       % Blue
    0 0.8039 0.4235;    % Green
    1 0 0];             % Red
alpha_fill = 0.25;

% Low ventilation (dashed lines)
for k = 1:3
    met = METs(k);
    data = iFt.(['low_met' num2str(met)]);
    shadedErrorBar(Vp, data, {@mean, @std}, ...
        'lineprops', {'--', 'Color', colors(k,:), 'LineWidth', 2.5}, ...
        'patchSaturation', alpha_fill);
end

% High ventilation (solid lines)
for k = 1:3
    met = METs(k);
    data = iFt.(['high_met' num2str(met)]);
    shadedErrorBar(Vp, data, {@mean, @std}, ...
        'lineprops', {'-', 'Color', colors(k,:), 'LineWidth', 2.5}, ...
        'patchSaturation', alpha_fill);
end

% Formatting – Nature Communications style
ax = gca;
ax.FontName = 'Times New Roman';
ax.FontSize = 16;
ax.LineWidth = 1.5;
ax.XScale = 'log';
ax.YScale = 'log';
ax.GridLineStyle = '--';
ax.GridAlpha = 0.7;
ax.TickLength = [0.02 0.04];

xlim([1, 5e4]);
ylim([1e-4, 1]);

xlabel('Spaciousness (m^3/person)', 'FontSize', 20);
ylabel('Intake fraction time (h)', 'FontSize', 20);

% Custom Legend
legend({ ...
    'q_c = 0.5 L/s·p, MET = 1.0', ...
    'q_c = 0.5 L/s·p, MET = 2.0', ...
    'q_c = 0.5 L/s·p, MET = 4.0', ...
    'q_c = 100 L/s·p, MET = 1.0', ...
    'q_c = 100 L/s·p, MET = 2.0', ...
    'q_c = 100 L/s·p, MET = 4.0'}, ...
    'Location', 'best', 'FontName', 'Times New Roman', 'FontSize', 16, 'EdgeColor', 'none');    % Clean, borderless legend

% Clean log-axis tick labels
convertLogTickLabels(1e-4);

hold off;

disp('Analysis complete. Figure ready for publication.');

%% ———————————————————————— Local functions ————————————————————————
function convertLogTickLabels(thresh)
    %CONVERTLOGTICKLABELS  Clean numeric tick labels on log-scale axes
    %
    %   convertLogTickLabels(thresh) replaces MATLAB's default exponential
    %   notation (e.g., '10^3') on log-scale axes with plain numeric labels
    %   (e.g., '1000', '0.001'). This is essential for high-quality figures
    %   in journals such as Nature Communications, Science Advances, and PNAS.
    %
    %   Input
    %   -----
    %    thresh : Threshold below which scientific notation is forced to fixed-point
    %             format with 5 decimal places (default = 1e-3).
    %             Example: values < 1e-3 → '0.0005' instead of '5e-4'
    %
    %   Usage (place at the end of your plotting script as a subfunction)
    %   ----------------------------------------------------------------
    %   ax.XScale = 'log'; ax.YScale = 'log';
    %   % ... plotting code ...
    %   convertLogTickLabels(1e-3);  % Call after finalizing axes
    %
    %   Author: Jia Wei, The University of Hong Kong
    %   Version: 1.1 | 2025-12-09
    
    if nargin < 1 || isempty(thresh)
        thresh = 1e-3;  % Default: clean up values below 0.001
    end
    
    % ───── X-axis ─────
    xt = xticks;
    if ~isempty(xt)
        xtl = arrayfun(@(x) num2str(x, '%.10g'), xt, 'UniformOutput', false);
        xticklabels(xtl);
    end
    
    % ───── Y-axis ─────
    yt = yticks;
    if ~isempty(yt)
        ytl = cell(size(yt));
        for i = 1:numel(yt)
            if abs(yt(i)) < thresh && yt(i) ~= 0
                ytl{i} = sprintf('%.5f', yt(i));     % Fixed 5 decimal places for tiny values
            else
                ytl{i} = sprintf('%.10g', yt(i));    % Clean integer or compact form
            end
        end
        yticklabels(ytl);
    end
end