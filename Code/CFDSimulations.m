% foldername = 'CFD_data_all_left\';
% foldername = 'data_CFD_oulet_change\';
% foldername = 'CFD_data_DV_190s\';
% foldername = 'CFD_data_DV_380s\';
% foldername = 'CFD_data_DV_3000s\';
% foldername = 'CFD_data_DV_0.15ms_4100s\';
% foldername = 'CFD_data_DV_0.15ms_5000s\';
% foldername = 'CFD_data_outlet_right_up_source_15000s\';

function [def, structDomain_1, structDomain_2] = CFDSimulations(varargin)
%% 1. Parameters & Configuration
def = struct(....
    'qeConst', 0.005 * 10^6, ...                    % CO2 emission rate, ppm*L/s
    'qc', 7.5, ...                                  % clean air equivalent, L/s
    'V', 104.25, ...                                % volume of whole room, m3
    'V_left', 54, ...                               % volume of contaminant zone, m3
    'epsilon_steady', 3.36, ...                     % steady-state air distribution effectiveness of whole room
    'lines_cutoff', 1:0, ...                        % lines in the original CFD simulation data to cut off
    'ismoment', false, ...                           % each moment value if true, otherwise time-averaged estimation
    'isepsilonchanging', true, ...                  % use variable epsilon if true, otherwise use steady-state value
    'isqe_approximatedEquation', false, ...         % use qe^1.25 = (eps*qc)^1.25 + qvt^1.25 if true, otherwise use qe = eps*qc/(1-Ct)
    'cleanzonethreshold_1', '001ppm_right', ...       % threshold ppm to include volume in clean zone into control domain 1
    'cleanzonethreshold_2', '0ppm', ...             % threshold ppm to include volume in clean zone into control domain 2, '0ppm' means that all the room is included
    'foldername', 'CFD_data_outlet_right_up_source_15000s\' ...   % folder path to store CFD simulation data
    );

% Allow user to override defaults with name-value pairs
if ~isempty(varargin)
    for i = 1:2:length(varargin)
        def.(varargin{i}) = varargin{i+1};
    end
end
%% 2. Data Import
% average CO2 concentrations (ppm)
structCO2 = struct();
[structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_outlet', [def.foldername, 'outlet_c-rfile.out'], 'CO2', def.lines_cutoff);
[structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg', [def.foldername, 'avg_co2_output_ppm-rfile.out'], 'CO2', def.lines_cutoff);
[structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_001ppm', [def.foldername, 'avg_co2_output_001ppm-rfile.out'], 'CO2', def.lines_cutoff);
[structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_01ppm', [def.foldername, 'avg_co2_output_01ppm-rfile.out'], 'CO2', def.lines_cutoff);
[structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_1ppm', [def.foldername, 'avg_co2_output_1ppm-rfile.out'], 'CO2', def.lines_cutoff);
[structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_10ppm', [def.foldername, 'avg_co2_output_10ppm-rfile.out'], 'CO2', def.lines_cutoff);
if def.V_left ~= 0
    [structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_left', [def.foldername, 'avg_co2_ppm_l-rfile.out'], 'CO2', def.lines_cutoff);
    [structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_001ppm_left', [def.foldername, 'avg_co2_output_001ppm_l-rfile.out'], 'CO2', def.lines_cutoff);
    [structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_01ppm_left', [def.foldername, 'avg_co2_output_01ppm_l-rfile.out'], 'CO2', def.lines_cutoff);
    [structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_1ppm_left', [def.foldername, 'avg_co2_output_1ppm_l-rfile.out'], 'CO2', def.lines_cutoff);
    [structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_10ppm_left', [def.foldername, 'avg_co2_output_10ppm_l-rfile.out'], 'CO2', def.lines_cutoff);
    [structCO2, ~, ~] = dataloadAndPreprocess(structCO2, 'CO2_avg_right', [def.foldername, 'avg_co2_ppm_r-rfile.out'], 'CO2', def.lines_cutoff);
end

% volumes (m3)
structVolumes = struct();
[structVolumes, ~, ~] = dataloadAndPreprocess(structVolumes, 'volume_001ppm', [def.foldername, 'vol_high_co2_001ppm-rfile.out'], 'volume', def.lines_cutoff);
[structVolumes, ~, ~] = dataloadAndPreprocess(structVolumes, 'volume_01ppm', [def.foldername, 'vol_high_co2_01ppm-rfile.out'], 'volume', def.lines_cutoff);
[structVolumes, ~, ~] = dataloadAndPreprocess(structVolumes, 'volume_1ppm', [def.foldername, 'vol_high_co2_1ppm-rfile.out'], 'volume', def.lines_cutoff);
[structVolumes, ~, ~] = dataloadAndPreprocess(structVolumes, 'volume_10ppm', [def.foldername, 'vol_high_co2_10ppm-rfile.out'], 'volume', def.lines_cutoff);
if def.V_left ~= 0
    [structVolumes, ~, ~] = dataloadAndPreprocess(structVolumes, 'volume_001ppm_left', [def.foldername, 'vol_high_co2_001ppm_l-rfile.out'], 'volume', def.lines_cutoff);
    [structVolumes, ~, ~] = dataloadAndPreprocess(structVolumes, 'volume_01ppm_left', [def.foldername, 'vol_high_co2_01ppm_l-rfile.out'], 'volume', def.lines_cutoff);
    [structVolumes, ~, ~] = dataloadAndPreprocess(structVolumes, 'volume_1ppm_left', [def.foldername, 'vol_high_co2_1ppm_l-rfile.out'], 'volume', def.lines_cutoff);
    [structVolumes, ~, ~] = dataloadAndPreprocess(structVolumes, 'volume_10ppm_left', [def.foldername, 'vol_high_co2_10ppm_l-rfile.out'], 'volume', def.lines_cutoff);
end
%% 3. Data Preprocessing & Alignment
% Sync all variables to the same TimestepSec
% [CO2_outlet, CO2_avg, CO2_avg_001ppm, CO2_avg_01ppm, CO2_avg_1ppm, CO2_avg_10ppm, CO2_avg_left, CO2_avg_001ppm_left, CO2_avg_01ppm_left, CO2_avg_1ppm_left, CO2_avg_10ppm_left, ...
%     volume_001ppm, volume_01ppm, volume_1ppm, volume_10ppm, volume_001ppm_left, volume_01ppm_left, volume_1ppm_left, volume_10ppm_left] = syncVariablesByTime(CO2_outlet, CO2_avg, CO2_avg_001ppm, CO2_avg_01ppm, CO2_avg_1ppm, CO2_avg_10ppm, ...
%     CO2_avg_left, CO2_avg_001ppm_left, CO2_avg_01ppm_left, CO2_avg_1ppm_left, CO2_avg_10ppm_left, ...
%     volume_001ppm, volume_01ppm, volume_1ppm, volume_10ppm, volume_001ppm_left, volume_01ppm_left, volume_1ppm_left, volume_10ppm_left);
% [structCO2, structVolumes] = syncVariablesByTime(structCO2, structVolumes);

if def.V_left ~= 0
    % Right-zone estimations
    structCO2.CO2_avg_001ppm_right = calculateRightZoneConcen(structCO2.CO2_avg_001ppm, structCO2.CO2_avg_001ppm_left, structVolumes.volume_001ppm, structVolumes.volume_001ppm_left);
    structCO2.CO2_avg_01ppm_right = calculateRightZoneConcen(structCO2.CO2_avg_01ppm, structCO2.CO2_avg_01ppm_left, structVolumes.volume_01ppm, structVolumes.volume_01ppm_left);
    structCO2.CO2_avg_1ppm_right = calculateRightZoneConcen(structCO2.CO2_avg_1ppm, structCO2.CO2_avg_1ppm_left, structVolumes.volume_1ppm, structVolumes.volume_1ppm_left);
    structCO2.CO2_avg_10ppm_right = calculateRightZoneConcen(structCO2.CO2_avg_10ppm, structCO2.CO2_avg_10ppm_left, structVolumes.volume_10ppm, structVolumes.volume_10ppm_left);

    structVolumes.volume_001ppm_right = estimatevolumesRightZone_ppm(structVolumes.volume_001ppm, structVolumes.volume_001ppm_left);
    structVolumes.volume_01ppm_right = estimatevolumesRightZone_ppm(structVolumes.volume_01ppm, structVolumes.volume_01ppm_left);
    structVolumes.volume_1ppm_right = estimatevolumesRightZone_ppm(structVolumes.volume_1ppm, structVolumes.volume_1ppm_left);
    structVolumes.volume_10ppm_right = estimatevolumesRightZone_ppm(structVolumes.volume_10ppm, structVolumes.volume_10ppm_left);
end
%% Construct struct for various control domains
if def.V_left ~= 0
    % Control Domain 1: left zone + right zone (>threshold ppm), including
    % volume and concentration.
    structDomain_1 = struct();
    if ismember(def.cleanzonethreshold_1, "0ppm")
        structDomain_1.cleanzonethreshold = '0ppm';
        structDomain_1.domainRange = 'Whole room';
        structDomain_1.('volumeTable') = def.V;
        structDomain_1.('concentrationTable') = structCO2.CO2_avg;
    else
        structDomain_1.cleanzonethreshold = def.cleanzonethreshold_1;
        structDomain_1.domainRange = ['wholeContaminantZone + ', 'threshold_', def.cleanzonethreshold_1, '_CleanZone'];
        structDomain_1.('volumeTable') = structVolumes.(['volume_', structDomain_1.cleanzonethreshold])(:, 1:3);
        structDomain_1.('volumeTable').volume = def.V_left + structDomain_1.('volumeTable').volume;
        [structDomain_1.('volumeTable'), ~, ~] = calculate_avg_concentration(structDomain_1.('volumeTable'), 'volume');

        structDomain_1.('concentrationTable') = structCO2.CO2_avg_left(:, 1:3);
        structDomain_1.('concentrationTable').CO2 = (structCO2.CO2_avg_left.CO2 * def.V_left + structCO2.(['CO2_avg_', structDomain_1.cleanzonethreshold]).CO2 .* structVolumes.(['volume_', structDomain_1.cleanzonethreshold]).volume) ./ structDomain_1.('volumeTable').volume;
        [structDomain_1.('concentrationTable'), ~, ~] = calculate_avg_concentration(structDomain_1.('concentrationTable'), 'CO2');
    end
else
    % 当 V_left == 0 时，创建一个空的 structDomain_1，避免调用时报错
    structDomain_1 = struct();          % 或者 structDomain_1 = [];
    structDomain_1.domainRange = 'Not used (V_left = 0)';
    fprintf('【提醒】V_left = 0，structDomain_1 未创建，已返回空结构体。\n');
end

% Control Domain 2: whole room, including volume and concentration.
structDomain_2 = struct();
if ismember(def.cleanzonethreshold_2, "0ppm")
    structDomain_2.cleanzonethreshold = '0ppm';
    structDomain_2.domainRange = 'Whole room';
    structDomain_2.('volumeTable') = def.V;
    structDomain_2.('volume') = structVolumes.volume_001ppm(:, 1:3);
    structDomain_2.('volume').volume = def.V .* ones(height(structVolumes.volume_001ppm), 1);
    [structDomain_2.('volume'), ~, ~] = calculate_avg_concentration(structDomain_2.('volume'), 'volume');
    structDomain_2.('concentrationTable') = structCO2.CO2_avg;
else
    structDomain_2.cleanzonethreshold = def.cleanzonethreshold_2;
    structDomain_2.domainRange = ['wholeContaminantZone + ', 'threshold_', def.cleanzonethreshold_2, '_CleanZone'];
    structDomain_2.('volumeTable') = structVolumes.(['volume_', structDomain_2.cleanzonethreshold])(:, 1:3);
    structDomain_2.('volumeTable').volume = def.V_left + structDomain_2.('volumeTable').volume;
    [structDomain_2.('volumeTable'), ~, ~] = calculate_avg_concentration(structDomain_2.('volumeTable'), 'volume');

    structDomain_2.('concentrationTable') = structCO2.CO2_avg_left(:, 1:3);
    structDomain_2.('concentrationTable').CO2 = (structCO2.CO2_avg_left.CO2 * def.V_left + structCO2.(['CO2_avg_', structDomain_2.cleanzonethreshold]).CO2 .* structVolumes.(['volume_', structDomain_2.cleanzonethreshold]).volume) ./ structDomain_2.('volumeTable').volume;
    [structDomain_2.('concentrationTable'), ~, ~] = calculate_avg_concentration(structDomain_2.('concentrationTable'), 'CO2');
end

%% 4. Calculation of qe (L/s) from CFD simulation data
% Calculate qe (L/s)
colName = iif(def.ismoment, "CO2", "timeaveragedCO2");
calcQE  = @(tab) def.qeConst ./ (tab{:, colName} - 400);
if def.V_left ~= 0
    structDomain_1.qe_CFD       = calcQE(structDomain_1.concentrationTable);
end
structDomain_2.qe_CFD       = calcQE(structDomain_2.concentrationTable);

%% 5. Physics Approximation
% Use a single calculation loop/function to avoid the 4-way elseif
if def.V_left ~= 0
    structDomain_1 = computePhysics(structDomain_1, structCO2, def.qc, def.epsilon_steady, def.ismoment, def.isepsilonchanging, def.isqe_approximatedEquation, def);
end
structDomain_2 = computePhysics(structDomain_2, structCO2, def.qc, def.epsilon_steady, def.ismoment, def.isepsilonchanging, def.isqe_approximatedEquation, def);

%% 6. Visualization
if def.V_left ~= 0
    plotfigures2('ismoment', def.ismoment, 'isepsilonchanging', def.isepsilonchanging, 'volume_01ppm_room', structVolumes.volume_001ppm, ...
        'volume_01ppm_domain_1', structDomain_1.volumeTable, 'epsilon_avg_domain_1', structDomain_1.epsilon, 'qe_avg_domain_1', structDomain_1.qe_CFD, 'qe_approx_domain_1', structDomain_1.qe_approx, ...
        'volume_01ppm_domain_2', structDomain_2.volume, 'epsilon_avg_domain_2', structDomain_2.epsilon, 'qe_avg_domain_2', structDomain_2.qe_CFD, 'qe_approx_domain_2', structDomain_2.qe_approx);
else
    plotfigures('ismoment', def.ismoment, 'isepsilonchanging', def.isepsilonchanging, 'volume_01ppm_room', structVolumes.volume_001ppm, ...
        'volume_01ppm_domain', structDomain_2.volume, 'epsilon_avg_domain', structDomain_2.epsilon, 'qe_avg_domain', structDomain_2.qe_CFD, 'qe_approx_domain', structDomain_2.qe_approx);
end
end

%% Helper Function
function outletcrfile = importfile(filename, varname, dataLines)
% Input handling

% If dataLines is not specified, define defaults
if nargin < 3
    dataLines = [4, Inf];
end

% Set up the Import Options and import the data
opts = delimitedTextImportOptions("NumVariables", 3);

% Specify range and delimiter
opts.DataLines = dataLines;
opts.Delimiter = " ";

% Specify column names and types
opts.VariableNames = ["Var1", "VarName2", "Timestep"];
opts.SelectedVariableNames = ["VarName2", "Timestep"];
opts.VariableTypes = ["string", "double", "double"];

% Specify file level properties
opts.ExtraColumnsRule = "ignore";
opts.EmptyLineRule = "read";
opts.ConsecutiveDelimitersRule = "join";
opts.LeadingDelimitersRule = "ignore";

% Specify variable properties
opts = setvaropts(opts, "Var1", "WhitespaceRule", "preserve");
opts = setvaropts(opts, "Var1", "EmptyFieldRule", "auto");

% Import the data
outletcrfile = readtable(filename, opts);

outletcrfile.TimestepSec = outletcrfile.Timestep;

% rename the variablename
outletcrfile.(varname) = outletcrfile.("VarName2");
outletcrfile = removevars(outletcrfile, "VarName2");

% adjust these raw CO2 values less than 400ppm. 
if ismember(varname, "CO2")
    outletcrfile{outletcrfile.(varname) <400, varname} = 400;
end

outletcrfile.Timestep = outletcrfile.Timestep ./3600;
end

function [c_table, timestep, timelength] = calculate_avg_concentration(c_table, varname)
%CALCULATE_AVG_CONCENTRATION 计算每个时间步的平均浓度
% 输入参数：
%   c_source - 列向量，源浓度数据（每个元素对应一个时刻的浓度值）
%   dt       - 列向量/标量，时间步长（若为列向量，长度需与c_source一致；若为标量，代表所有时间步长相同）
% 输出参数：
%   avg_concentration - 列向量，每个时刻的平均浓度（长度与c_source一致）
%
% 计算规则：
%   第1个时刻：平均浓度 = 源数据第1时刻浓度（初始条件，无前期数据）
%   第n个时刻(n>1)：平均浓度(n) = 平均浓度(n-1) + (c_source(n-1) + c_source(n))/2 * dt(n)

    c_source = c_table.(varname);
    dt = zeros(size(c_source));
    dt(2:end) = c_table.TimestepSec(2:end) - c_table.TimestepSec(1:end-1);
    dt(1) = dt(2);
    
    t = c_table.TimestepSec;
    
    % 初始化平均浓度向量
    avg_concentration = zeros(size(c_source));
    % 第一个时刻的平均浓度（初始条件）
    avg_concentration(1) = c_source(1);
    
    % 迭代计算后续时刻的平均浓度
    for i = 2:length(c_source)
        % avg_concentration(i) = ((avg_concentration(i-1)*t(i-1) + c_source(i) * dt(i)))/t(i);
        avg_concentration(i) = ((avg_concentration(i-1)*t(i-1) + (c_source(i-1) + c_source(i))/2 * dt(i)))/t(i);
    end

    c_table.(['timeaveraged', varname]) = avg_concentration;
    timestep = dt;
    timelength = t;
end

function [myStruct, timestep, timelength] = dataloadAndPreprocess(myStruct, varnameinStruct, filename, varname, lines_cutoff)
% Import files
outletcrfile = importfile(filename, varname);

% exclude some lines
outletcrfile(lines_cutoff,:) = [];

% Calculate the average value for the varname and added to outletcrfile
[outletcrfile, timestep, timelength] = calculate_avg_concentration(outletcrfile, varname);

% Add table outletcrfile to myStruct as varnameinSturct
myStruct.(varnameinStruct) = outletcrfile;
end

function varargout = syncVariablesByTime(varargin)
    % SYNCVARIABLESBYTIME Aligns multiple tables based on the 'TimestepSec' column.
    % It identifies the shortest table and filters all others to match its timestamps.
    % Usage: [A, B, C] = syncVariablesByTime(A, B, C)

    % 1. Get the number of rows for each input
    rowCounts = cellfun(@(x) size(x, 1), varargin);
    
    % 2. Check if alignment is even necessary
    if all(rowCounts == rowCounts(1))
        fprintf('Success: All %d variables already have %d rows.\n', nargin, rowCounts(1));
        varargout = varargin;
        return;
    end

    % 3. Identify the Baseline (the variable with the minimum rows)
    [minRows, minIdx] = min(rowCounts);
    maxRows = max(rowCounts);
    baselineVar = varargin{minIdx};
    
    % Ensure the baseline has the required column
    if ~any(strcmp('TimestepSec', baselineVar.Properties.VariableNames))
        error('Variable at index %d is missing the "TimestepSec" column.', minIdx);
    end
    
    baselineTS = baselineVar.TimestepSec;
    warning('Row mismatch: Range %d to %d. Syncing all to %d rows based on TimestepSec.', ...
            minRows, maxRows, minRows);

    % 4. Align all variables to the baseline timestamps
    adjustedVars = cell(1, nargin);
    for i = 1:nargin
        currentVar = varargin{i};
        
        % Check if TimestepSec exists in the current variable
        if any(strcmp('TimestepSec', currentVar.Properties.VariableNames))
            % Logic: Keep only rows where TimestepSec exists in the baseline
            idx = ismember(currentVar.TimestepSec, baselineTS);
            adjustedVars{i} = currentVar(idx, :);
            
            % Secondary check: If multiple rows have same timestamp, 
            % ensure the final count matches exactly
            if size(adjustedVars{i}, 1) > minRows
                 adjustedVars{i} = adjustedVars{i}(1:minRows, :);
            end
        else
            % If it's a simple array without column names, just truncate
            warning('Variable %d has no TimestepSec. Applying simple truncation.', i);
            adjustedVars{i} = currentVar(1:minRows, :);
        end
    end

    % 5. Assign to output
    varargout = adjustedVars;
end

function CO2_avg_right = calculateRightZoneConcen(CO2_avg, CO2_avg_left, V, V_left)
CO2_avg_right = CO2_avg(:, 1:3);
if size(V, 2)==1 && size(V_left, 2)==1
    CO2_avg_right.CO2 = (CO2_avg.CO2.*V - CO2_avg_left.CO2.*V_left) ./ (V - V_left);
else
    CO2_avg_right.CO2(:) = (CO2_avg.CO2.*V.volume - CO2_avg_left.CO2.*V_left.volume) ./ (V.volume - V_left.volume);
    CO2_avg_right.CO2(isnan(CO2_avg_right.CO2)) = 400;
end
[CO2_avg_right, ~, ~] = calculate_avg_concentration(CO2_avg_right, 'CO2');
end

function V_extra_001ppm = estimatevolumesRightZone_ppm(volume_001ppm, volume_001ppm_left)
V_extra_001ppm = volume_001ppm(:, 1:3);
V_extra_001ppm.volume = V_extra_001ppm.volume - volume_001ppm_left.volume;
[V_extra_001ppm, ~, ~] = calculate_avg_concentration(V_extra_001ppm, 'volume');
end

function structDomain = computePhysics(structDomain, structCO2, qc, epsilon_steady, ismoment, isepsilonchanging, isqe_approximatedEquation, def)

dt = structDomain.concentrationTable.Timestep;
Vol = structDomain.volumeTable;

% calculation of qe_theory
if height(Vol) == 1 && ~isepsilonchanging
    eps = epsilon_steady;
    ach = 3.6 .* eps .* qc ./ Vol;
    idx_taylor = (ach .* dt) < 1e-5;

    if ismoment
        % Moment-based Physics
        qe = (eps .* qc) ./ (1 - exp(-ach .* dt));
        qe(idx_taylor) = Vol ./ 3.6 ./ dt(idx_taylor);
    else
        % Time-averaged Physics
        if isqe_approximatedEquation
            qe = ((eps .* qc).^1.25 + (2 .* Vol ./ 3.6 ./ dt).^1.25).^0.8;
        else
            Ct = (1 - exp(-ach .* dt)) ./ (ach .* dt);
            qe = (eps .* qc) ./ (1 - Ct);
            qe(idx_taylor) = 2 .* Vol./ 3.6 ./ dt(idx_taylor);
        end
    end
elseif height(Vol) == 1 && isepsilonchanging
    % epsilon(t) here is time-averaged value before time t
    colName = "timeaveragedCO2";
    calcEps = @(tab) (structCO2.CO2_outlet{:, colName} - 400) ./ (tab{:, colName} - 400);
    structDomain.epsilon  = calcEps(structDomain.concentrationTable);
    if structDomain.epsilon(1) == inf || isnan(structDomain.epsilon(1))
        structDomain.epsilon(1) = 0;
        warning('initial room-averaged CRE is inf or nan in running %s... \n', def.foldername);
    end
    
    if sum(structDomain.epsilon < 0)
        structDomain.epsilon(structDomain.epsilon < 0) = 0;
        warning('partial of room-averaged CRE is less than 0 in running %s... \n', def.foldername);
    end

    % 赋值epsilon and prepare parameters
    eps = structDomain.epsilon;
    ach = 3.6 .* eps .* qc ./ Vol;
    idx_taylor = (ach .* dt) < 1e-5;

    if ismoment
        % Moment-based Physics
        qe = (eps .* qc) ./ (1 - exp(-ach .* dt));
        qe(idx_taylor) = Vol ./ 3.6 ./ dt(idx_taylor);
    else
        % Time-averaged Physics
        if isqe_approximatedEquation
            error('Approximated equation of time-averaged qe for the constant volume and variable epsilon have not yet been developed.');
        else
            % construct the internal term k for integral expression
            k = (1 - exp(-ach .* dt)) ./ ach;
            idx_taylor = (ach .* dt) < 1e-5;
            k(idx_taylor) = dt(idx_taylor);

            % calculate qe using qe = V*t/∫k(t)dt /3.6
            qe = Vol .* dt ./ cumtrapz(dt, k) ./ 3.6;
        end
    end
elseif height(Vol) ~= 1
    % epsilon(t) here is moment value at time t
    colName = "timeaveragedCO2";
    calcEps = @(tab) (structCO2.CO2_outlet{:, colName} - 400) ./ (tab{:, colName} - 400);
    structDomain.epsilon  = calcEps(structDomain.concentrationTable);
    if structDomain.epsilon(1) == inf
        structDomain.epsilon(1) = 0;
    end
    
    % construct new middle variable
    structDomain.epsDVol = Vol(:, 1:2);
    structDomain.epsDVol.timeaveragedepsDVol = structDomain.epsilon ./ Vol.timeaveragedvolume;

    ach = 3.6 .* structDomain.epsDVol.('timeaveragedepsDVol') .* qc;
    idx_taylor = (ach .* dt) < 1e-5;

    if ismoment
        % Moment-based Physics
        qe = (ach .* Vol.volume ./ 3.6) ./ (1 - exp(-ach .* dt));
        qe(idx_taylor) = Vol.volume(idx_taylor) ./ 3.6 ./ dt(idx_taylor);
    else
        % Time-averaged Physics
        if isqe_approximatedEquation
            error('Approximated equation of time-averaged qe for the variable volume and variable epsilon have not yet been developed.');
        else
            % construct the internal term k for integral expression
            k = (1 - exp(-ach .* dt)) ./ ach ./ Vol.volume;
            idx_taylor = (ach .* dt) < 1e-5;
            k(idx_taylor) = dt(idx_taylor) ./ Vol.volume(idx_taylor);
            
            % calculate qe using qe = t/∫k(t)dt /3.6
            qe = dt ./ cumtrapz(dt, k) ./ 3.6;
        end
    end
end

% add theory qe into structDomain
structDomain.qe_approx = qe;
structDomain.absoluteerror_qe = structDomain.qe_CFD - structDomain.qe_approx;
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

function plotfigures(varargin)
def = struct(...
    'ismoment', true, ...                           % plot each moment value if true; otherwise plot time-averaged value
    'isepsilonchanging', true, ...                  % use each moment or time-averaged epsilon if true; otherwise use steady-state epsilon value
    'volume_01ppm_room', '', ...                    % volume for c >400.01 ppm
    'volume_01ppm_domain', '', ...                  % space volume under the control domain
    'epsilon_avg_domain', '', ...                   % epsilon value used in the control domain
    'qe_avg_domain', '', ...                        % effective clean flow rate in the control domain, qe = S/c_avg using CFD simulations
    'qe_approx_domain', '', ...                     % effective clean flow rate in the control domain, qe = qc/(1-Ct) using our theory
    'manuscriptSetting', true ...                       % manuscript figure setting
    );

% Allow user to override defaults with name-value pairs
if ~isempty(varargin)
    for i = 1:2:length(varargin)
        def.(varargin{i}) = varargin{i+1};
    end
end

% Delete the time = 0 seconds as the qe= inf
if def.volume_01ppm_domain.Timestep(1) == 0 && isinf(def.qe_approx_domain(1))
    def.volume_01ppm_domain(1, :) = [];
    def.epsilon_avg_domain(1, :) = [];
    def.qe_avg_domain(1, :) = [];
    def.qe_approx_domain(1, :) = [];
end

%% plots epsilon
figure('Position', [100, 100, 1000, 600], 'Color', 'w');
hold on; 

color_right = [175, 88, 186]/255;       % 左轴深紫色
scatter(3600*def.volume_01ppm_domain.Timestep, def.epsilon_avg_domain, 60, color_right, 's', "filled");

% Formatting
ax = gca;
ax.LineWidth = 2.5;
ax.FontName = 'Arial';
ax.FontSize = 22;
ax.TickDir = "out";
ax.TickLength = [0.015 0.03];
ax.XMinorTick = 'on';    
ax.YMinorTick = 'on';
% ax.XScale = 'log';

xlabel('Time (s)', 'FontSize', 24);
if def.ismoment
    ylabel('$\varepsilon_{t}$', 'Interpreter', 'Latex', 'FontSize', 24);
    title('moment value', 'Interpreter', 'Latex');
else
    ylabel('$\varepsilon_{t}$', 'Interpreter', 'Latex', 'FontSize', 24);
    title('time-averaged value', 'Interpreter', 'Latex');
end

%% plots qe
figure('Position', [100, 100, 1000, 600], 'Color', 'w');
hold on; 

% 左/右轴颜色
color_right = [175, 88, 186]/255;       % 左轴深紫色

yyaxis left;
h1 = scatter(3600*def.volume_01ppm_domain.Timestep, def.qe_avg_domain, 80, color_right, 'o', "filled");
h2 = scatter(3600*def.volume_01ppm_domain.Timestep, def.qe_approx_domain, 50, 'white', 's', 'filled', "MarkerEdgeColor", color_right, 'LineWidth', 1);

% Formatting
ax = gca;
ax.YScale = 'log';
ax.XScale = 'log';

yyaxis right;
h3 = plot(3600*def.volume_01ppm_domain.Timestep, def.volume_01ppm_domain.volume, ':', 'Color', color_right, 'LineWidth', 3.5);
h4 = plot(3600*def.volume_01ppm_room.Timestep, def.volume_01ppm_room.volume, '--', 'Color', 'k', 'LineWidth', 3);
ylim([0.1, 200]);

% Formatting
ax = gca;
ax.LineWidth = 2;
ax.FontName = 'Arial';
ax.FontSize = 22;
ax.TickDir = "out";
ax.TickLength = [0.015 0.03];
ax.XMinorTick = 'on';    
ax.YMinorTick = 'on';
ax.YScale = 'log';
ax.XScale = 'log';
xlim([1, 2e4]);

yyaxis left;
ax.YColor = 'k';
xlabel('Time (s)', 'FontSize', 36);
ylabel('$q_e$ (L/s)', 'Interpreter', 'Latex', 'FontSize', 36);

yyaxis right;
ax.YColor = 'k';
ylabel('$V_p$ $(m^3)$', 'Interpreter', 'Latex', 'FontSize', 36);

% Clean log-axis tick labels
convertLogTickLabels(1e-4);

if ~def.manuscriptSetting
    if def.ismoment && def.isepsilonchanging
        title('moment value \& $\varepsilon_{t}$', 'Interpreter', 'Latex');
    elseif def.ismoment && ~def.isepsilonchanging
        title('moment value \& $\varepsilon_{steady}$', 'Interpreter', 'Latex');
    elseif ~def.ismoment && def.isepsilonchanging
        title('time-averaged value \& $\varepsilon_{t}$', 'Interpreter', 'Latex');
    elseif ~def.ismoment && ~def.isepsilonchanging
        title('time-averaged value \& $\varepsilon_{steady}$', 'Interpreter', 'Latex');
    end
end

legend([h1, h2, h3, h4], {'Whole room: q$_{e, CFD}$', 'Whole room: $q_{e, theory}$', 'Whole room: $V_p$', '$V_{p, c \ge 400.01 ppm}$'}, ...
    'Interpreter', 'Latex', 'Location', 'northeast', 'FontSize', 17, 'Box', 'off');
set(gcf, 'Color', 'white'); % 将当前图窗背景设为白色
hold off;

%%
figure('Position', [100, 100, 1000, 600], 'Color', 'w');
hold on; 
scatter(3600*def.volume_01ppm_domain.Timestep, def.qe_avg_domain  ./ def.qe_approx_domain, 50, color_right, 'o', "filled");

% Formatting
ax = gca;
ax.LineWidth = 2.5;
ax.FontName = 'Arial';
ax.FontSize = 22;
ax.TickDir = "out";
ax.TickLength = [0.015 0.03];
ax.XMinorTick = 'on';    
ax.YMinorTick = 'on';
xlabel('Time (s)', 'Interpreter', 'Latex', 'FontSize', 24);
ylabel('$q_{e,CFD}/qe_{e,theory}$', 'Interpreter', 'Latex', 'FontSize', 24);

if def.ismoment && def.isepsilonchanging
    title('moment value \& $\varepsilon_{t}$', 'Interpreter', 'Latex');
elseif def.ismoment && ~def.isepsilonchanging
    title('moment value \& $\varepsilon_{steady}$', 'Interpreter', 'Latex');
elseif ~def.ismoment && def.isepsilonchanging
    title('time-averaged value \& $\varepsilon_{t}$', 'Interpreter', 'Latex');
elseif ~def.ismoment && ~def.isepsilonchanging
    title('time-averaged value \& $\varepsilon_{steady}$', 'Interpreter', 'Latex');
end

end

function plotfigures2(varargin)
def = struct(...
    'ismoment', true, ...                               % plot each moment value if true; otherwise plot time-averaged value
    'isepsilonchanging', true, ...                      % use each moment or time-averaged epsilon if true; otherwise use steady-state epsilon value
    'domain_1', 'Control domain: variable volume', ...  % the name of control domain 1
    'volume_01ppm_room', '', ...                        % volume for c >400.01 ppm
    'volume_01ppm_domain_1', '', ...                    % space volume under the control domain 1
    'epsilon_avg_domain_1', '', ...                     % epsilon value used in the control domain 1
    'qe_avg_domain_1', '', ...                          % effective clean flow rate in the control domain 1, qe = S/c_avg using CFD simulations
    'qe_approx_domain_1', '', ...                       % effective clean flow rate in the control domain 1, qe = qc/(1-Ct) using our theory
    'domain_2', 'Control domain: whole room', ...       % the name of control domain 2
    'volume_01ppm_domain_2', '', ...                    % space volume under the control domain 2
    'epsilon_avg_domain_2', '', ...                     % epsilon value used in the control domain 2
    'qe_avg_domain_2', '', ...                          % effective clean flow rate in the control domain 2, qe = S/c_avg using CFD simulations
    'qe_approx_domain_2', '', ...                       % effective clean flow rate in the control domain 2, qe = qc/(1-Ct) using our theory 
    'manuscriptSetting', true ...                       % manuscript figure setting
    );

% Allow user to override defaults with name-value pairs
if ~isempty(varargin)
    for i = 1:2:length(varargin)
        def.(varargin{i}) = varargin{i+1};
    end
end

% Delete the time = 0 seconds as the qe= inf
if def.volume_01ppm_domain_1.Timestep(1) == 0 && isinf(def.qe_approx_domain_1(1))
    def.volume_01ppm_domain_1(1, :) = [];
    def.epsilon_avg_domain_1(1, :) = [];
    def.qe_avg_domain_1(1, :) = [];
    def.qe_approx_domain_1(1, :) = [];
end

if def.volume_01ppm_domain_2.Timestep(1) == 0 && isinf(def.qe_approx_domain_2(1))
    def.volume_01ppm_domain_2(1, :) = [];
    def.epsilon_avg_domain_2(1, :) = [];
    def.qe_avg_domain_2(1, :) = [];
    def.qe_approx_domain_2(1, :) = [];
end

%% plots epsilon
figure('Position', [100, 100, 1000, 600], 'Color', 'w');
hold on; 

color_left = [116, 116, 116]/255;     % 右轴浅灰色
color_right = [175, 88, 186]/255;       % 左轴深紫色
scatter(3600*def.volume_01ppm_domain_1.Timestep, def.epsilon_avg_domain_1, 60, color_left, 's', "filled");
scatter(3600*def.volume_01ppm_domain_2.Timestep, def.epsilon_avg_domain_2, 60, color_right, 's', "filled");

% Formatting
ax = gca;
ax.LineWidth = 2.5;
ax.FontName = 'Arial';
ax.FontSize = 22;
ax.TickDir = "out";
ax.TickLength = [0.015 0.03];
ax.XMinorTick = 'on';    
ax.YMinorTick = 'on';
% ax.XScale = 'log';
% ylim([0.9, 1]);

xlabel('Time (s)', 'FontSize', 24);
if def.ismoment
    ylabel('$\varepsilon_{t}$', 'Interpreter', 'Latex', 'FontSize', 24);
    title('moment value', 'Interpreter', 'Latex');
else
    ylabel('$\varepsilon_{t}$', 'Interpreter', 'Latex', 'FontSize', 24);
    title('time-averaged value', 'Interpreter', 'Latex');
end
legend({def.domain_1, def.domain_2}, 'Location', 'northeast', 'FontSize', 18, 'Box', 'off');

%% plots qe
figure('Position', [100, 100, 1000, 600], 'Color', 'w');
hold on; 

% 左/右轴颜色
color_left = [116, 116, 116]/255;     % 右轴浅灰色
color_right = [175, 88, 186]/255;       % 左轴深紫色

yyaxis left;
h1 = scatter(3600*def.volume_01ppm_domain_1.Timestep, def.qe_avg_domain_1, 80, color_left, 'o', "filled");
h2 = scatter(3600*def.volume_01ppm_domain_1.Timestep, def.qe_approx_domain_1, 50, 'white', 's', 'filled', "MarkerEdgeColor", color_left, 'LineWidth', 1);
h3 = scatter(3600*def.volume_01ppm_domain_2.Timestep, def.qe_avg_domain_2, 80, color_right, 'o', "filled");
h4 = scatter(3600*def.volume_01ppm_domain_2.Timestep, def.qe_approx_domain_2, 50, 'white', 's', 'filled', "MarkerEdgeColor", color_right, 'LineWidth', 1);

% Formatting
ax = gca;
ax.YScale = 'log';
ax.XScale = 'log';
% ylim([1, 1e6]);

yyaxis right;
% h5 = scatter(3600*def.volume_01ppm_domain_1.Timestep, def.volume_01ppm_domain_1.volume, 60, color_left, 's', "filled");
% h6 = scatter(3600*def.volume_01ppm_domain_2.Timestep, def.volume_01ppm_domain_2.volume, 60, color_right, 's', "filled");
h5 = plot(3600*def.volume_01ppm_domain_1.Timestep, def.volume_01ppm_domain_1.volume, ':', 'Color', color_left, 'LineWidth', 3.5);
h6 = plot(3600*def.volume_01ppm_domain_2.Timestep, def.volume_01ppm_domain_2.volume, ':', 'Color', color_right, 'LineWidth', 3.5);
h7 = plot(3600*def.volume_01ppm_room.Timestep, def.volume_01ppm_room.volume, '--', 'Color', 'k', 'LineWidth', 3);
ylim([0.1, 200]);

% Formatting
ax = gca;
ax.LineWidth = 2;
ax.FontName = 'Arial';
ax.FontSize = 22;
ax.TickDir = "out";
ax.TickLength = [0.015 0.03];
ax.XMinorTick = 'on';    
ax.YMinorTick = 'on';
ax.YScale = 'log';
ax.XScale = 'log';
xlim([1, 2e4]);

yyaxis left;
ax.YColor = 'k';
xlabel('Time (s)', 'FontSize', 36);
ylabel('$q_e$ (L/s)', 'Interpreter', 'Latex', 'FontSize', 36);

yyaxis right;
ax.YColor = 'k';
ylabel('$V_p$ $(m^3)$', 'Interpreter', 'Latex', 'FontSize', 36);

% Clean log-axis tick labels
convertLogTickLabels(1e-4);

if ~def.manuscriptSetting
    if def.ismoment && def.isepsilonchanging
        title('moment value \& $\varepsilon_{t}$', 'Interpreter', 'Latex');
    elseif def.ismoment && ~def.isepsilonchanging
        title('moment value \& $\varepsilon_{steady}$', 'Interpreter', 'Latex');
    elseif ~def.ismoment && def.isepsilonchanging
        title('time-averaged value \& $\varepsilon_{t}$', 'Interpreter', 'Latex');
    elseif ~def.ismoment && ~def.isepsilonchanging
        title('time-averaged value \& $\varepsilon_{steady}$', 'Interpreter', 'Latex');
    end
end

legend([h1, h2, h5, h3, h4, h6, h7], {'Variable volume: q$_{e, CFD}$', 'Variable volume: $q_{e, theory}$', 'Variable volume: $V_p$', ...
    'Whole room: q$_{e, CFD}$', 'Whole room: $q_{e, theory}$', 'Whole room: $V_p$', '$V_{p, c \ge 400.01 ppm}$'}, ...
    'Interpreter', 'Latex', 'Location', 'northeast', 'FontSize', 17, 'Box', 'off');
% legend([h1, h2, h5, h3, h4, h6], {'Variable volume: q$_{e, CFD}$', 'Variable volume: $q_{e, theory}$', 'Variable volume: $V_{c \ge 400.01 ppm}$', ...
%     'Whole room: q$_{e, CFD}$', 'Whole room: $q_{e, theory}$', 'Whole room: $V_{c \ge 400.01 ppm}$'}, ...
%     'Interpreter', 'Latex', 'Location', 'northeast', 'FontSize', 18, 'Box', 'off');
hold off;

%%
figure('Position', [100, 100, 1000, 600], 'Color', 'w');
hold on; 
scatter(3600*def.volume_01ppm_domain_1.Timestep, def.qe_avg_domain_1  ./ def.qe_approx_domain_1, 80, color_left, 'o', "filled");
scatter(3600*def.volume_01ppm_domain_2.Timestep, def.qe_avg_domain_2  ./ def.qe_approx_domain_2, 30, 'white', 's', 'filled', "MarkerEdgeColor", color_right, 'LineWidth', 1);

% Formatting
ax = gca;
ax.LineWidth = 2.5;
ax.FontName = 'Arial';
ax.FontSize = 22;
ax.TickDir = "out";
ax.TickLength = [0.015 0.03];
ax.XMinorTick = 'on';    
ax.YMinorTick = 'on';
xlabel('Time (s)', 'Interpreter', 'Latex', 'FontSize', 24);
ylabel('$q_{e,CFD}/qe_{e,theory}$', 'Interpreter', 'Latex', 'FontSize', 24);

if def.ismoment && def.isepsilonchanging
    title('moment value \& $\varepsilon_{t}$', 'Interpreter', 'Latex');
elseif def.ismoment && ~def.isepsilonchanging
    title('moment value \& $\varepsilon_{steady}$', 'Interpreter', 'Latex');
elseif ~def.ismoment && def.isepsilonchanging
    title('time-averaged value \& $\varepsilon_{t}$', 'Interpreter', 'Latex');
elseif ~def.ismoment && ~def.isepsilonchanging
    title('time-averaged value \& $\varepsilon_{steady}$', 'Interpreter', 'Latex');
end
legend({def.domain_1, def.domain_2}, 'Location', 'northwest', 'FontSize', 18, 'Box', 'off');

end

function val = iif(condition, trueVal, falseVal)
    if condition; val = trueVal; else; val = falseVal; end
end