function [tradeTable, detailedResults] = sizePackElectrical(specs, cells, opts)
%SIZEPACKELECTRICAL Size 12S solderless battery packs and analyze imbalances.
%   [TRADETABLE, DETAILEDRESULTS] = SIZEPACKELECTRICAL(SPECS, CELLS) sizes a
%   12S pack for each candidate cell in CELLS using the mission specs SPECS.
%
%   [TRADETABLE, DETAILEDRESULTS] = SIZEPACKELECTRICAL(SPECS, CELLS, OPTS)
%   accepts optional name-value parameters:
%     R_contact_mOhm       - Single solderless contact resistance [mOhm] (2.0)
%     R_bus_series_mOhm    - Total series busbar + jumper resistance [mOhm] (8.0)
%     R_bms_fuse_mOhm      - BMS MOSFET + fuse resistance [mOhm] (10.0)
%     T_amb_C              - Ambient temperature [degC] (25.0)
%     R_contact_sweep_mOhm - Contact resistance sweep vector [mOhm]
%     R_fault_levels_mOhm  - Degraded single-joint resistance levels [mOhm]

    arguments
        specs (1,1) struct
        cells table
        opts.R_contact_mOhm (1,1) double {mustBeNonnegative} = 2.0
        opts.R_bus_series_mOhm (1,1) double {mustBeNonnegative} = 8.0
        opts.R_bms_fuse_mOhm (1,1) double {mustBeNonnegative} = 10.0
        opts.T_amb_C (1,1) double = 25.0
        opts.R_contact_sweep_mOhm (1,:) double {mustBeNonnegative} = linspace(0.3, 5.0, 25)
        opts.R_fault_levels_mOhm (1,:) double {mustBeNonnegative} = [2.0, 5.0, 10.0, 20.0]
    end

    numCells = height(cells);
    S = specs.N_series;

    %% Preallocate trade table columns
    CellName = cells.CellName;
    FormFactor = cells.FormFactor;
    N_series = repmat(S, numCells, 1);
    N_parallel = zeros(numCells, 1);
    TotalCells = zeros(numCells, 1);
    V_pack_nom_V = zeros(numCells, 1);
    V_pack_max_V = zeros(numCells, 1);
    Ah_pack_Ah = zeros(numCells, 1);
    E_pack_Wh = zeros(numCells, 1);
    Runtime_hr = zeros(numCells, 1);
    R_pack_mOhm = zeros(numCells, 1);
    DeltaV_sag_V = zeros(numCells, 1);
    V_eod_sag_V = zeros(numCells, 1);
    Q_total_worst_W = zeros(numCells, 1);
    Q_cell_worst_W = zeros(numCells, 1);
    P_joint_peak_W = zeros(numCells, 1);
    P_joint_cont_W = zeros(numCells, 1);
    I_cell_peak_A = zeros(numCells, 1);
    I_cell_cont_A = zeros(numCells, 1);
    C_burst = zeros(numCells, 1);
    C_cont = zeros(numCells, 1);
    CellMass_kg = zeros(numCells, 1);
    AllChecksPass = false(numCells, 1);

    detailTemplate = struct( ...
        "CellName", "", ...
        "FormFactor", "", ...
        "S", 0.0, ...
        "P", 0.0, ...
        "TotalCells", 0.0, ...
        "V_pack_nom_V", 0.0, ...
        "V_pack_max_V", 0.0, ...
        "Ah_pack_Ah", 0.0, ...
        "E_pack_Wh", 0.0, ...
        "Runtime_hr", 0.0, ...
        "R_pack_mOhm", 0.0, ...
        "DeltaV_sag_V", 0.0, ...
        "V_eod_ocv_V", 0.0, ...
        "V_eod_sag_V", 0.0, ...
        "Q_total_worst_W", 0.0, ...
        "Q_cell_worst_W", 0.0, ...
        "P_joint_peak_W", 0.0, ...
        "P_joint_cont_W", 0.0, ...
        "I_cell_peak_A", 0.0, ...
        "I_cell_cont_A", 0.0, ...
        "AllChecksPass", false, ...
        "Sweep", struct(), ...
        "Imbalance", table());
    cellDetails = repmat(detailTemplate, numCells, 1);

    R_c_Ohm = opts.R_contact_mOhm*1e-3;
    R_bus_Ohm = opts.R_bus_series_mOhm*1e-3;
    R_bms_Ohm = opts.R_bms_fuse_mOhm*1e-3;

    for idx = 1:numCells
        V_cell_nom = cells.V_nom_V(idx);
        V_cell_max = cells.V_max_V(idx);
        V_cell_cut = cells.V_min_cut_V(idx);
        V_cell_eod = cells.V_eod_ocv_V(idx);
        C_cell = cells.Capacity_Ah(idx);
        I_cell_lim = cells.I_cont_max_A(idx)*specs.k_temp;
        R_cell_Ohm = cells.DCIR_mOhm(idx)*1e-3;

        V_nom_i = S*V_cell_nom;
        V_max_i = S*V_cell_max;

        Ah_req_cell = specs.E_req_Wh/V_nom_i;
        I_cont_cell_bus = specs.P_cont_total/(specs.eta_wiring*V_nom_i);

        P_energy = ceil(Ah_req_cell/C_cell);
        P_current_cont = ceil(I_cont_cell_bus/I_cell_lim);
        P_current_peak = ceil(specs.I_peak/I_cell_lim);
        P = max([P_energy, P_current_cont, P_current_peak]);

        Ah_pack_i = P*C_cell;
        E_pack_i = Ah_pack_i*V_nom_i;
        t_run_i = (E_pack_i*specs.k_total*specs.eta_wiring)/specs.P_avg_total;

        R_pack_Ohm = (S/P)*(R_cell_Ohm + 2.0*R_c_Ohm) + R_bus_Ohm + R_bms_Ohm;
        dV_sag_i = specs.I_peak*R_pack_Ohm;
        V_eod_ocv_i = S*V_cell_eod;
        V_eod_sag_i = V_eod_ocv_i - dV_sag_i;

        Q_tot_i = (specs.I_rms_worst^2)*R_pack_Ohm;
        Q_cell_i = ((specs.I_rms_worst/P)^2)*(R_cell_Ohm + 2.0*R_c_Ohm);
        P_j_peak_i = ((specs.I_peak/P)^2)*R_c_Ohm;
        P_j_cont_i = ((specs.I_rms_worst/P)^2)*R_c_Ohm;

        I_c_peak_i = specs.I_peak/P;
        I_c_cont_i = I_cont_cell_bus/P;

        tolV = 1e-9;
        vSagOk = (V_eod_sag_i + tolV >= specs.V_min) && (V_eod_sag_i + tolV >= specs.V_motor_needed);
        vBoundsOk = (V_max_i <= specs.V_max + tolV) && (S*V_cell_cut <= specs.V_min + tolV);
        currOk = (I_c_peak_i <= I_cell_lim + tolV) && (I_c_cont_i <= I_cell_lim + tolV);
        runOk = (t_run_i + tolV >= specs.t_runtime_hr);
        passFlag = vSagOk && vBoundsOk && currOk && runOk;

        %% Contact-resistance sensitivity sweep
        sweepVec_mOhm = opts.R_contact_sweep_mOhm;
        sweepVec_Ohm = sweepVec_mOhm*1e-3;
        R_pack_sweep_Ohm = (S/P)*(R_cell_Ohm + 2.0*sweepVec_Ohm) + R_bus_Ohm + R_bms_Ohm;
        dV_sag_sweep = specs.I_peak*R_pack_sweep_Ohm;
        V_eod_sag_sweep = V_eod_ocv_i - dV_sag_sweep;
        Q_tot_sweep = (specs.I_rms_worst^2)*R_pack_sweep_Ohm;
        Q_cell_sweep = ((specs.I_rms_worst/P)^2)*(R_cell_Ohm + 2.0*sweepVec_Ohm);
        P_j_peak_sweep = ((specs.I_peak/P)^2)*sweepVec_Ohm;

        sweepStruct = struct( ...
            "R_contact_mOhm", sweepVec_mOhm, ...
            "R_pack_mOhm", R_pack_sweep_Ohm*1e3, ...
            "DeltaV_sag_V", dV_sag_sweep, ...
            "V_eod_sag_V", V_eod_sag_sweep, ...
            "Q_total_worst_W", Q_tot_sweep, ...
            "Q_cell_worst_W", Q_cell_sweep, ...
            "P_joint_peak_W", P_j_peak_sweep, ...
            "V_sag_pass", V_eod_sag_sweep >= specs.V_min);

        %% Kirchhoff parallel current-sharing imbalance analysis
        imbTable = solveKirchhoffImbalance( ...
            P, R_cell_Ohm, R_c_Ohm, opts.R_fault_levels_mOhm, ...
            specs.I_rms_worst, specs.I_peak);

        %% Populate summary arrays and detail struct
        N_parallel(idx) = P;
        TotalCells(idx) = S*P;
        V_pack_nom_V(idx) = V_nom_i;
        V_pack_max_V(idx) = V_max_i;
        Ah_pack_Ah(idx) = Ah_pack_i;
        E_pack_Wh(idx) = E_pack_i;
        Runtime_hr(idx) = t_run_i;
        R_pack_mOhm(idx) = R_pack_Ohm*1e3;
        DeltaV_sag_V(idx) = dV_sag_i;
        V_eod_sag_V(idx) = V_eod_sag_i;
        Q_total_worst_W(idx) = Q_tot_i;
        Q_cell_worst_W(idx) = Q_cell_i;
        P_joint_peak_W(idx) = P_j_peak_i;
        P_joint_cont_W(idx) = P_j_cont_i;
        I_cell_peak_A(idx) = I_c_peak_i;
        I_cell_cont_A(idx) = I_c_cont_i;
        C_burst(idx) = specs.I_peak/Ah_pack_i;
        C_cont(idx) = I_cont_cell_bus/Ah_pack_i;
        CellMass_kg(idx) = S*P*cells.Mass_kg(idx);
        AllChecksPass(idx) = passFlag;

        cellDetails(idx) = struct( ...
            "CellName", cells.CellName(idx), ...
            "FormFactor", cells.FormFactor(idx), ...
            "S", S, ...
            "P", P, ...
            "TotalCells", S*P, ...
            "V_pack_nom_V", V_nom_i, ...
            "V_pack_max_V", V_max_i, ...
            "Ah_pack_Ah", Ah_pack_i, ...
            "E_pack_Wh", E_pack_i, ...
            "Runtime_hr", t_run_i, ...
            "R_pack_mOhm", R_pack_Ohm*1e3, ...
            "DeltaV_sag_V", dV_sag_i, ...
            "V_eod_ocv_V", V_eod_ocv_i, ...
            "V_eod_sag_V", V_eod_sag_i, ...
            "Q_total_worst_W", Q_tot_i, ...
            "Q_cell_worst_W", Q_cell_i, ...
            "P_joint_peak_W", P_j_peak_i, ...
            "P_joint_cont_W", P_j_cont_i, ...
            "I_cell_peak_A", I_c_peak_i, ...
            "I_cell_cont_A", I_c_cont_i, ...
            "AllChecksPass", passFlag, ...
            "Sweep", sweepStruct, ...
            "Imbalance", imbTable);
    end

    tradeTable = table( ...
        CellName, FormFactor, N_series, N_parallel, TotalCells, ...
        V_pack_nom_V, V_pack_max_V, Ah_pack_Ah, E_pack_Wh, Runtime_hr, ...
        R_pack_mOhm, DeltaV_sag_V, V_eod_sag_V, Q_total_worst_W, ...
        Q_cell_worst_W, P_joint_peak_W, P_joint_cont_W, I_cell_peak_A, ...
        I_cell_cont_A, C_burst, C_cont, CellMass_kg, AllChecksPass);

    detailedResults = struct( ...
        "options", opts, ...
        "T_amb_C", opts.T_amb_C, ...
        "cells", cellDetails);
end

function imbTable = solveKirchhoffImbalance(P, R_cell_Ohm, R_c_Ohm, R_fault_mOhm, I_rms, I_peak)
%SOLVEKIRCHHOFFIMBALANCE Solve exact parallel branch current sharing under fault.

    numLevels = numel(R_fault_mOhm);
    R_contact_fault_mOhm = R_fault_mOhm(:);
    I_healthy_rms_A = zeros(numLevels, 1);
    I_degraded_rms_A = zeros(numLevels, 1);
    I_healthy_peak_A = zeros(numLevels, 1);
    I_degraded_peak_A = zeros(numLevels, 1);
    OverloadRatio = zeros(numLevels, 1);
    P_fault_joint_rms_W = zeros(numLevels, 1);
    P_fault_joint_peak_W = zeros(numLevels, 1);
    KCL_residual_peak_A = zeros(numLevels, 1);

    R_healthy = R_cell_Ohm + 2.0*R_c_Ohm;

    for idxF = 1:numLevels
        R_f = R_contact_fault_mOhm(idxF)*1e-3;
        R_deg = R_cell_Ohm + R_c_Ohm + R_f;

        if P == 1
            I_healthy_rms_A(idxF) = 0.0;
            I_degraded_rms_A(idxF) = I_rms;
            I_healthy_peak_A(idxF) = 0.0;
            I_degraded_peak_A(idxF) = I_peak;
            OverloadRatio(idxF) = 1.0;
            KCL_residual_peak_A(idxF) = 0.0;
        else
            G_eq = (P - 1)/R_healthy + 1.0/R_deg;

            V_rms = I_rms/G_eq;
            I_healthy_rms_A(idxF) = V_rms/R_healthy;
            I_degraded_rms_A(idxF) = V_rms/R_deg;

            V_peak = I_peak/G_eq;
            I_healthy_peak_A(idxF) = V_peak/R_healthy;
            I_degraded_peak_A(idxF) = V_peak/R_deg;

            OverloadRatio(idxF) = I_healthy_peak_A(idxF)/(I_peak/P);
            KCL_residual_peak_A(idxF) = abs((P - 1)*I_healthy_peak_A(idxF) + ...
                I_degraded_peak_A(idxF) - I_peak);
        end

        P_fault_joint_rms_W(idxF) = (I_degraded_rms_A(idxF)^2)*R_f;
        P_fault_joint_peak_W(idxF) = (I_degraded_peak_A(idxF)^2)*R_f;
    end

    imbTable = table( ...
        R_contact_fault_mOhm, I_healthy_rms_A, I_degraded_rms_A, ...
        I_healthy_peak_A, I_degraded_peak_A, OverloadRatio, ...
        P_fault_joint_rms_W, P_fault_joint_peak_W, KCL_residual_peak_A);
end
