function mech = designSolderlessMechanics(specs, cellRow, elecRes, opts)
%DESIGNSOLDERLESSMECHANICS Mechanical, thermal, and preload design for 2-brick pack.
%   MECH = DESIGNSOLDERLESSMECHANICS(SPECS, CELLROW, ELECRES) computes the
%   2-brick modular solderless mechanical architecture for the single-row
%   cell table CELLROW and its electrical sizing struct ELECRES.
%
%   Includes cell-spacing Pareto sweep (inline square vs staggered hex),
%   exact cell and M4 tie-rod coordinates, C11000 copper busbar sizing,
%   bolt preload, polymer creep safety factor, DIN 2093 Belleville spring
%   stack sizing, Churchill-Chu passive convection thermal check, and full
%   mass/volume budgets.

    arguments
        specs (1,1) struct
        cellRow table
        elecRes (1,1) struct
        opts.numBricks (1,1) double {mustBeInteger, mustBePositive} = 2
        opts.spacingSweep_mm (1,:) double {mustBePositive} = 1.5:0.25:6.0
        opts.targetGap_mm (1,1) double {mustBePositive} = 3.0
        opts.boltDiameter_mm (1,1) double {mustBePositive} = 4.0
        opts.boltHole_mm (1,1) double {mustBePositive} = 4.4
        opts.sleeveWall_mm (1,1) double {mustBePositive} = 1.6
        opts.holderSlipFit_mm (1,1) double {mustBePositive} = 0.3
        opts.minWebbing_mm (1,1) double {mustBePositive} = 2.5
        opts.targetForcePerCell_N (1,1) double {mustBePositive} = 30.0
        opts.busbarWidth_mm (1,1) double {mustBePositive} = 12.0
        opts.busbarThick_mm (1,1) double {mustBePositive} = 1.0
        opts.T_amb_C (1,1) double = 25.0
        opts.T_op_C (1,1) double = 60.0
        opts.holderMaterial (1,1) string {mustBeMember(opts.holderMaterial, ...
            ["PETG", "ABS", "PC_FR"])} = "PETG"
        opts.printBedLimit_mm (1,1) double {mustBePositive} = 220.0
    end

    if height(cellRow) ~= 1
        error("designSolderlessMechanics:SingleRowRequired", ...
            "cellRow must contain exactly one row.");
    end

    %% Modular brick configuration (2 bricks of 6S x P)
    S_total = elecRes.S;
    P = elecRes.P;
    numBricks = opts.numBricks;
    if mod(S_total, numBricks) ~= 0
        error("designSolderlessMechanics:InvalidBrickDivision", ...
            "N_series (%d) must be divisible by numBricks (%d).", S_total, numBricks);
    end
    S_brick = S_total/numBricks;
    N_cells_brick = S_brick*P;
    V_brick_max_V = S_brick*cellRow.V_max_V;

    D_max_mm = cellRow.D_max_mm;
    L_cell_mm = cellRow.L_max_mm;
    D_pocket_mm = D_max_mm + opts.holderSlipFit_mm;

    %% Minimum cell spacing floors (webbing + M4 tie-rod sleeve clearance)
    s_min_web_mm = opts.minWebbing_mm + opts.holderSlipFit_mm;
    R_req_mm = 0.5*D_pocket_mm + 0.5*opts.boltHole_mm + opts.sleeveWall_mm;
    s_min_sq_bolt_mm = max(0.0, sqrt(2.0)*R_req_mm - D_max_mm);
    s_min_hex_bolt_mm = max(0.0, sqrt(3.0)*R_req_mm - D_max_mm);

    s_min_mm = max(s_min_web_mm, s_min_sq_bolt_mm);
    s_opt_mm = max(s_min_mm, opts.targetGap_mm);

    %% Constant brick height stack-up and margins
    holderHeight_mm = 10.0;
    plateThick_mm = 5.0;
    siliconePadThick_mm = 1.5;
    busbarStack_mm = opts.busbarThick_mm;
    fastenerAllowance_mm = 6.0;
    H_brick_mm = L_cell_mm + 2.0*(plateThick_mm + siliconePadThick_mm + busbarStack_mm) + ...
        fastenerAllowance_mm;

    endBoltOffset_mm = 0.5*D_pocket_mm + opts.minWebbing_mm + 0.5*opts.boltHole_mm;
    endPlateMargin_mm = endBoltOffset_mm + 0.5*opts.boltHole_mm + 2.8;
    sidePlateMargin_mm = 0.5*D_pocket_mm + 3.0;
    bmsOverheadVol_L = 0.18;

    % Brick-internal continuous uphill Joule heat (cells + contacts + brick busbars)
    Q_bricks_W = elecRes.TotalCells*elecRes.Q_cell_worst_W + ...
        (specs.I_rms_worst^2)*0.002;

    %% Pareto sweep over cell spacing s in [1.5, 6.0] mm
    sVec = opts.spacingSweep_mm(:);
    numS = numel(sVec);

    L_sq_mm = zeros(numS, 1);
    W_sq_mm = zeros(numS, 1);
    Phi_sq = zeros(numS, 1);
    Vol_sq_L = zeros(numS, 1);
    EnergyDens_sq_WhL = zeros(numS, 1);

    L_hex_mm = zeros(numS, 1);
    W_hex_mm = zeros(numS, 1);
    Phi_hex = zeros(numS, 1);
    Vol_hex_L = zeros(numS, 1);
    EnergyDens_hex_WhL = zeros(numS, 1);

    DeltaT_sq_C = zeros(numS, 1);
    DeltaT_hex_C = zeros(numS, 1);
    Feasible_sq = false(numS, 1);
    Feasible_hex = false(numS, 1);

    A_cell_circle_mm2 = 0.25*pi*(D_max_mm^2);

    for idx = 1:numS
        sGap = sVec(idx);

        % Inline square grid (S_brick columns x P rows)
        p_sq = D_max_mm + sGap;
        L_sq_mm(idx) = (S_brick - 1)*p_sq + 2.0*endPlateMargin_mm;
        W_sq_mm(idx) = (P - 1)*p_sq + 2.0*sidePlateMargin_mm;
        Phi_sq(idx) = (N_cells_brick*A_cell_circle_mm2)/(L_sq_mm(idx)*W_sq_mm(idx));
        Vol_sq_L(idx) = numBricks*(L_sq_mm(idx)*W_sq_mm(idx)*H_brick_mm)*1e-6 + bmsOverheadVol_L;
        EnergyDens_sq_WhL(idx) = elecRes.E_pack_Wh/Vol_sq_L(idx);

        % Staggered hexagonal grid
        p_hex = D_max_mm + sGap;
        L_hex_mm(idx) = (S_brick - 0.5)*p_hex + 2.0*endPlateMargin_mm;
        W_hex_mm(idx) = (P - 1)*0.5*sqrt(3.0)*p_hex + 2.0*sidePlateMargin_mm;
        Phi_hex(idx) = (N_cells_brick*A_cell_circle_mm2)/(L_hex_mm(idx)*W_hex_mm(idx));
        Vol_hex_L(idx) = numBricks*(L_hex_mm(idx)*W_hex_mm(idx)*H_brick_mm)*1e-6 + bmsOverheadVol_L;
        EnergyDens_hex_WhL(idx) = elecRes.E_pack_Wh/Vol_hex_L(idx);

        % Passive natural convection Churchill-Chu deltaT under continuous uphill duty
        DeltaT_sq_C(idx) = solveChurchillChuDeltaT( ...
            Q_bricks_W, S_total, D_max_mm, L_cell_mm, ...
            L_sq_mm(idx), W_sq_mm(idx), numBricks, sGap, opts.T_amb_C);
        DeltaT_hex_C(idx) = solveChurchillChuDeltaT( ...
            Q_bricks_W, S_total, D_max_mm, L_cell_mm, ...
            L_hex_mm(idx), W_hex_mm(idx), numBricks, sGap, opts.T_amb_C);

        Feasible_sq(idx) = (sGap >= s_min_mm) && (L_sq_mm(idx) <= opts.printBedLimit_mm) && ...
            (DeltaT_sq_C(idx) < 10.0);
        Feasible_hex(idx) = (sGap >= max(s_min_web_mm, s_min_hex_bolt_mm)) && ...
            (L_hex_mm(idx) <= opts.printBedLimit_mm) && (DeltaT_hex_C(idx) < 10.0);
    end

    paretoTable = table( ...
        sVec, L_sq_mm, W_sq_mm, Phi_sq, Vol_sq_L, EnergyDens_sq_WhL, DeltaT_sq_C, Feasible_sq, ...
        L_hex_mm, W_hex_mm, Phi_hex, Vol_hex_L, EnergyDens_hex_WhL, DeltaT_hex_C, Feasible_hex, ...
        VariableNames=["Gap_mm", "L_sq_mm", "W_sq_mm", "Phi_sq", "Vol_sq_L", ...
        "EnergyDens_sq_WhL", "DeltaT_sq_C", "Feasible_sq", "L_hex_mm", "W_hex_mm", ...
        "Phi_hex", "Vol_hex_L", "EnergyDens_hex_WhL", "DeltaT_hex_C", "Feasible_hex"]);

    %% Selected inline square dimensions at s_opt_mm
    pitch_opt_mm = D_max_mm + s_opt_mm;
    L_brick_mm = (S_brick - 1)*pitch_opt_mm + 2.0*endPlateMargin_mm;
    W_brick_mm = (P - 1)*pitch_opt_mm + 2.0*sidePlateMargin_mm;
    Vol_pack_L = numBricks*(L_brick_mm*W_brick_mm*H_brick_mm)*1e-6 + bmsOverheadVol_L;
    EnergyDens_WhL = elecRes.E_pack_Wh/Vol_pack_L;
    DeltaT_cell_opt_C = solveChurchillChuDeltaT( ...
        Q_bricks_W, S_total, D_max_mm, L_cell_mm, ...
        L_brick_mm, W_brick_mm, numBricks, s_opt_mm, opts.T_amb_C);
    T_cell_worst_C = opts.T_amb_C + DeltaT_cell_opt_C;

    %% Exact cell centers and M4 tie-rod bolt coordinates for one 6S x P brick
    [cellCoords, boltCoords] = generateBrickCoordinates( ...
        S_brick, P, pitch_opt_mm, endBoltOffset_mm);

    %% Copper busbar and interconnect sizing (C11000 nickel-plated copper)
    busbar = sizeCopperBusbars( ...
        specs, elecRes, S_brick, P, numBricks, pitch_opt_mm, ...
        opts.busbarWidth_mm, opts.busbarThick_mm, opts.T_op_C);

    %% Bolted joint preload, polymer creep, and DIN 2093 Belleville springs
    fasteners = sizeBoltedPreloadAndSprings( ...
        N_cells_brick, height(boltCoords), numBricks, ...
        opts.targetForcePerCell_N, opts.boltDiameter_mm, ...
        opts.boltHole_mm, opts.holderMaterial);

    %% Complete mass budget
    massBudget = computePackMassBudget( ...
        specs, cellRow, elecRes, numBricks, N_cells_brick, ...
        L_brick_mm, W_brick_mm, D_pocket_mm, holderHeight_mm, plateThick_mm, ...
        siliconePadThick_mm, busbar, fasteners, opts.holderMaterial);

    %% All-checks summary
    mechChecks = struct( ...
        "spacingFloorPass", s_opt_mm >= s_min_mm, ...
        "printBedPass", max(L_brick_mm, W_brick_mm) <= opts.printBedLimit_mm, ...
        "thermalPass", DeltaT_cell_opt_C < 10.0, ...
        "cellTempPass", T_cell_worst_C < cellRow.T_max_C, ...
        "busbarCurrentDensPass", (busbar.J_cont_Amm2 <= 2.0) && (busbar.J_peak_Amm2 <= 5.0), ...
        "creepSafetyPass", fasteners.SF_creep >= 3.0, ...
        "boltTensilePass", fasteners.SF_bolt >= 3.0, ...
        "bellevilleTravelPass", fasteners.stackWorkingTravel_mm >= 0.60, ...
        "brickSelvPass", V_brick_max_V <= 60.0);

    mech = struct( ...
        "CellName", cellRow.CellName, ...
        "FormFactor", cellRow.FormFactor, ...
        "numBricks", numBricks, ...
        "S_brick", S_brick, ...
        "P", P, ...
        "N_cells_brick", N_cells_brick, ...
        "V_brick_max_V", V_brick_max_V, ...
        "D_max_mm", D_max_mm, ...
        "D_pocket_mm", D_pocket_mm, ...
        "L_cell_mm", L_cell_mm, ...
        "s_min_web_mm", s_min_web_mm, ...
        "s_min_sq_bolt_mm", s_min_sq_bolt_mm, ...
        "s_min_hex_bolt_mm", s_min_hex_bolt_mm, ...
        "s_min_mm", s_min_mm, ...
        "s_opt_mm", s_opt_mm, ...
        "pitch_opt_mm", pitch_opt_mm, ...
        "L_brick_mm", L_brick_mm, ...
        "W_brick_mm", W_brick_mm, ...
        "H_brick_mm", H_brick_mm, ...
        "Vol_pack_L", Vol_pack_L, ...
        "EnergyDens_WhL", EnergyDens_WhL, ...
        "DeltaT_cell_C", DeltaT_cell_opt_C, ...
        "T_cell_worst_C", T_cell_worst_C, ...
        "holderHeight_mm", holderHeight_mm, ...
        "plateThick_mm", plateThick_mm, ...
        "siliconePadThick_mm", siliconePadThick_mm, ...
        "paretoTable", paretoTable, ...
        "cellCoords", cellCoords, ...
        "boltCoords", boltCoords, ...
        "busbar", busbar, ...
        "fasteners", fasteners, ...
        "massBudget", massBudget, ...
        "checks", mechChecks);
end

function deltaT = solveChurchillChuDeltaT(Q_tot_W, numCellsTot, D_max_mm, L_cell_mm, ...
    L_brick_mm, W_brick_mm, numBricks, sGap_mm, T_amb_C)
%SOLVECHURCHILLCHUDELTAT Solve passive natural convection temperature rise.

    k_air = 0.0263;
    nu_air = 1.58e-5;
    Pr_air = 0.707;
    g_acc = 9.81;

    L_c = L_cell_mm*1e-3;
    A_cyl = pi*(D_max_mm*1e-3)*L_c;
    openFraction = 0.70;
    extCellFrac = 0.55;
    delta_bl_mm = 3.0;
    eta_channel = 1.0 - exp(-((sGap_mm/delta_bl_mm)^1.5));

    A_cells_eff = numCellsTot*openFraction*A_cyl*(extCellFrac + (1.0 - extCellFrac)*eta_channel);
    A_plates_ext = numBricks*2.0*(L_brick_mm*W_brick_mm)*1e-6;
    A_eff_m2 = A_cells_eff + 0.75*A_plates_ext;

    % Linearized radiation (composite emissivity 0.65 for PVC sleeve/PETG/barley paper/Cu)
    sigma_sb = 5.670374e-8;
    eps_rad = 0.65;
    T_amb_K = T_amb_C + 273.15;

    deltaT = 5.0;
    prFactor = (1.0 + (0.492/Pr_air)^(9.0/16.0))^(8.0/27.0);

    for iter = 1:25
        T_film_K = T_amb_K + 0.5*deltaT;
        beta_air = 1.0/T_film_K;
        Ra_L = (g_acc*beta_air*max(deltaT, 0.05)*(L_c^3)*Pr_air)/(nu_air^2);
        Nu_L = (0.825 + (0.387*(Ra_L^(1.0/6.0)))/prFactor)^2;
        h_conv = Nu_L*k_air/L_c;
        h_rad = 4.0*eps_rad*sigma_sb*(T_film_K^3);
        h_tot = h_conv + h_rad;
        deltaT_new = Q_tot_W/(h_tot*A_eff_m2);
        deltaT = 0.5*deltaT + 0.5*deltaT_new;
    end
end

function [cellCoords, boltCoords] = generateBrickCoordinates(S_brick, P, pitch_mm, endBoltOffset_mm)
%GENERATEBRICKCOORDINATES Compute cell centers and M4 bolt locations for 6S x P brick.

    numCells = S_brick*P;
    CellID = strings(numCells, 1);
    SeriesStage = zeros(numCells, 1);
    ParallelIdx = zeros(numCells, 1);
    TopPolarity = strings(numCells, 1);
    X_cell = zeros(numCells, 1);
    Y_cell = zeros(numCells, 1);

    idxC = 0;
    for iStage = 1:S_brick
        xVal = (iStage - 0.5*(S_brick + 1))*pitch_mm;
        if mod(iStage, 2) == 1
            polStr = "+";
        else
            polStr = "-";
        end
        for jPar = 1:P
            idxC = idxC + 1;
            yVal = (jPar - 0.5*(P + 1))*pitch_mm;
            CellID(idxC) = sprintf("S%d_P%d", iStage, jPar);
            SeriesStage(idxC) = iStage;
            ParallelIdx(idxC) = jPar;
            TopPolarity(idxC) = polStr;
            X_cell(idxC) = xVal;
            Y_cell(idxC) = yVal;
        end
    end

    cellCoords = table(CellID, SeriesStage, ParallelIdx, TopPolarity, X_cell, Y_cell, ...
        VariableNames=["CellID", "SeriesStage", "ParallelIdx", "TopPolarity", "X_mm", "Y_mm"]);

    % Interior interstitial M4 bolts at every column midpoint x_mid = [-2p,-p,0,+p,+2p]
    % and row midpoints y_mid
    xInterior = (-(0.5*S_brick - 1):(0.5*S_brick - 1))*pitch_mm;
    yInterior = ((1:(P - 1)) - 0.5*P)*pitch_mm;

    % End perimeter M4 bolts flanking outer stages at x = +/- (2.5p + endBoltOffset)
    xEndVal = 0.5*(S_brick - 1)*pitch_mm + endBoltOffset_mm;
    if P == 2
        yEnd = [-0.5*pitch_mm, 0.5*pitch_mm];
    else
        yEnd = yInterior;
    end

    nInt = numel(xInterior)*numel(yInterior);
    nEnd = 2*numel(yEnd);
    nTotal = nInt + nEnd;

    BoltID = strings(nTotal, 1);
    Zone = strings(nTotal, 1);
    X_bolt = zeros(nTotal, 1);
    Y_bolt = zeros(nTotal, 1);

    idxB = 0;
    for ix = 1:numel(xInterior)
        for iy = 1:numel(yInterior)
            idxB = idxB + 1;
            BoltID(idxB) = sprintf("B_INT_%d", idxB);
            Zone(idxB) = "Interior";
            X_bolt(idxB) = xInterior(ix);
            Y_bolt(idxB) = yInterior(iy);
        end
    end

    xEnds = [-xEndVal, xEndVal];
    for ix = 1:numel(xEnds)
        for iy = 1:numel(yEnd)
            idxB = idxB + 1;
            BoltID(idxB) = sprintf("B_END_%d", idxB - nInt);
            Zone(idxB) = "PerimeterEnd";
            X_bolt(idxB) = xEnds(ix);
            Y_bolt(idxB) = yEnd(iy);
        end
    end

    boltCoords = table(BoltID, Zone, X_bolt, Y_bolt, ...
        VariableNames=["BoltID", "Zone", "X_mm", "Y_mm"]);
end

function busbar = sizeCopperBusbars(specs, elecRes, S_brick, P, numBricks, ...
    pitch_mm, width_mm, thick_mm, T_op_C)
%SIZECOPPERBUSBARS Size C11000 copper serpentine busbars, jumper, and fuse.

    rho20 = 1.724e-8;
    alphaCu = 0.00393;
    rhoOp = rho20*(1.0 + alphaCu*(T_op_C - 20.0));
    rhoCu_kg_m3 = 8960.0;

    % Inter-stage serpentine bridge: P parallel current lanes across pitch_mm
    A_lane_mm2 = width_mm*thick_mm;
    A_stage_eff_mm2 = P*A_lane_mm2;
    A_stage_eff_m2 = A_stage_eff_mm2*1e-6;

    % Current density evaluated on single terminal/collector strip (conservative)
    J_cont_Amm2 = specs.I_rms_worst/A_lane_mm2;
    J_peak_Amm2 = specs.I_peak/A_lane_mm2;

    % Resistance of (S_brick - 1) inter-stage busbars + 2 terminal collector plates per brick
    numInterStagePerBrick = S_brick - 1;
    L_bridge_m = pitch_mm*1e-3;
    R_interStage_one_Ohm = rhoOp*L_bridge_m/A_stage_eff_m2;

    L_collector_m = ((P - 1)*pitch_mm + 20.0)*1e-3;
    R_collector_one_Ohm = rhoOp*L_collector_m/(A_lane_mm2*1e-6);

    R_bus_bricks_Ohm = numBricks*(numInterStagePerBrick*R_interStage_one_Ohm + ...
        2.0*R_collector_one_Ohm);

    % 10 AWG silicone inter-brick jumper (0.25 m) + XT90-S connector
    L_jumper_m = 0.25;
    R_10AWG_20_Ohm_m = 3.28e-3;
    R_jumper_Ohm = L_jumper_m*R_10AWG_20_Ohm_m*(1.0 + alphaCu*(T_op_C - 20.0));
    R_xt90s_Ohm = 0.5e-3;

    R_bus_series_actual_Ohm = R_bus_bricks_Ohm + R_jumper_Ohm + R_xt90s_Ohm;
    P_bus_loss_worst_W = (specs.I_rms_worst^2)*R_bus_series_actual_Ohm;

    % Copper busbar plate mass (width covers cell terminal + bridge footprint)
    plateSpanY_mm = (P - 1)*pitch_mm + width_mm;
    plateSpanX_bridge_mm = pitch_mm + width_mm;
    volBridge_m3 = (plateSpanX_bridge_mm*plateSpanY_mm*thick_mm)*1e-9;
    volTerm_m3 = (width_mm*(plateSpanY_mm + 12.0)*thick_mm)*1e-9;
    volTotalCu_m3 = numBricks*(numInterStagePerBrick*volBridge_m3 + 2.0*volTerm_m3);
    massCu_kg = volTotalCu_m3*rhoCu_kg_m3;

    busbar = struct( ...
        "Material", "Nickel-plated C11000 Cu", ...
        "Width_mm", width_mm, ...
        "Thick_mm", thick_mm, ...
        "CrossSection_mm2", A_lane_mm2, ...
        "J_cont_Amm2", J_cont_Amm2, ...
        "J_peak_Amm2", J_peak_Amm2, ...
        "R_bus_series_actual_mOhm", R_bus_series_actual_Ohm*1e3, ...
        "P_bus_loss_worst_W", P_bus_loss_worst_W, ...
        "InterBrickJumper", "10 AWG silicone (0.25 m) + XT90-S", ...
        "MainFuseRating_A", 30.0, ...
        "MainFuseVoltage_V", 58.0, ...
        "I_peak_pack_A", specs.I_peak, ...
        "E_cell_bus_margin_pct", 100.0*(1.0 - R_bus_series_actual_Ohm*1e3/8.0), ...
        "TotalCopperMass_kg", massCu_kg, ...
        "V_pack_nom_V", elecRes.V_pack_nom_V);
end

function fasteners = sizeBoltedPreloadAndSprings(N_cells_brick, N_bolts_brick, ...
    numBricks, F_cell_N, d_bolt_mm, d_hole_mm, holderMaterial)
%SIZEBOLTEDPRELOADANDSPRINGS Size M4 tie-rods, polymer creep, and Belleville springs.

    F_brick_N = N_cells_brick*F_cell_N;
    F_bolt_N = F_brick_N/N_bolts_brick;
    K_nut = 0.20;
    T_tight_Nm = K_nut*(d_bolt_mm*1e-3)*F_bolt_N;

    % M4 A2-70 stainless steel tensile stress area and proof strength
    A_t_mm2 = 8.78;
    S_proof_MPa = 450.0;
    sigma_bolt_MPa = F_bolt_N/A_t_mm2;
    SF_bolt = S_proof_MPa/sigma_bolt_MPa;

    % Polymer compressive stress under DIN 9021 M4 fender washer (OD 12.0 mm)
    d_washer_OD_mm = 12.0;
    A_washer_mm2 = 0.25*pi*(d_washer_OD_mm^2 - d_hole_mm^2);
    sigma_comp_MPa = F_bolt_N/A_washer_mm2;

    switch holderMaterial
        case "PETG"
            sigma_creep_allow_MPa = 10.0;
        case "ABS"
            sigma_creep_allow_MPa = 12.0;
        case "PC_FR"
            sigma_creep_allow_MPa = 18.0;
        otherwise
            sigma_creep_allow_MPa = 10.0;
    end
    SF_creep = sigma_creep_allow_MPa/sigma_comp_MPa;

    % DIN 2093 M4 Series C Belleville disc spring selection (Almen-Laszlo)
    % Compare 8x4.2x0.20 (h0=0.25) vs 10x4.2x0.25 (h0=0.30) and pick best match
    candDe = [8.0, 10.0];
    candDi = [4.2, 4.2];
    candT = [0.20, 0.25];
    candH0 = [0.25, 0.30];

    bestIdx = 1;
    bestErr = inf;
    bestS = 0.0;
    for k = 1:numel(candDe)
        sTarget = solveBellevilleDeflection(candDe(k), candDi(k), candT(k), candH0(k), F_bolt_N);
        ratio = sTarget/candH0(k);
        errVal = abs(ratio - 0.75);
        if (ratio >= 0.45) && (ratio <= 0.95) && (errVal < bestErr)
            bestErr = errVal;
            bestIdx = k;
            bestS = sTarget;
        end
    end

    if isinf(bestErr)
        bestS = solveBellevilleDeflection(candDe(1), candDi(1), candT(1), candH0(1), F_bolt_N);
    end

    De_mm = candDe(bestIdx);
    Di_mm = candDi(bestIdx);
    t_mm = candT(bestIdx);
    h0_mm = candH0(bestIdx);
    s_single_mm = bestS;
    numSeriesSprings = 4;
    stackWorkingTravel_mm = numSeriesSprings*s_single_mm;
    stackFlatTravel_mm = numSeriesSprings*h0_mm;

    fasteners = struct( ...
        "N_bolts_brick", N_bolts_brick, ...
        "N_bolts_total", numBricks*N_bolts_brick, ...
        "F_cell_N", F_cell_N, ...
        "F_brick_N", F_brick_N, ...
        "F_bolt_N", F_bolt_N, ...
        "TighteningTorque_Nm", T_tight_Nm, ...
        "Sigma_bolt_MPa", sigma_bolt_MPa, ...
        "SF_bolt", SF_bolt, ...
        "WasherOD_mm", d_washer_OD_mm, ...
        "Sigma_comp_MPa", sigma_comp_MPa, ...
        "Sigma_creep_allow_MPa", sigma_creep_allow_MPa, ...
        "SF_creep", SF_creep, ...
        "BellevilleSpec", sprintf("DIN 2093 %.0fx%.1fx%.2f mm (%dx series)", ...
            De_mm, Di_mm, t_mm, numSeriesSprings), ...
        "Belleville_h0_mm", h0_mm, ...
        "Belleville_s_single_mm", s_single_mm, ...
        "Belleville_deflection_pct", 100.0*(s_single_mm/h0_mm), ...
        "numSeriesSprings", numSeriesSprings, ...
        "stackWorkingTravel_mm", stackWorkingTravel_mm, ...
        "stackFlatTravel_mm", stackFlatTravel_mm);
end

function s_mm = solveBellevilleDeflection(De_mm, Di_mm, t_mm, h0_mm, F_target_N)
%SOLVEBELLEVILLEDEFLECTION Invert Almen-Laszlo Belleville spring equation via bisection.

    E_MPa = 206000.0;
    nu = 0.30;
    delta = De_mm/Di_mm;
    M_factor = (6.0/(pi*log(delta)))*(((delta - 1.0)/delta)^2);
    coeff = (4.0*E_MPa/(1.0 - nu^2))*((t_mm^4)/(M_factor*(De_mm^2)));

    forceFn = @(s) coeff*(s/t_mm)*(((h0_mm/t_mm) - (s/t_mm))*((h0_mm/t_mm) - 0.5*(s/t_mm)) + 1.0);

    sLow = 0.0;
    sHigh = h0_mm;
    if F_target_N >= forceFn(sHigh)
        s_mm = sHigh;
        return;
    end

    for iter = 1:40
        sMid = 0.5*(sLow + sHigh);
        if forceFn(sMid) < F_target_N
            sLow = sMid;
        else
            sHigh = sMid;
        end
    end
    s_mm = 0.5*(sLow + sHigh);
end

function massBudget = computePackMassBudget(specs, cellRow, elecRes, numBricks, ...
    N_cells_brick, L_brick_mm, W_brick_mm, D_pocket_mm, holderHeight_mm, ...
    plateThick_mm, siliconePadThick_mm, busbar, fasteners, holderMaterial)
%COMPUTEPACKMASSBUDGET Compute complete component mass budget and Wh/kg.

    switch holderMaterial
        case "PETG"
            rho_poly_kg_m3 = 1270.0;
        case "ABS"
            rho_poly_kg_m3 = 1050.0;
        case "PC_FR"
            rho_poly_kg_m3 = 1200.0;
        otherwise
            rho_poly_kg_m3 = 1270.0;
    end
    infillFactor = 0.60;

    cellsMass_kg = elecRes.TotalCells*cellRow.Mass_kg;

    % Two spacer holder frames per brick (with circular cell cutouts) + two compression plates
    areaPlate_mm2 = L_brick_mm*W_brick_mm;
    areaCutouts_mm2 = N_cells_brick*(0.25*pi*(D_pocket_mm^2));
    volHolders_m3 = numBricks*(2.0*holderHeight_mm*max(areaPlate_mm2 - areaCutouts_mm2, 0.0))*1e-9;
    volPlates_m3 = numBricks*(2.0*plateThick_mm*areaPlate_mm2)*1e-9;
    holdersAndPlatesMass_kg = (volHolders_m3 + volPlates_m3)*rho_poly_kg_m3*infillFactor;

    busbarMass_kg = busbar.TotalCopperMass_kg;

    % M4 x 95mm stainless tie-rod + 2 nuts + 2 fender washers + Belleville springs
    m_oneBoltSet_kg = 0.0115 + 0.0020*fasteners.numSeriesSprings*0.15;
    fastenerMass_kg = fasteners.N_bolts_total*m_oneBoltSet_kg;

    bmsAndFuseMass_kg = 0.145 + 0.085;

    % Silicone foam compliance pads + barley paper + outer FR wrap/enclosure
    volSilicone_m3 = numBricks*(2.0*siliconePadThick_mm*areaPlate_mm2)*1e-9;
    siliconeMass_kg = volSilicone_m3*1100.0;
    enclosureWrapMass_kg = 0.140;
    insulationAndPadMass_kg = siliconeMass_kg + enclosureWrapMass_kg;

    totalMass_kg = cellsMass_kg + holdersAndPlatesMass_kg + busbarMass_kg + ...
        fastenerMass_kg + bmsAndFuseMass_kg + insulationAndPadMass_kg;

    specificEnergy_Whkg = elecRes.E_pack_Wh/totalMass_kg;
    robotMassPct = 100.0*(totalMass_kg/specs.m);

    massBudget = struct( ...
        "Cells_kg", cellsMass_kg, ...
        "HoldersAndPlates_kg", holdersAndPlatesMass_kg, ...
        "Busbars_kg", busbarMass_kg, ...
        "FastenersAndSprings_kg", fastenerMass_kg, ...
        "BMS_Wiring_Fuse_kg", bmsAndFuseMass_kg, ...
        "Pads_Insulation_Wrap_kg", insulationAndPadMass_kg, ...
        "TotalPackMass_kg", totalMass_kg, ...
        "SpecificEnergy_Whkg", specificEnergy_Whkg, ...
        "RobotMassFraction_pct", robotMassPct);
end
