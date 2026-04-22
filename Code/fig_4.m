%% ASHRAE 62.1-2022 & 241-2024: Intake Fraction Time (iFt) vs Spaciousness
%
% Key results:
% • ASHRAE 62.1-2022: iFt ranges 0.00002-0.2 hours, and the increase trend
%                     of qc with Vp is large.
% • ASHRAE 241-2024:  iFt ranges 0.003-0.1 hours, and no significant trend
%                     between qc and Vp exists.
% • Fixed q_inh = MET×0.1 L/s (dashed markers) highlights ventilation dominance
% • Populational-inhalaion rate is used in Figure S10 for comparison. 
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
met_base = 1.0;
[~, ~, Fmale, Ffemale] = inhalationRateByAgeGender(met_base);
nsd = 0.93; % h⁻¹ (SARS-CoV-2 typical value)
[ASHRAE_62p1, ASHRAE_241] = ASHRAEstandardsData(nsd); % load data using ASHRAEstandardsData.m

ageGroups = fieldnames(Fmale);  % 17 age bands

%% 2. Monte Carlo simulation (vectorized & fast)
nSamplesPerType = 20000;  % Total samples per space type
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
ASHRAE_62p1 = addSummaryStats(ASHRAE_62p1);

for k = 1:height(ASHRAE_241)
    [qin_s, iFt_s] = sampleSpaceType(ASHRAE_241(k,:));
    ASHRAE_241.qin_samples{k} = qin_s;
    ASHRAE_241.iFt_samples{k} = iFt_s;
end
ASHRAE_241 = addSummaryStats(ASHRAE_241);

%% 3.1 Figure 4a: ASHRAE 62.1-2022 – iFt vs Vp (color = exposure duration)
figure('Position', [100, 100, 990, 660], 'Color', 'w');
hold on; box on;

exposureDurations = unique(ASHRAE_62p1.("exposureDuration (h)"));
colors62 = [239 31 91; 0 205 108; 0 154 222; 175 88 186; 132 60 12; 0 0 0]/255;
legend_handles = [];

for k = 1:numel(exposureDurations)
    dur = exposureDurations(k);
    idx = ASHRAE_62p1.("exposureDuration (h)") == dur;   
 
    % round markers for fixed q_inh = MET×0.1 L/s
    h = scatter(ASHRAE_62p1.("Vp (m3/person)")(idx), ASHRAE_62p1.iFt_qin01_h(idx), 120, colors62(k,:), "o", "filled");
    legend_handles = [legend_handles, h];
end

% Formatting
ax = gca;  
ax.FontName = 'Times New Roman';  
ax.FontSize = 20;                 
ax.LineWidth = 2.0;               
ax.XScale = 'log';
ax.YScale = 'log';
xlim([1, 200]);
ylim([5e-6, 1]);

xlabel('Spaciousness (m^3/person)', 'FontSize', 28);
ylabel('Intake fraction time (h)', 'FontSize', 28);
legend(legend_handles, {'0.1 hr', '0.5 hr', '1.0 hr', '2.0 hr', '4.0 hr', '8.0 hr'}, ...
    'FontName', 'Times New Roman', 'FontSize', 20, 'Box','off');

% Clean log-axis tick labels
convertLogTickLabels(1e-4);
hold off;

% % export Figure 4a to folder
% exportgraphics(gcf, 'E:\OneDrive - The University Of Hong Kong\Research\Research\2021-2022\crowding\Submit\Nature Communication\Crowding data\Crowding figures\Fig.4a.png', 'Resolution', 330); % 330 dpi

%% 3.2. Figure 4c: ASHRAE 62.1-2022 – qc vs Vp with linear fit
figure('Position', [100, 100, 990, 660]);
hold on; box on;

scatter(ASHRAE_62p1.("Vp (m3/person)"), ASHRAE_62p1.("qc_CleanAirEquivalent (L/s.p)"), 120, [91, 155, 213]./255, "o", "filled");

% Linear fit
x = ASHRAE_62p1.("Vp (m3/person)");
y = ASHRAE_62p1.("qc_CleanAirEquivalent (L/s.p)");
valid = ~isnan(x) & ~isnan(y);
p = polyfit(x(valid), y(valid), 1);
xfit = linspace(min(x(valid)), max(x(valid)), 100);
yfit = polyval(p, xfit);
R2 = 1 - sum((y(valid) - polyval(p, x(valid))).^2) / sum((y(valid) - mean(y(valid))).^2);

plot(xfit, yfit, '--', 'Color', [0.3, 0.3, 0.3], 'LineWidth', 3.0);
text(mean(xfit)*1, mean(yfit)*0.3, ...
    sprintf('$q_c = %.2fV_p + %.2f$\n$R^2 = %.2f$', p(1), p(2), R2), ...
     'Interpreter', 'Latex', 'FontSize', 20, 'FontName', 'Times New Roman', ...
     'Color', [0.3, 0.3, 0.3], ...
     'HorizontalAlignment', 'center');  % 左对齐，确保两行符号对齐

% Formatting
ax = gca;
ax.FontName = 'Times New Roman';
ax.FontSize = 20;                 
ax.LineWidth = 2.0;
ax.XScale = 'log';
ax.YMinorTick = "on";
xlim([1, 200]);
yticks(0:20:80);

xlabel('Spaciousness (m^3/person)', 'FontSize', 28);
ylabel('Clean air equivalent (L/s.p)', 'FontSize', 28);

% Clean log-axis tick labels
xt = xticks;  
xtl = arrayfun(@num2str, xt, 'UniformOutput', false);
xticklabels(xtl); 

% % export Figure 4c to folder
% exportgraphics(gcf, 'E:\OneDrive - The University Of Hong Kong\Research\Research\2021-2022\crowding\Submit\Nature Communication\Crowding data\Crowding figures\Fig.4c.png', 'Resolution', 330); % 330 dpi

%% 4.1 Figure 4b: ASHRAE 241-2024 – iFt vs Vp
figure('Position', [100, 100, 990, 660], 'Color', 'w');
hold on; box on;

scatter(ASHRAE_241.("Vp (m3/person)"), ASHRAE_241.iFt_qin01_h, 120, [255, 192, 0]./255, "o", "filled", 'LineWidth', 2.0);

% Formatting
ax = gca;
ax.FontName = 'Times New Roman';
ax.FontSize = 20; 
ax.LineWidth = 2.0; 
ax.XScale = 'log';
ax.YScale = 'log';
xlim([1, 200]);
ylim([5e-6, 1]);

xlabel('Spaciousness (m^3/person)', 'FontSize', 28);
ylabel('Intake fraction time (h)', 'FontSize', 28);

% Clean log-axis tick labels
convertLogTickLabels(1e-4);

% % export Figure 4b to folder
% exportgraphics(gcf, 'E:\OneDrive - The University Of Hong Kong\Research\Research\2021-2022\crowding\Submit\Nature Communication\Crowding data\Crowding figures\Fig.4b.png', 'Resolution', 330); % 330 dpi

%% 4.2. Figure 4d: ASHRAE 241-2024 – qc vs Vp with linear fit
figure('Position', [100, 100, 990, 660], 'Color', 'w');
hold on; box on;

scatter(ASHRAE_241.("Vp (m3/person)"), ASHRAE_241.("qc_CleanAirEquivalent (L/s.p)"), 120, [91, 155, 213]./255, "o", "filled");

% Linear fit
x = ASHRAE_241.("Vp (m3/person)");
y = ASHRAE_241.("qc_CleanAirEquivalent (L/s.p)"); 
valid = ~isnan(x) & ~isnan(y);
p = polyfit(x(valid), y(valid), 1);
xfit = linspace(min(x(valid)), max(x(valid)), 100);
yfit = polyval(p, xfit);
R2 = 1 - sum((y(valid) - polyval(p, x(valid))).^2) / sum((y(valid) - mean(y(valid))).^2);

plot(xfit, yfit, '--', 'Color', [0.3, 0.3, 0.3], 'LineWidth', 3.0);
text(mean(xfit)*1, mean(yfit)*0.3, ...
    sprintf('$q_c = %.2fV_p + %.2f$\n$R^2 = %.2f$', p(1), p(2), R2), ...
     'Interpreter', 'Latex', 'FontSize', 20, 'FontName', 'Times New Roman', ...
     'Color', [0.3, 0.3, 0.3], ...
     'HorizontalAlignment', 'center');

% Formatting
ax = gca;  
ax.FontName = 'Times New Roman';  % Academic font
ax.FontSize = 20;                 % Base font size
ax.LineWidth = 2.0;               % Axes border thickness
ax.XScale = 'log';
ax.YMinorTick = "on";
xlim([1, 200]);
ylim([0, 80]);
yticks(0:20:80);

xlabel('Spaciousness (m^3/person)', 'FontSize', 28);
ylabel('Clean air equivalent (L/s.p)', 'FontSize', 28);

% Clean log-axis tick labels
xt = xticks; 
xtl = arrayfun(@num2str, xt, 'UniformOutput', false);
xticklabels(xtl);

% % export Figure 4d to folder
% exportgraphics(gcf, 'E:\OneDrive - The University Of Hong Kong\Research\Research\2021-2022\crowding\Submit\Nature Communication\Crowding data\Crowding figures\Fig.4d.png', 'Resolution', 330); % 330 dpi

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
