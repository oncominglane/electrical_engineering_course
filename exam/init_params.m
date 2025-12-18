% init_params.m
% Parameters for ipmsm_hf_inj_demo
% Put this file in the same folder as the model and call it from InitFcn.

%% Make sure model folder is on path (useful when sharing)
addpath(fileparts(get_param(bdroot,'FileName')));

%% ===== HF injection + lock-in parameters =====
Uh   = 10;                % [V] HF injection amplitude
wh   = 2*pi*1000;         % [rad/s] injection frequency
wc   = 2*pi*6;            % [rad/s] lock-in LPF cutoff
epsA = 1e-5;              % floor for max(|DeltaId|, epsA)
wc2 = 2*pi*1;

%% ===== Plant saturation map: Ld_diff = f(|lamd|) =====
% Used by: ipmsm_hf_inj_demo/IPMSM_dq_Plant/LUT_LdDiff_vs_lamd
% NOTE: Breakpoints must be strictly increasing.
lamd_bp = [0 0.2 0.4 0.6 0.8 1.0 1.2];

% Example monotonic saturation: higher |lamd| -> lower Ld_diff
Ld_diff_tab = [2.5e-3 2.4e-3 2.2e-3 1.9e-3 1.5e-3 1.1e-3 0.9e-3];

% Ensure row vectors
lamd_bp      = reshape(lamd_bp,     1, []);
Ld_diff_tab  = reshape(Ld_diff_tab, 1, []);

% Safety: enforce strictly increasing breakpoints (fix duplicates if any)
dlam = max(1e-9, 1e-6*max(abs(lamd_bp)));
for k = 2:numel(lamd_bp)
    if lamd_bp(k) <= lamd_bp(k-1)
        lamd_bp(k) = lamd_bp(k-1) + dlam;
    end
end

%% ===== Estimator LUT: psi_f = f(Ld_diff_hat) =====
% Used by: ipmsm_hf_inj_demo/HF_Injection_Estimator/1-D Lookup Table
Ld_bp_est = [ ...
    0.0018 0.0019 0.0019 0.0019 0.0019 0.0020 0.0021 0.0021 0.0022 ...
    0.0023 0.0023 0.0024 0.0025 0.0025 0.0026 0.0026 0.0027 ];

psi_tab_est = [ ...
    1.2000 1.1500 1.1000 1.0500 1.0000 0.9500 0.9000 0.8500 0.8000 ...
    0.7500 0.7000 0.6500 0.6000 0.5500 0.5000 0.4500 0.4000 ];

Ld_bp_est   = reshape(Ld_bp_est,   1, []);
psi_tab_est = reshape(psi_tab_est, 1, []);

% Enforce strictly increasing breakpoints (fix duplicates)
d = max(1e-9, 1e-6*max(abs(Ld_bp_est)));
for k = 2:numel(Ld_bp_est)
    if Ld_bp_est(k) <= Ld_bp_est(k-1)
        Ld_bp_est(k) = Ld_bp_est(k-1) + d;
    end
end

%% ===== (Optional) Electrical parameters if referenced by name in blocks =====
% If your plant blocks use these variable names, define them here too:
Rs = 0.05;      % Ohm
Ld = 0.00050;    % H
Ld0 = 0.0020;   % H
Lq = 0.00050;   % H
