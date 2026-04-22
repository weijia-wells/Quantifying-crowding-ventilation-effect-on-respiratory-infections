% =========================================================================
% Supplementary Figure 2 – CFD-derived equivalent clean air supply rate (q_e)
% over time for different ventilation strategies
%
% This script:
%   1. Loads pre-processed CFD simulation data for three ventilation cases
%   2. Extracts time-series of q_e,CFD (numerical) and q_e,approx (theoretical)
%   3. Produces a comparative log-log scatter plot
%
% Ventilation cases:
%   • DV-12m: Displacement ventilation with a baffel, 12 m room length
%   • MV-12m: Mixing ventilation without baffel, 12 m room length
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
% Last updated: 2026-1-25

% ────────────────────────────────────────────────────────────────
% 1. Environment initialization
% ────────────────────────────────────────────────────────────────
clc; close all; clear;

% ────────────────────────────────────────────────────────────────
% 2. Define data location (relative path recommended for portability)
% ────────────────────────────────────────────────────────────────
% Use relative path from current working directory.
% Adjust if the script is moved to a different folder structure.
parentPath = fullfile(fileparts(pwd), 'Source Data\Source Data_CFD');

clean_zone_threshold_str = '001ppm_right';   % Clean zone threshold identifier (0.01 ppm, right zone)

% ────────────────────────────────────────────────────────────────
% 3. Load CFD results for each case
%    (assumes CFDSimulations.m is in path and data folders exist)
% ────────────────────────────────────────────────────────────────

% ── Displacement Ventilation – 12 m ───────────────────────────────
folder_DV12 = fullfile(parentPath, 'CFD_data_DV_12m\');
[~, struct_DV12] = CFDSimulations('V', 104.25, 'V_left', 54, 'cleanzonethreshold_1', clean_zone_threshold_str, 'foldername', folder_DV12);

% ── Mixing Ventilation – 12 m ────────────────────────────────────
folder_MV12 = fullfile(parentPath, 'CFD_data_MV_12m\');
[~, struct_MV12] = CFDSimulations('V', 108, 'V_left', 0, 'cleanzonethreshold_1', clean_zone_threshold_str, 'foldername', folder_MV12);
