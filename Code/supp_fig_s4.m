% =========================================================================
% Supplementary Figure 4 – Environmental Virus Deactivation
%
% Description:
%   This script computes and visualizes the theoretical viral deactivation 
%   rate across varying spatial microclimates. Specifically, it maps the 
%   decay rate as a function of environmental temperature and relative 
%   humidity using an established empirical model.
%
% Operations:
%   1. Defines the parameter space for temperature (10-35°C) and RH (10-90%).
%   2. Computes the biological decay rate based on a multi-variable regression.
%   3. Constrains the decay rate to a physiological half-life threshold.
%   4. Generates a high-resolution contour heatmap (Supplementary Figure 4).
%
% Author:
%   Jia Wei (u3554086@connect.hku.hk)
%   The University of Hong Kong
%
% Reference:
%   Jia, W., Cheng, P., Hang, J., Qian, H., & Li, Y. (2025). 
%   Quantifying crowding-ventilation effect on respiratory infections.
%   Preprint: https://doi.org/10.21203/rs.3.rs-7664648/v1
%
% Last updated: January 2026
% =========================================================================


%% 1. Environment initialization
clc; close all; clear;

%% 2. Parameter Space Definition
% Define linear spaces for temperature (°C) and relative humidity (%)
temperature_vec = linspace(10, 35, 50);
relativehumidity_vec = linspace(10, 90, 40);

% Generate 2D grid coordinates for the environmental matrix
[temperature, relativehumidity] = meshgrid(temperature_vec, relativehumidity_vec);

% Assume zero simulated sunlight (e.g., typical indoor environments)
sunlight = 0;

%% 3. Viral Deactivation Rate Computation
% Calculate the empirical decay rate based on environmental interactions.
% Equation coefficients are derived from baseline empirical studies.
nd = 60*(0.16030 + 0.04018*(temperature - 20.615)/10.585 + 0.02176 * (relativehumidity - 45.235)/28.665 + 0.14369*(sunlight-0.95)/0.95 ...
    +0.02636*(temperature - 20.615).*(sunlight - 0.95)/10.585/0.95);

% Impose a biological lower bound on the decay rate.
% The empirical function is physically constrained to a maximum half-life of 6.43 hours.
nd = max(log(2)/6.43, nd);

%% 4. Heatmap Visualization
% Initialize figure with publication-quality dimensions
figure('Position', [100, 100, 800, 600]);

% Generate pseudocolor plot
pcolor(temperature_vec, relativehumidity_vec, nd); % 或 imagesc(X, Y, Z)
shading interp; % Apply smooth color interpolation across grid cells

% Configure colormap ('turbo' provides perceptually uniform, high-contrast visualization)
colorbar;
colormap('turbo'); 
caxis([min(nd(:)), max(nd(:))]); % Set dynamic range based on calculated matrix

% Configure axes and aesthetics for Nature Communications standards
xlabel('Temperature (°C)');
ylabel('Relative humidity (%)');

% Apply rigorous scientific formatting to the axes
ax = gca;
ax.FontSize = 18;
ax.FontName = 'Times New Roman';
ax.TickDir = 'out';
ax.LineWidth = 1.2;
ax.Box = 'on';
grid on;

% ============================== END OF SCRIPT ==============================