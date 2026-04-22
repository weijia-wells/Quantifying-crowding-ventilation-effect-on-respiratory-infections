function qe = calcEffectiveCleanFlowrate(qc, Vp, delta_t, epsilon, delta_t0)
%CALCEFFECTIVECLEANFLOWRATE  Effective clean airflow accounting for co- and post-exposure
%
%   qe = calcEffectiveCleanFlowrate(qc, Vp, delta_t, epsilon, delta_t0) computes
%   the effective clean airflow rate per person (L/s·person⁻¹) for airborne
%   contaminant exposure in ventilated indoor spaces.
%
%   This function implements the extended Wells–Riley/Gammiaroni–Nucci model
%   that distinguishes co-exposure (infector present) from post-exposure
%   (aerosol decay after infector departure).
%
%   Scenarios handled automatically:
%     • delta_t0 omitted or empty → continuous exposure only
%     • delta_t0 = 0              → co-exposure only (infector leaves at t = delta_t)
%     • delta_t0 > 0              → co-exposure + post-exposure decay
%
%   Inputs
%   ------
%    qc       : Clean air equivalent rate (including filtration, ventilation, 
%               inactivation, deposition, etc.)  [L/s per person]
%               Scalar or row vector.
%
%    Vp       : Volume per person (spaciousness)  [m³/person]
%               Same size as qc.
%
%    delta_t  : Co-exposure duration  [hours]
%               Same size as qc.
%
%    epsilon  : Air distribution effectiveness of the room (dimensionless)
%               Typically 0.5–1.0 for common ventilation strategies.
%               Default = 1 (perfect mixing) if omitted.
%
%    delta_t0  : Post-exposure decay duration after infector leaves [hours]
%               Same size as qc.
%               (optional; [] or omitted → scenario 1)
%
%   Output
%   ------
%    qe       : Effective clean airflow rate  [L/s per person]
%               Same size as inputs.
%
%   Theory
%   ------
%   The effective clean flowrate is derived from the co-exposure factor Ct:
%       ACH  = ε × qc / Vp × 3.6          % air changes per hour (1/h)
%
%       1. Continuous exposure only
%       Ct   = [1 − exp(−ACH × Δt)] / (ACH × Δt)
%       qe   = ε × qc / (1 − Ct)
%
%       2-3. Infector present for duration Δt, then leaves:
%       Ct   = [1 − exp(−ACH × Δt)] / (ACH × Δt)
%       qe   = ε × qc / (1 − Ct × exp(−ACH × Δt0))
%
%   Reference
%   ---------
%   Jia, W., Cheng, P., Hang, J., Qian, H. and Li, Y., 2025. Quantifying crowding-ventilation effect on respiratory infections. 
%   https://doi.org/10.21203/rs.3.rs-7664648/v1
% 
%   Create by:
%   ---------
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

    % Input validation and default handling
    if nargin < 4 || isempty(epsilon)
        epsilon = 1;                     % Assume perfect mixing if not specified
    end

    if nargin < 5
        delta_t0 = [];   % triggers continuous-exposure mode
    end
    
    % Ensure all inputs are row vectors or scalars for consistent broadcasting
    qc      = qc(:).';
    Vp      = Vp(:).';
    delta_t = delta_t(:).';
    epsilon = epsilon(:).';

    if ~isempty(delta_t0)
        delta_t0 = delta_t0(:).';
    end
    
    % Core calculation
    % Factor 3.6 comes from: 1000 L/m³ × 3600 s/h = 3.6 × 10⁶ → 3.6
    ACH = epsilon .* qc ./ Vp * 3.6;    % Air change rate per hour [h-1]
    ACH_dt = ACH .* delta_t;    % ACH × co-exposure time
    
    % Co-exposure factor Ct (dimensionless) with Taylor expansion for numerical stability
    % Avoid division by zero when ACH → 0 (very large rooms or short exposure)
    % For ACH × Δt << 1, Ct ≈ 1 − (ACH×Δt)/2 + ... → 1-Ct ≈ (ACH×Δt)/2, so qe → Vp×2/delta_t/3.6
    Ct = zeros(size(ACH_dt));                   % ~1e-6, safe threshold
    small = ACH_dt < 100*eps;                   % robust against n_dt ≈ 0
    Ct(small)  = 1 - 0.5*ACH_dt(small);         % second-order Taylor expansion
    Ct(~small) = (1 - exp(-ACH_dt(~small))) ./ ACH_dt(~small);
    
    % Effective clean flowrate (L/s per person)
    if isempty(delta_t0) || (isscalar(delta_t0) && delta_t0 == 0)
        % Continuous exposure or pure co-exposure (no lingering aerosol)
        qe = epsilon .* qc ./ (1 - Ct);
    else
        % Co-exposure + post-exposure decay
        exp_decay = exp(-ACH .* delta_t0);      % exp(−ACH × Δt0)
        qe = epsilon .* qc ./ (1 - Ct .* exp_decay);
    end
end