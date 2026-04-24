%% CROWING FACTOR vs NORMALIZED INCIDENCE – Validation across 6 epidemiological datasets
%
% • Figure 2d: assume well-mixing (ε = 1) – Jia et al. (2025)
% • Figure S3: assume non-uniform air mixing (ε ≠ 1) – Jia et al. (2025)
%
% Demonstrates universal collapse of respiratory infection incidence from
% six independent outbreaks (influenza, pneumococcus, SARS-CoV-2, common cold)
% onto a single curve defined by the crowding factor C_f = q_c / q_e.
%
% Author
% ------
% Jia Wei
% The University of Hong Kong
% u3554086@connect.hku.hk
%
% Reference
% ---------
% Jia, W., Cheng, P., Hang, J., Qian, H., & Li, Y. (2025).
% Quantifying crowding-ventilation effect on respiratory infections.
% https://doi.org/10.21203/rs.3.rs-7664648/v1
%
% Last updated: 2025-12-09

% Initialization
clc; close all; clear;
rng(123);  % Reproducible

%% Core parameters
qc = 0.5;                  % Clean air equivalent (L/s·person)
Vp = 1:0.1:50;             % Spaciousness (m³/person)
delta_t_12 = 12;           % Long exposure (h)
delta_t_4 = 4;             % Short exposure (h)

epsilon_mean  = 1.0;
epsilon_range = [0.6 1.0];           % Realistic bounds from literature

%% Compute crowding factor C_f = q_c / q_e
qe_12_mean = calcEffectiveCleanFlowrate(qc, Vp, delta_t_12, epsilon_mean);
qe_4_mean = calcEffectiveCleanFlowrate(qc, Vp, delta_t_4, epsilon_mean);

cf_12_mean = qc ./ qe_12_mean;
cf_4_mean = qc ./ qe_4_mean;

% Uncertainty bands
cf_12_low = qc ./ calcEffectiveCleanFlowrate(qc, Vp, delta_t_12, epsilon_range(1));
cf_12_high = qc ./ calcEffectiveCleanFlowrate(qc, Vp, delta_t_12, epsilon_range(2));
cf_4_low = qc ./ calcEffectiveCleanFlowrate(qc, Vp, delta_t_4, epsilon_range(1));
cf_4_high = qc ./ calcEffectiveCleanFlowrate(qc, Vp, delta_t_4, epsilon_range(2));

%% Load and normalize 6 epidemiological datasets
datasets = loadAndNormalizeDatasets(qc, delta_t_12, epsilon_mean);

%% Figure 2d – plots in main text
figure('Position', [100, 100, 1100, 700], 'Color', 'w');
hold on;

% Color palette
color_line = [255, 31, 91]./255;        % Dark red: Crowding factor curve color
colors_scatter = [0, 205, 108; ...      % 1. Bright green: Kawano et al., 2016 (Earthquake shelters, ARI)
                  237, 177, 32; ...     % 2. Medium blue: Walker and Gordon, 1980 (Army camps, influenza)60, 147, 194
                  175, 88, 186; ...     % 3. Magenta/purple: Aligne, 2016 (Army camps, influenza)
                  0, 114, 190; ...      % 4. Orange-yellow: Hoge et al. 1994 (Jail, pheumococcal)
                  77, 190, 238; ...     % 5. Cyan: Leibowitz et al. (2021) (Prisons, COVID-19)
                  162, 20, 47]./255;    % 6. Brown: Sun et al (2011) (Domitorties, common cold)    

yyaxis left;    % Left Y-axis: Normalized incidence rate

% Prediction curves
h_data = gobjects(8,1);
h_data(1) = plot(Vp, cf_12_mean,  '-', 'Color', color_line, 'LineWidth', 2.5); 
h_data(2) = plot(Vp, cf_4_mean,  '--', 'Color', color_line, 'LineWidth', 2.5'); 

% Epidemiological data (with ε = 1)
h_data(3:8) = plotEpidemiologicalData(datasets, colors_scatter, "norm_inc_uniform");

% Formatting
ax = gca;
ax.LineWidth = 2.5;
ax.FontName = 'Arial';
ax.FontSize = 26;
ax.TickDir = "out";
ax.TickLength = [0.015 0.03];
ax.XMinorTick = 'on';    
ax.YMinorTick = 'on';
ax.YColor = 'k';

yticks(0:0.2:1.0);
xlabel('Spaciousness ($m^3$/person)', 'Interpreter', 'Latex', 'FontSize', 32, 'FontName', 'Arial');
ylabel('$C_f$-standardized incidence rate', 'Interpreter', 'Latex', 'FontSize', 30, 'FontName', 'Arial');

% Dual y-axis trick: right axis shows normalized incidence scale
yyaxis right;
ax.YColor = 'k';
ax.YMinorTick = 'on';
ax.TickDir = "out";
ax.Box = 'off';
yticks(0:0.2:1.0);
ylabel('Crowding factor ($C_f$)', 'Interpreter', 'Latex', 'FontSize', 30, 'FontName', 'Arial');

% Legend – clean
lgd = legend(h_data, {
    'Predicted $C_f$: 12 hr, 0.5 L/s per person ($\varepsilon = 1$)';
    'Predicted $C_f$: 4 hr, 0.5 L/s per person ($\varepsilon = 1$)';
    'Kawano et al., 2016 (Earthquake shelters, ARI)';
    'Walker and Gordon, 1980 (Army camps, influenza)';
    'Aligne, 2016 (Army camps, influenza)';
    'Hoge et al., 1994 (Jail, pneumococcal)';
    'Leibowitz et al., 2021 (Prisons, COVID-19)';
    'Sun et al., 2011 (Dormitories, common cold)'}, ...
    'Interpreter', 'Latex', 'Location', 'best', ...
    'FontName', 'Arial', 'FontSize', 18, 'Box','off');
lgd.Position = [0.27, 0.52, 0.7, 0.42]; % [left  bottom  width  height]
hold off;

% % export Figure 2d to folder
% print(gcf, '-dmeta', '-r300', 'Figure2_panel_d.emf');
%% Figure S3 – plots in Supplementary Material S5
figure('Position', [100, 100, 1100, 733], 'Color', 'w');
hold on;

% Color palette
color_line = [255, 31, 91]./255;    % Dark red: Crowding factor curve color
colors_scatter = [0, 205, 108; ...      % 1. Bright green: Kawano et al., 2016 (Earthquake shelters, ARI)
                  237, 177, 32; ...     % 2. Medium blue: Walker and Gordon, 1980 (Army camps, influenza)60, 147, 194
                  175, 88, 186; ...     % 3. Magenta/purple: Aligne, 2016 (Army camps, influenza)
                  0, 114, 190; ...      % 4. Orange-yellow: Hoge et al. 1994 (Jail, pheumococcal)
                  77, 190, 238; ...     % 5. Cyan: Leibowitz et al. (2021) (Prisons, COVID-19)
                  162, 20, 47]./255;    % 6. Brown: Sun et al (2011) (Domitorties, common cold)     

yyaxis left;    % Left Y-axis: Normalized incidence rate

% Prediction curves (with uncertainty shading)
h_data = gobjects(8,1);
fill([Vp, fliplr(Vp)], [cf_12_low, fliplr(cf_12_high)], color_line, ...
    'FaceAlpha', 0.15, 'EdgeColor', 'none');
fill([Vp, fliplr(Vp)], [cf_4_low, fliplr(cf_4_high)], color_line, ...
    'FaceAlpha', 0.08, 'EdgeColor', 'none');

h_data(1) = plot(Vp, cf_12_mean,  '-', 'Color', color_line, 'LineWidth', 2.5); 
h_data(2) = plot(Vp, cf_4_mean,  '--', 'Color', color_line, 'LineWidth', 2.5'); 

% Epidemiological data (with ε = 1 and ε ≠ 1)
h_data(3:8) = plotEpidemiologicalData(datasets, colors_scatter, {"norm_inc_uniform"; "norm_inc_nonuniform"});

% Formatting
ax = gca;
ax.LineWidth = 2.5;
ax.FontName = 'Calibri';
ax.FontSize = 26;
ax.TickDir = "out";
ax.TickLength = [0.015 0.03];
ax.XMinorTick = 'on';    
ax.YMinorTick = 'on';
ax.YColor = 'k';
ylim([0, 1.5]);
yticks(0:0.3:1.5);

xlabel('Spaciousness (m^3/person)', 'FontSize', 30, 'FontName', 'Calibri');
ylabel('$C_f$-standardized incidence rate', 'Interpreter', 'Latex', 'FontSize', 30, 'FontName', 'Calibri');

% Dual y-axis trick: right axis shows normalized incidence scale
yyaxis right;
ax.YMinorTick = 'on';
ax.TickDir = "out";
ax.YColor = 'k';
ylim([0, 1.5]);
yticks(0:0.3:1.5);
ylabel('Crowding factor ($C_f$)', 'Interpreter', 'Latex', 'FontSize', 30, 'FontName', 'Calibri');

% Legend – clean
lgd = legend(h_data, {
    'Predicted $C_f$: 12 hr, 0.5 L/s per person ($\varepsilon = 1$)';
    'Predicted $C_f$: 4 hr, 0.5 L/s per person ($\varepsilon = 1$)';
    'Kawano et al., 2016 (Earthquake shelters, ARI)';
    'Walker and Gordon, 1980 (Army camps, influenza)';
    'Aligne, 2016 (Army camps, influenza)';
    'Hoge et al., 1994 (Jail, pneumococcal)';
    'Leibowitz et al., 2021 (Prisons, COVID-19)';
    'Sun et al., 2011 (Dormitories, common cold)'}, ...
    'Interpreter', 'Latex', 'Location', 'best', ...
    'FontName', 'Times New Roman', 'FontSize', 20, 'Box','off');
lgd.Position = [0.22, 0.58, 0.7, 0.3];
hold off;

% % export Figure S3 to folder
% exportgraphics(gcf, 'E:\OneDrive - The University Of Hong Kong\Research\Research\2021-2022\crowding\Submit\Nature Communication\Crowding data\Crowding figures\Fig.S3.png', 'Resolution', 330); % 330 dpi

%% ———————————————————————— Local functions ————————————————————————
function datasets = loadAndNormalizeDatasets(qc, delta_t, epsilon_mean)
    % Returns struct array with all 6 datasets + normalized incidence
    
    % 1. Kawano et al. (2016): Earthquake shelters, Acute Respiratory Infection (ARI) incidence (/10,000 persons per day)
    datasets(1) = normalizeDataset(...
        [3;6.6;9;12;18;24;30;33], [30;16;15;16;10;12;3;1], ...
        'Kawano et al. (2016)', [0.60 0.80]);
    
    % 2. Walker & Gordon (1980): Army camps, influenza incidence (proportion)
    datasets(2) = normalizeDataset(...
        [12.77;13.70;15.79;23.92;26.48], [24.5;20.8;19.3;13.6;9.3], ...
        'Walker & Gordon (1980)', [0.75 0.90]);
    
    % 3. Aligne (2016): Army camps, influenza incidence (/1,000 persons)
    datasets(3) = normalizeDataset(...
        [10.03;10.26;10.48;11.15;15.61;16.72;17.50], [267;286;160;90.5;87.7;74;25.4], ...
        'Aligne (2016)', [0.85 1.00]);
    
    % 4. Hoge et al. (1994): Jail, pneumococcal attack rate
    datasets(4) = normalizeDataset(...
        [6.503;7.200;10.452;16.955], [4.4;7.3;3.1;0], ...
        'Hoge et al. (1994)', [0.50 0.70]);
    
    % 5. Leibowitz et al. (2021): Prisons, COVID-19 attack rate
    datasets(5) = normalizeDataset(...
        [30.16;14.90;11.31], [1900;3000;4050], ...
        'Leibowitz et al. (2021)', [0.60 0.85]);
    
    % 6. Sun et al. (2011): Dormitories, common cold attack rate (fixed typo: "Domitorties" → "Dormitories")
    datasets(6) = normalizeDataset(...
        [16.67;12.50;8.33], [0.7;1;1.6], ...
        'Sun et al. (2011)', [0.8 1.0]);
    
    function ds = normalizeDataset(Vp, inc, name, eps_range)
        ds.name = name;
        ds.Vp = Vp;
        ds.inc_raw = inc;
        
        % Normalize using ε = 1 (main result)
        ds.norm_inc_uniform = normalizeIncidence(inc, Vp, qc, delta_t, epsilon_mean);
        
        % Uncertainty from ε
        ds.norm_inc_nonuniform  = normalizeIncidence(inc, Vp, qc, delta_t, mean(eps_range(:)));
    end
    
    function norm_inc = normalizeIncidence(inc, Vp, qc, dt, eps)
        [~, idx_max] = max(inc);
        Vp_max = Vp(idx_max);
        qe_max = calcEffectiveCleanFlowrate(qc, Vp_max, dt, eps);
        Cf_max = qc / qe_max;
        norm_inc = inc / inc(idx_max) * Cf_max;
    end
end

function h = plotEpidemiologicalData(datasets, colors, variablenames)
    numVariables = height(variablenames);
    
    h = gobjects(6,1);
    markers = 's^podh'; %'s^ooos'; 'so^dp<'
    markersSize1 = [180, 140, 180, 160, 160, 180];
    markersSize2 = [120, 90, 150, 120, 100, 120];
    
    for i = 1:numVariables
        variablename = variablenames{i};
        if ismember(variablename,"norm_inc_uniform")
            for j = 1:6
                ds = datasets(j);
                h(j) = scatter(ds.Vp, ds.(variablename), markersSize1(j), colors(j, :), markers(j), "filled", "MarkerEdgeColor", colors(j, :), 'LineWidth', 1.5);
            end
        elseif ismember(variablename,"norm_inc_nonuniform")
            for j = 1:6
                ds = datasets(j);
                scatter(ds.Vp, ds.(variablename), markersSize2(j), 'w', markers(j), "filled", "MarkerEdgeColor", colors(j, :), 'LineWidth', 1.2);
            end
        end
    end
end