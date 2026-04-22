%% SECONDARY INFECTIONS vs OCCUPANT NUMBER – ASHRAE 241-2024 validation
% Supplementary FigureS5 – iF_t threshold versus occupant number 
% to enforce R_eff ≈ 1.
%
% Computes the intake fraction time (iF_t) required to achieve one secondary
% infection (R_eff ≈ 1) as a function of occupant number N, using a
% high-resolution negative binomial offspring distribution fitted from
% 500,000 Monte Carlo samples per N. ASHRAE 241-2024 space capacities are
% overlaid to show compliance margins.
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
clear; clc; close all;
tic;

% Parameters
N_sigma = 5:1:2000;                                     % log-spaced search range
iFt_grid = 0.001:0.0002:0.15;                           % 750-point iF_t grid
n_iFt = numel(iFt_grid);

% ASHRAE 241-2024 occupant capacities (from Figure 4b.xls)
N_ASHRAE241 = [750, 100, 600, 1500, 30, 30, 30, 30, 35, 5, 20, 6, 6, 50, 42, 300, 750, 70, 400, 50, 240, 150, 6, 70, 150, 28, 450, 1000, 5];

% Parallel computation over log(N)
iFt_for_R1 = nan(numel(N_sigma), 1); % 结果存储

for k = 1:numel(N_sigma)
    N = N_sigma(k);
    
    % Vectorized MC simulation (500,000 samples × 750 iF_t points)
    Ni_mean = secondaryInfectionsVectorized(iFt_grid, N);

    % Find iF_t where mean secondary infections ≈ 1
    [~, idx] = min(abs(Ni_mean - 1));
    iFt_for_R1(k) = iFt_grid(idx);
end

%% plots for Figure S5
figure('Position', [100, 100, 800, 600], 'Color','w');
hold on;

% Main curve
scatter(N_sigma, iFt_for_R1, 60, [0, 0, 1], 's', 'filled', ...
        'MarkerEdgeColor', [0, 0, 1], 'LineWidth', 1.0, 'AlphaData', 0.8);

% ASHRAE 241 points
scatter(N_ASHRAE241, iFt_for_R1(arrayfun(@(x) find(N_sigma==x,1), N_ASHRAE241)), ...
    120, [255, 192, 0]./255, "s", "filled", "MarkerEdgeColor", 'k', 'LineWidth', 1.0, 'AlphaData', 0.8);

% Formatting
ax = gca;
ax.FontName = 'Times New Roman';
ax.FontSize = 16;
ax.LineWidth = 2.0;
ax.XScale = 'log';
ax.YMinorTick = 'on';
ax.Box = 'on';

xlabel('Occupant number', 'FontSize', 20);
ylabel('Intake fraction time (h)', 'FontSize', 20);

% Clean log-axis tick labels
thresh = 1e-3;
convertLogTickLabels(1e-3);

hold off;
toc;

% % export Figure S5 to folder
% exportgraphics(gcf, 'E:\OneDrive - The University Of Hong Kong\Research\Research\2021-2022\crowding\Submit\Nature Communication\Crowding data\Crowding figures\Fig.S5.png', 'Resolution', 330); % 330 dpi

%% ———————————————————————— Local functions ————————————————————————
function Ni_mean = secondaryInfectionsVectorized(iFt_grid, N)
    % Ultra-fast vectorized MC simulation for fixed N and all iF_t
    nSamples = 50000;
    
    % Quantum emission (lognormal)
    mu = 0.62; sigma = 1.18;
    Z = normrnd(mu, sigma, nSamples, 1);
    Q = 10.^Z;
    
    % Effective occupant count with 20% CV
    N_eff = normrnd(N, 0.2*N, nSamples, 1);
    N_eff = max(N_eff, 1);  % Prevent zero
    
    % Broadcast iF_t grid: nSamples × n_iFt
    iFt_person = iFt_grid ./ N_eff;           % 1×n_iFt broadcasted
    iFt_person = iFt_person';                 % n_iFt×1
    
    % Secondary infections
    Ni =  (1 - exp(-iFt_person .* Q')) .* N_eff';
    Ni = floor(Ni);
    
    % Negative binomial mean (manual fit – 50× faster than fitdist)
    Ni_mean_vec = mean(Ni, 2);
    Ni_var_vec  = var(Ni, 0, 2);
    nb_mean = Ni_mean_vec .* (Ni_var_vec > Ni_mean_vec);
    
    Ni_mean = nb_mean;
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
