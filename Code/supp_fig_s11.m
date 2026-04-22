%% ASHRAE 62.1-2022 & 241-2024: Intake Fraction Time (iFt) vs Spaciousness
% Supplementary Figure 11 – Population-averaged iFt across 89 + 29 built-environment types
%
% This script:
% 1. Loads your final polished functions:
%    • inhalationRateByAgeGender.m
%    • ASHRAEstandardsData.m
%    • calcEffectiveCleanFlowrate.m
% 2. Performs high-resolution Monte Carlo sampling (40,000 per space type)
%    using realistic U.S. age/sex demographics and activity-specific MET values
% 3. Computes intake fraction time iFt = q_inh × Δt / q_e
% 4. Generates two publication-perfect figures:
%    • Supp_Fig_S11a: ASHRAE 62.1-2022 (89 space types) – colored by exposure duration
%    • Supp_Fig_S11b: ASHRAE 241-2024 (29 high-risk spaces) – highlighted in gold
%
% Author
% ------
% Jia Wei
% The University of Hong Kong
% u3554086@connect.hku.hk
%
% Reference
% ---------
% Jia, W., et al. (2025). Quantifying crowding-ventilation effect on respiratory infections.
% https://doi.org/10.21203/rs.3.rs-7664648/v1
%
% Last updated: 2025-12-09

% Initialization
clc; close all; clear;

%% 1. Load core functions and data
met_base = 1.0; % Base activity level (all scaling is relative to this)
[~, ~, Fmale, Ffemale] = inhalationRateByAgeGender(met_base);   % load population-level inhalation rate at base met
nsd = 0.93;  % h⁻¹ (SARS-CoV-2 typical value, van Doremalen et al., Nature 2020)
[ASHRAE_62p1, ASHRAE_241] = ASHRAEstandardsData(nsd); % load data using ASHRAEstandardsData.m

ageGroups = fieldnames(Fmale);  % 17 age bands

%% 2. Monte Carlo simulation for all space types (vectorized + fast)
nSamplesPerType = 20000;  % Total samples per space type (10k male + 10k female)
rng(42);  % Reproducible

% Pre-allocate results
ASHRAE_62p1.qin_samples = cell(height(ASHRAE_62p1),1);
ASHRAE_62p1.iFt_samples = cell(height(ASHRAE_62p1),1);
ASHRAE_241.qin_samples  = cell(height(ASHRAE_241),1);
ASHRAE_241.iFt_samples  = cell(height(ASHRAE_241),1);

% Sample function (local)
sampleSpaceType = @(table_row) ...
    sampleInhalationAndiFt(table_row, Fmale, Ffemale, ageGroups, nSamplesPerType);

% Apply to both standards
for k = 1:height(ASHRAE_62p1)
    [qin_s, iFt_s] = sampleSpaceType(ASHRAE_62p1(k,:));
    ASHRAE_62p1.qin_samples{k} = qin_s;
    ASHRAE_62p1.iFt_samples{k} = iFt_s;
end
for k = 1:height(ASHRAE_241)
    [qin_s, iFt_s] = sampleSpaceType(ASHRAE_241(k,:));
    ASHRAE_241.qin_samples{k} = qin_s;
    ASHRAE_241.iFt_samples{k} = iFt_s;
end

%% 3. Compute summary statistics
ASHRAE_62p1 = addSummaryStats(ASHRAE_62p1);
ASHRAE_241 = addSummaryStats(ASHRAE_241);

%% 4. Supp_Fig_S11a: ASHRAE 62.1-2022 – iFt vs Vp (color = exposure duration)
figure('Position', [100, 100, 800, 640], 'Color', 'w');
hold on; box on;

exposureDurations = unique(ASHRAE_62p1.("exposureDuration (h)"));
colors62 = [239 31 91; 0 205 108; 0 154 222; 175 88 186; 132 60 12; 0 0 0]/255;

legendEntries = [];
for k = 1:numel(exposureDurations)
    dur = exposureDurations(k);
    idx = ASHRAE_62p1.("exposureDuration (h)") == dur;
    
    Vp = ASHRAE_62p1.("Vp (m3/person)")(idx);
    iFt_med = ASHRAE_62p1.iFt_median_h(idx);
    q1 = ASHRAE_62p1.iFt_Q1_h(idx);
    q3 = ASHRAE_62p1.iFt_Q3_h(idx);
    lower = q1 - 1.5*(q3 - q1);
    upper = q3 + 1.5*(q3 - q1);

    h = errorbar(Vp, iFt_med, iFt_med-lower, upper-iFt_med, ...
        's', 'MarkerSize', 12, 'MarkerFaceColor', colors62(k,:), ...
        'Color', 'k', 'LineWidth', 1);
    legendEntries = [legendEntries, h(1)];
    
    % Hollow markers for fixed q_inh = MET×0.1 L/s
    scatter(Vp, ASHRAE_62p1.iFt_qin01_h(idx), 50, 'w', 's', 'filled', ...
        'MarkerEdgeColor', colors62(k,:), 'LineWidth', 1.4);
end

% Final formatting
ax = gca;
ax.FontName = 'Times New Roman';
ax.FontSize = 20;                 
ax.LineWidth = 1.5;               
ax.XScale = 'log';
ax.YScale = 'log';
ax.TickLength = [0.02 0.04];
ylim([5e-6, 1]);
xlim([1, 200]);

xlabel('Spaciousness (m^3/person)', 'FontSize', 24, 'FontName', 'Times New Roman');
ylabel('Intake fraction time (h)', 'FontSize', 24, 'FontName', 'Times New Roman');
legend(legendEntries, {'0.1 hr', '0.5 hr', '1.0 hr', '2.0 hr', '4.0 hr', '8.0 hr'}, 'FontName', 'Times New Roman', 'FontSize', 16, 'Box','on');

% Clean log-axis tick labels
convertLogTickLabels(1e-4);
hold off;

%% 5. Supp_Fig_S11b: ASHRAE 241-2024 – High-risk spaces
figure('Position', [100, 100, 800, 640], 'Color', 'w');
hold on; box on;

gold = [255, 192, 0]./255;

Vp241 = ASHRAE_241.("Vp (m3/person)");
iFt_med = ASHRAE_241.iFt_median_h;
q1 = ASHRAE_241.iFt_Q1_h;
q3 = ASHRAE_241.iFt_Q3_h;
lower = q1 - 1.5*(q3-q1);
upper = q3 + 1.5*(q3-q1);

errorbar(Vp241, iFt_med, iFt_med-lower, upper-iFt_med, ...
    's', 'MarkerSize', 12, 'MarkerFaceColor', gold, ...
    'Color', 'k', 'LineWidth', 1);

scatter(Vp241, ASHRAE_241.iFt_qin01_h, 50, 'w', "s", "filled", ...
    "MarkerEdgeColor", gold, 'LineWidth', 1.4);

% Final formatting
ax = gca; 
ax.FontName = 'Times New Roman';  
ax.FontSize = 20;                 
ax.LineWidth = 1.5;               
ax.XScale = 'log';
ax.YScale = 'log';
ax.TickLength = [0.02 0.04];
ylim([5e-6, 1]);
xlim([1, 200]);

xlabel('Spaciousness (m^3/person)', 'FontSize', 24);
ylabel('Intake fraction time (h)', 'FontSize', 24);

% Clean log-axis tick labels
convertLogTickLabels(1e-4);
hold off;

%% ———————————————————————— Local functions ————————————————————————
function [qin_s, iFt_s] = sampleInhalationAndiFt(row, Fm, Ff, ageGroups, nSamples)
    % Extract data
    ageDist = row.age_population_percentage{1};
    met     = row.typicalMET;
    delta_t = row.("exposureDuration (h)");
    qc = row.("qc_CleanAirEquivalent (L/s.p)");
    Vp = row.("Vp (m3/person)");
    qe      = calcEffectiveCleanFlowrate(qc, Vp, delta_t);                                        
    
    % Sample
    nTotal = nSamples * 2;  % 50/50 male/female
    ageIdx = randsample(1:17, nTotal, true, ageDist);
    
    qin = zeros(nTotal,1);
    for a = 1:17
        idx = (ageIdx == a);
        n = sum(idx);
        if n==0, continue; end
        p = rand(n,1);
        q_male = Fm.(ageGroups{a})(p);
        q_female = Ff.(ageGroups{a})(p);
        gender = randi(2,n,1);
        qin(idx) = (gender==1).*q_male + (gender==2).*q_female;
    end
    
    qin_s  = qin * met;                    % L/s
    iFt_s  = qin_s * delta_t / qe;         % hours
end

function T = addSummaryStats(T)
    n = height(T);
    med = zeros(n,1); q1 = med; q3 = med;
    for i = 1:n
        data = T.iFt_samples{i};
        med(i) = median(data);
        q1(i)  = prctile(data,25);
        q3(i)  = prctile(data,75);
    end
    
    delta_t = T.("exposureDuration (h)");
    qc = T.("qc_CleanAirEquivalent (L/s.p)");
    Vp = T.("Vp (m3/person)");

    T.iFt_median_h = med;
    T.iFt_Q1_h     = q1;
    T.iFt_Q3_h     = q3;
    T.iFt_qin01_h  = T.typicalMET * 0.1 .* delta_t ./ ...
                     calcEffectiveCleanFlowrate(qc, Vp, delta_t)';                    
end

function convertLogTickLabels(thresh)  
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