function simRes = buildSimscapePackModel(specs, elecRes, mechPrimary, opts)
%BUILDSIMSCAPEPACKMODEL Build 3D Simscape Battery pack and run electro-thermal verification.
%   SIMRES = BUILDSIMSCAPEPACKMODEL() loads default "pdf1_consistent" mission
%   specs, sizes the primary 12S2P Molicel INR21700-P45B pack, builds the 3D
%   Simscape Battery Pack object (2x 6S2P bricks), renders the 3D pack chart,
%   and executes both dynamic Simulink/Simscape verification scenarios:
%     Scenario A: 30-min (1800 s) continuous worst-case Uphill duty cycle
%     Scenario B: 2-second peak pulse (I_peak) at 20% SoC (End-of-Discharge)
%
%   SIMRES = BUILDSIMSCAPEPACKMODEL(SPECS, ELECRES, MECHPRIMARY, OPTS) uses
%   caller-supplied mission specs, primary electrical sizing struct, and
%   mechanical/thermal design struct.

    arguments
        specs (1,1) struct = struct()
        elecRes (1,1) struct = struct()
        mechPrimary (1,1) struct = struct()
        opts.projectRoot (1,1) string = ""
        opts.rebuildLibrary (1,1) logical = false
        opts.R_contact_mOhm (1,1) double {mustBeNonnegative} = 2.0
        opts.R_bms_fuse_mOhm (1,1) double {mustBeNonnegative} = 10.0
        opts.T_amb_C (1,1) double = 25.0
        opts.duration_A_s (1,1) double {mustBePositive} = 1800.0
        opts.theme (1,1) string {mustBeMember(opts.theme, ["light", "dark"])} = "light"
    end

    %% Resolve paths and default sizing structs
    if strlength(opts.projectRoot) == 0
        srcDir = fileparts(mfilename("fullpath"));
        projectRoot = fileparts(srcDir);
    else
        projectRoot = opts.projectRoot;
    end

    if ~isfield(specs, "I_peak")
        specs = loadMissionSpecs("pdf1_consistent");
    end

    if ~isfield(elecRes, "R_pack_mOhm") || ~isfield(mechPrimary, "busbar")
        cells = getCellDatabase();
        p45bRow = cells(1, :);
        if ~isfield(elecRes, "R_pack_mOhm")
            [~, detailed] = sizePackElectrical(specs, cells);
            elecRes = detailed.cells(1);
        end
        if ~isfield(mechPrimary, "busbar")
            mechPrimary = designSolderlessMechanics(specs, p45bRow, elecRes);
        end
    end

    modelsDir = fullfile(projectRoot, "models");
    outputDir = fullfile(projectRoot, "outputs");
    figDir = fullfile(outputDir, "figures");
    if ~isfolder(modelsDir), mkdir(modelsDir); end
    if ~isfolder(figDir), mkdir(figDir); end

    addpath(modelsDir);
    pathGuard = onCleanup(@() rmpath(modelsDir));

    %% 1. Construct 3D Simscape Battery Pack Object (12S2P = 2x 6S2P Bricks)
    cellGeom = simscape.battery.builder.CylindricalGeometry( ...
        Radius=simscape.Value(0.5*mechPrimary.D_max_mm, "mm"), ...
        Height=simscape.Value(mechPrimary.L_cell_mm, "mm"));

    cellObj = simscape.battery.builder.Cell( ...
        Geometry=cellGeom, ...
        Mass=simscape.Value(0.070, "kg"), ...
        Capacity=simscape.Value(4.5, "A*hr"), ...
        Energy=simscape.Value(16.2, "W*hr"));
    cellObj.ParameterizationManufacturer = "Molicel";
    cellObj.ParameterizationPartNumber = "INR_21700_P45B";
    cellObj.CellModelOptions.BlockParameters.thermal_port = "model";
    cellObj.CellModelOptions.BlockParameters.T_dependence = "yes";

    pSet = simscape.battery.builder.ParallelAssembly( ...
        Cell=cellObj, ...
        NumParallelCells=mechPrimary.P, ...
        Rows=mechPrimary.P, ...
        Topology="Square", ...
        InterCellGap=simscape.Value(mechPrimary.s_opt_mm, "mm"), ...
        NonCellResistance="On", ...
        AmbientThermalPath="CellBasedThermalResistance", ...
        ModelResolution="Lumped");

    brick1 = simscape.battery.builder.Module( ...
        ParallelAssembly=pSet, ...
        NumSeriesAssemblies=mechPrimary.S_brick, ...
        InterParallelAssemblyGap=simscape.Value(mechPrimary.s_opt_mm, "mm"), ...
        NonCellResistance="On", ...
        AmbientThermalPath="CellBasedThermalResistance", ...
        ModelResolution="Lumped", ...
        Name="Brick1");

    brick2 = simscape.battery.builder.Module( ...
        ParallelAssembly=pSet, ...
        NumSeriesAssemblies=mechPrimary.S_brick, ...
        InterParallelAssemblyGap=simscape.Value(mechPrimary.s_opt_mm, "mm"), ...
        NonCellResistance="On", ...
        AmbientThermalPath="CellBasedThermalResistance", ...
        ModelResolution="Lumped", ...
        Name="Brick2");

    modAsm = simscape.battery.builder.ModuleAssembly( ...
        Module=[brick1, brick2], ...
        InterModuleGap=simscape.Value(10.0, "mm"), ...
        CircuitConnection="Series", ...
        AmbientThermalPath="CellBasedThermalResistance", ...
        NonCellResistance="On");

    packObj = simscape.battery.builder.Pack( ...
        ModuleAssembly=modAsm, ...
        AmbientThermalPath="CellBasedThermalResistance", ...
        NonCellResistance="On");

    %% 2. Render 3D Simscape Battery Pack Chart (fig5)
    fig5Path = fullfile(figDir, "fig5_simscape_3d_pack.png");
    renderPackChart3D(packObj, fig5Path);

    %% 3. Build Simscape Battery Library (if requested or missing)
    libSlxPath = fullfile(modelsDir, "SolderlessPackLib.slx");
    paramPath = fullfile(modelsDir, "SolderlessPackLib_param.m");
    if opts.rebuildLibrary || ~isfile(libSlxPath) || ~isfile(paramPath)
        buildBattery(packObj, ...
            LibraryName="SolderlessPackLib", ...
            Directory=modelsDir, ...
            MaskInitialTargets="VariableNamesByInstance", ...
            MaskParameters="VariableNamesByType");
    end

    %% 4. Compute Exact Non-Cell Resistance & Churchill-Chu Convection Terms
    R_contact_brick_Ohm = (mechPrimary.S_brick/mechPrimary.P)*(2.0*opts.R_contact_mOhm*1e-3);
    R_contact_total_mOhm = mechPrimary.numBricks*R_contact_brick_Ohm*1e3;
    R_bus_actual_mOhm = mechPrimary.busbar.R_bus_series_actual_mOhm;
    R_bms_fuse_mOhm = opts.R_bms_fuse_mOhm;
    R_non_cell_total_mOhm = R_contact_total_mOhm + R_bus_actual_mOhm + R_bms_fuse_mOhm;

    [A_conv_eff, h_conv_eff, R_th_ext_KW] = computeChurchillChuConductance(mechPrimary, opts.T_amb_C);
    T_amb_K = opts.T_amb_C + 273.15;

    %% 5. Load Parameter File & Configure Simulink Model
    simModelName = "solderless_pack_sim";
    simModelPath = fullfile(modelsDir, simModelName + ".slx");
    if ~isfile(simModelPath)
        error("buildSimscapePackModel:MissingSimModel", ...
            "Simulink verification model not found: %s", simModelPath);
    end
    load_system(simModelPath);

    % Execute generated parameter file in local function scope
    ModuleType1 = struct();
    ModuleAssembly1 = struct();
    Resistor1 = struct();
    Resistor2 = struct();
    run(paramPath);

    % Inject solderless non-cell resistance and minimal internal radial thermal resistance
    ModuleType1.NonCellElectricalResistance = R_contact_brick_Ohm;
    ModuleType1.AmbientResistance = 0.24; % 0.01 K/W across 24 cells (casing conduction)
    ModuleAssembly1.Resistor1.R = 0.5*(R_bus_actual_mOhm*1e-3);
    ModuleAssembly1.Resistor2.R = 0.5*(R_bus_actual_mOhm*1e-3);
    Resistor1.R = 0.5*(R_bms_fuse_mOhm*1e-3);
    Resistor2.R = 0.5*(R_bms_fuse_mOhm*1e-3);

    %% 6. Run Scenario A: 30-min Continuous Worst-Case Uphill Duty Cycle
    [tUphill, IUphill, I_rms_profile_A] = buildUphillTrapezoidProfile(specs, opts.duration_A_s);

    maA = setInitialPackTargets(ModuleAssembly1, 1.00, T_amb_K);
    simInA = Simulink.SimulationInput(simModelName);
    simInA = simInA.setModelParameter( ...
        "Solver", "daessc", ...
        "StopTime", sprintf("%.6g", opts.duration_A_s), ...
        "MaxStep", "0.5", ...
        "SaveOutput", "on", ...
        "SaveFormat", "Dataset", ...
        "ReturnWorkspaceOutputs", "on");
    simInA = simInA.setVariable("ModuleType1", ModuleType1);
    simInA = simInA.setVariable("ModuleAssembly1", maA);
    simInA = simInA.setVariable("Resistor1", Resistor1);
    simInA = simInA.setVariable("Resistor2", Resistor2);
    simInA = simInA.setVariable("A_conv_eff", A_conv_eff);
    simInA = simInA.setVariable("h_conv_eff", h_conv_eff);
    simInA = simInA.setVariable("T_amb_K", T_amb_K);
    simInA = simInA.setVariable("I_cmd_ts", timeseries(IUphill, tUphill));

    outA = sim(simInA);
    tsA = extractSimSignals(outA);

    %% 7. Run Scenario B: 2-Second Peak Pulse at 20% SoC (End-of-Discharge)
    tPulse = [0.0; 0.999; 1.000; 3.000; 3.001; 5.000];
    IPulse = [0.0; 0.0; specs.I_peak; specs.I_peak; 0.0; 0.0];

    maB = setInitialPackTargets(ModuleAssembly1, 0.20, T_amb_K);
    simInB = Simulink.SimulationInput(simModelName);
    simInB = simInB.setModelParameter( ...
        "Solver", "daessc", ...
        "StopTime", "5.0", ...
        "MaxStep", "0.05", ...
        "SaveOutput", "on", ...
        "SaveFormat", "Dataset", ...
        "ReturnWorkspaceOutputs", "on");
    simInB = simInB.setVariable("ModuleType1", ModuleType1);
    simInB = simInB.setVariable("ModuleAssembly1", maB);
    simInB = simInB.setVariable("Resistor1", Resistor1);
    simInB = simInB.setVariable("Resistor2", Resistor2);
    simInB = simInB.setVariable("A_conv_eff", A_conv_eff);
    simInB = simInB.setVariable("h_conv_eff", h_conv_eff);
    simInB = simInB.setVariable("T_amb_K", T_amb_K);
    simInB = simInB.setVariable("I_cmd_ts", timeseries(IPulse, tPulse));

    outB = sim(simInB);
    tsB = extractSimSignals(outB);

    %% 8. Aggregate Numerical Verification Metrics
    V_ocv_eod_sim_V = tsB.V_pack(1);
    V_min_loaded_sim_V = min(tsB.V_pack);
    DeltaV_sag_sim_V = V_ocv_eod_sim_V - V_min_loaded_sim_V;
    I_pulse_meas_A = max(tsB.I_pack);

    SOC_end_sim = tsA.SOC_cell(end);
    V_min_30min_V = min(tsA.V_pack);
    V_mean_30min_V = trapz(tsA.t, tsA.V_pack)/tsA.t(end);
    T_end_30min_C = tsA.T_cell_C(end);
    DeltaT_sim_C = T_end_30min_C - tsA.T_cell_C(1);

    checks = struct( ...
        "pulseVoltageAboveMin", V_min_loaded_sim_V >= specs.V_min, ...
        "pulseVoltageAboveMotor", V_min_loaded_sim_V >= specs.V_motor_needed, ...
        "tempRiseBelow10C", DeltaT_sim_C < 10.0, ...
        "cellTempBelow60C", T_end_30min_C < 60.0, ...
        "rmsCurrentMatch", abs(I_rms_profile_A - specs.I_rms_worst) < 0.01);

    comparison = struct( ...
        "Analytical", struct( ...
            "R_pack_budget_mOhm", elecRes.R_pack_mOhm, ...
            "R_non_cell_actual_mOhm", R_non_cell_total_mOhm, ...
            "V_eod_ocv_V", elecRes.V_eod_ocv_V, ...
            "DeltaV_sag_V", elecRes.DeltaV_sag_V, ...
            "V_eod_sag_V", elecRes.V_eod_sag_V, ...
            "I_rms_worst_A", specs.I_rms_worst, ...
            "I_peak_A", specs.I_peak, ...
            "DeltaT_steady_state_C", mechPrimary.DeltaT_cell_C, ...
            "T_cell_steady_state_C", mechPrimary.T_cell_worst_C), ...
        "SimscapeBattery", struct( ...
            "CellParameterization", "Molicel INR_21700_P45B (R2024a)", ...
            "AH_cell_Ah", ModuleType1.AHCell, ...
            "R_non_cell_injected_mOhm", R_non_cell_total_mOhm, ...
            "R_contact_total_mOhm", R_contact_total_mOhm, ...
            "R_bus_actual_mOhm", R_bus_actual_mOhm, ...
            "R_bms_fuse_mOhm", R_bms_fuse_mOhm, ...
            "A_conv_eff_m2", A_conv_eff, ...
            "h_conv_eff_Wm2K", h_conv_eff, ...
            "R_th_ext_KW", R_th_ext_KW, ...
            "I_rms_profile_A", I_rms_profile_A, ...
            "SOC_start_30min", tsA.SOC_cell(1), ...
            "SOC_end_30min", SOC_end_sim, ...
            "V_start_30min_V", tsA.V_pack(1), ...
            "V_min_30min_V", V_min_30min_V, ...
            "V_mean_30min_V", V_mean_30min_V, ...
            "T_start_30min_C", tsA.T_cell_C(1), ...
            "T_end_30min_C", T_end_30min_C, ...
            "DeltaT_sim_30min_C", DeltaT_sim_C, ...
            "V_ocv_20pct_V", V_ocv_eod_sim_V, ...
            "DeltaV_sag_sim_V", DeltaV_sag_sim_V, ...
            "V_min_loaded_sim_V", V_min_loaded_sim_V, ...
            "I_pulse_measured_A", I_pulse_meas_A, ...
            "R_pack_effective_20pct_mOhm", (DeltaV_sag_sim_V/I_pulse_meas_A)*1e3), ...
        "Checks", checks);

    %% 9. Plot Mission Verification Dashboard (fig6) & Export JSON Summary
    fig6Path = fullfile(figDir, "fig6_simscape_mission_verification.png");
    plotMissionVerification(specs, elecRes, mechPrimary, tsA, tsB, comparison, fig6Path, opts.theme);

    jsonPath = fullfile(outputDir, "simscape_verification_summary.json");
    jsonText = jsonencode(comparison, PrettyPrint=true);
    fid = fopen(jsonPath, "w");
    if fid < 0
        error("buildSimscapePackModel:FileOpenFailed", "Cannot write JSON file: %s", jsonPath);
    end
    fileGuard = onCleanup(@() fclose(fid));
    fprintf(fid, "%s\n", jsonText);
    clear fileGuard;

    simRes = struct( ...
        "packObj", packObj, ...
        "comparison", comparison, ...
        "scenarioA", tsA, ...
        "scenarioB", tsB, ...
        "files", struct( ...
            "librarySlx", libSlxPath, ...
            "paramScript", paramPath, ...
            "simModelSlx", simModelPath, ...
            "fig5", fig5Path, ...
            "fig6", fig6Path, ...
            "summaryJson", jsonPath));

    clear pathGuard;
end

function renderPackChart3D(packObj, outFile)
%RENDERPACKCHART3D Render 3D Simscape Battery Pack layout with clear readable styling.

    bgCol = [0.96, 0.97, 0.98];
    fig = figure("Visible", "off", "Name", "Simscape Battery 3D Pack", ...
        "Color", bgCol, "Position", [100, 100, 1080, 680]);
    figGuard = onCleanup(@() close(fig));

    bc = simscape.battery.builder.BatteryChart( ...
        Parent=fig, ...
        Battery=packObj, ...
        SimulationStrategyVisible="On");
    title(bc, "12S2P Molicel INR21700-P45B (2\times 6S2P Bricks) - Simscape Battery 3D Layout", ...
        "Color", [0.10, 0.12, 0.16], "FontSize", 12, "FontWeight", "bold");

    exportgraphics(fig, outFile, "Resolution", 220, "BackgroundColor", bgCol);
    clear figGuard;
end

function [A_eff_m2, h_tot, R_th] = computeChurchillChuConductance(mechPrimary, T_amb_C)
%COMPUTECHURCHILLCHUCONDUCTANCE Match Churchill-Chu convection + radiation area and h.

    k_air = 0.0263;
    nu_air = 1.58e-5;
    Pr_air = 0.707;
    g_acc = 9.81;

    L_c = mechPrimary.L_cell_mm*1e-3;
    A_cyl = pi*(mechPrimary.D_max_mm*1e-3)*L_c;
    eta_channel = 1.0 - exp(-((mechPrimary.s_opt_mm/3.0)^1.5));
    A_cells_eff = (mechPrimary.numBricks*mechPrimary.N_cells_brick)*0.70*A_cyl* ...
        (0.55 + 0.45*eta_channel);
    A_plates_ext = mechPrimary.numBricks*2.0* ...
        (mechPrimary.L_brick_mm*mechPrimary.W_brick_mm)*1e-6;
    A_eff_m2 = A_cells_eff + 0.75*A_plates_ext;

    deltaT = max(mechPrimary.DeltaT_cell_C, 0.5);
    T_amb_K = T_amb_C + 273.15;
    T_film_K = T_amb_K + 0.5*deltaT;
    Ra_L = (g_acc*(1.0/T_film_K)*deltaT*(L_c^3)*Pr_air)/(nu_air^2);
    prFactor = (1.0 + (0.492/Pr_air)^(9.0/16.0))^(8.0/27.0);
    Nu_L = (0.825 + (0.387*(Ra_L^(1.0/6.0)))/prFactor)^2;
    h_conv = Nu_L*k_air/L_c;
    h_rad = 4.0*0.65*5.670374e-8*(T_film_K^3);
    h_tot = h_conv + h_rad;
    R_th = 1.0/(h_tot*A_eff_m2);
end

function [tAll, IAll, I_rms_calc] = buildUphillTrapezoidProfile(specs, duration_s)
%BUILDUPHILLTRAPEZOIDPROFILE Generate repeating [2, 25, 2, 5] s Uphill current waveform.

    nW = specs.n_wheels;
    etaD = specs.eta_drv;
    P_aux = specs.P_aux;
    mU = specs.mission(1);

    P_start = [ ...
        nW*mU.P_cu(1)/etaD + P_aux, ...
        nW*(mU.P_mech(2) + mU.P_cu(2))/etaD + P_aux, ...
        nW*(mU.P_mech(3) + mU.P_cu(3))/etaD + P_aux, ...
        nW*mU.P_cu(4)/etaD + P_aux];
    P_end = [ ...
        nW*(mU.P_mech(1) + mU.P_cu(1))/etaD + P_aux, ...
        nW*(mU.P_mech(2) + mU.P_cu(2))/etaD + P_aux, ...
        nW*mU.P_cu(3)/etaD + P_aux, ...
        nW*mU.P_cu(4)/etaD + P_aux];

    I_start = P_start/(specs.eta_wiring*specs.V_nom);
    I_end = P_end/(specs.eta_wiring*specs.V_nom);

    t_ph = mU.t_ph;
    t_cyc = sum(t_ph);
    nCyc = ceil(duration_s/t_cyc);
    epsT = 1e-4;

    tOne = [0.0, t_ph(1) - epsT, t_ph(1), sum(t_ph(1:2)) - epsT, ...
        sum(t_ph(1:2)), sum(t_ph(1:3)) - epsT, sum(t_ph(1:3)), t_cyc - epsT];
    IOne = [I_start(1), I_end(1), I_start(2), I_end(2), ...
        I_start(3), I_end(3), I_start(4), I_end(4)];

    nPts = numel(tOne);
    tMat = zeros(nPts, nCyc);
    IMat = zeros(nPts, nCyc);
    for idxC = 1:nCyc
        tMat(:, idxC) = (idxC - 1)*t_cyc + tOne(:);
        IMat(:, idxC) = IOne(:);
    end
    tVec = tMat(:);
    IVec = IMat(:);

    keep = tVec < duration_s;
    tKeep = tVec(keep);
    IKeep = IVec(keep);
    I_end_val = interp1([tVec; nCyc*t_cyc], [IVec; I_start(1)], duration_s, "linear");
    tAll = [tKeep; duration_s];
    IAll = [IKeep; I_end_val];

    tFine = linspace(0.0, t_cyc, 34001);
    IFine = interp1([tOne, t_cyc], [IOne, I_start(1)], tFine);
    I_rms_calc = sqrt(mean(IFine.^2));
end

function ma = setInitialPackTargets(ma, socInit, T_init_K)
%SETINITIALPACKTARGETS Set SOC and temperature initial targets for both 6S2P bricks.

    brickNames = ["Brick1", "Brick2"];
    for idxB = 1:numel(brickNames)
        bName = brickNames(idxB);
        ma.(bName).iCell = 0.0;
        ma.(bName).vCell = 0.0;
        ma.(bName).socCell = socInit;
        ma.(bName).numCyclesCell = 0.0;
        ma.(bName).temperatureCell = T_init_K;
        ma.(bName).vParallelAssembly = zeros(6, 1);
        ma.(bName).socParallelAssembly = repmat(socInit, 6, 1);
    end
end

function ts = extractSimSignals(simOut)
%EXTRACTSIMSIGNALS Extract pack voltage, current, SOC, and cell temperature from Dataset.

    yout = simOut.yout;
    vSig = yout.getElement(1).Values;
    iSig = yout.getElement(2).Values;
    socSig = yout.getElement(4).Values;
    tSig = yout.getElement(5).Values;

    tGrid = vSig.Time(:);
    V_pack = vSig.Data(:);
    I_pack = interp1(iSig.Time(:), iSig.Data(:), tGrid, "linear", "extrap");
    SOC_cell = interp1(socSig.Time(:), socSig.Data(:, 1), tGrid, "linear", "extrap");
    T_cell_C = interp1(tSig.Time(:), tSig.Data(:, 1) - 273.15, tGrid, "linear", "extrap");

    ts = struct( ...
        "t", tGrid, ...
        "V_pack", V_pack, ...
        "I_pack", I_pack, ...
        "SOC_cell", SOC_cell, ...
        "T_cell_C", T_cell_C);
end

function plotMissionVerification(specs, elecRes, mechPrimary, tsA, tsB, comparison, outFile, theme)
%PLOTMISSIONVERIFICATION Plot Simscape vs analytical verification dashboard.

    if nargin < 8 || strlength(string(theme)) == 0
        theme = "light";
    end
    palette = getSimPlotPalette(theme);

    fig = figure("Visible", "off", "Name", "Simscape Battery Mission Verification", ...
        "Color", palette.figBg, "Position", [100, 100, 1280, 820]);
    figGuard = onCleanup(@() close(fig));

    tlo = tiledlayout(fig, 2, 2, "Padding", "compact", "TileSpacing", "loose");
    simM = comparison.SimscapeBattery;

    %% Tile 1: 30-min Uphill Pack Voltage & SOC
    ax1 = styleAxes(nexttile(tlo, 1), palette);
    tMin = tsA.t/60.0;
    yyaxis(ax1, "left");
    plot(ax1, tMin, tsA.V_pack, "-", "Color", palette.speed, "LineWidth", 1.2, ...
        "DisplayName", "V_{pack}(t) [V]");
    yline(ax1, specs.V_min, "--", "Color", palette.peak, "LineWidth", 1.5, ...
        "DisplayName", sprintf("V_{min} = %.1f V", specs.V_min));
    ylabel(ax1, "Pack Terminal Voltage (V)", "Color", palette.speed, "FontWeight", "bold");
    set(ax1, "YColor", palette.speed);
    ylim(ax1, [34.0, 52.0]);

    yyaxis(ax1, "right");
    plot(ax1, tMin, tsA.SOC_cell*100.0, "-", "Color", palette.cont, "LineWidth", 2.0, ...
        "DisplayName", sprintf("SOC (end %.1f%%)", simM.SOC_end_30min*100.0));
    ylabel(ax1, "Cell State of Charge (%)", "Color", palette.cont, "FontWeight", "bold");
    set(ax1, "YColor", palette.cont);
    ylim(ax1, [0.0, 105.0]);
    xlabel(ax1, "Mission Time (min)", "Color", palette.text, "FontWeight", "bold");
    title(ax1, sprintf("Scenario A: 30-min Uphill Duty (V_{mean}=%.2f V, V_{min}=%.2f V)", ...
        simM.V_mean_30min_V, simM.V_min_30min_V), "Color", palette.text, "FontSize", 10, "FontWeight", "bold");
    lgd1 = legend(ax1, "Location", "southwest", "TextColor", palette.text, ...
        "Color", palette.lgdBg, "EdgeColor", palette.lgdEdge, "FontSize", 8);
    lgd1.Box = "on";

    %% Tile 2: First 2 Uphill Cycles (Trapezoidal Current & Voltage Response)
    ax2 = styleAxes(nexttile(tlo, 2), palette);
    maskZoom = tsA.t <= 68.0;
    yyaxis(ax2, "left");
    plot(ax2, tsA.t(maskZoom), tsA.I_pack(maskZoom), "-", "Color", palette.torque, ...
        "LineWidth", 1.8, "DisplayName", sprintf("I_{pack}(t) (I_{rms}=%.2f A)", simM.I_rms_profile_A));
    ylabel(ax2, "Pack Discharge Current (A)", "Color", palette.torque, "FontWeight", "bold");
    set(ax2, "YColor", palette.torque);
    ylim(ax2, [0.0, 15.0]);

    yyaxis(ax2, "right");
    plot(ax2, tsA.t(maskZoom), tsA.V_pack(maskZoom), "-", "Color", palette.speed, ...
        "LineWidth", 1.8, "DisplayName", "V_{pack}(t) [V]");
    ylabel(ax2, "Pack Terminal Voltage (V)", "Color", palette.speed, "FontWeight", "bold");
    set(ax2, "YColor", palette.speed);
    ylim(ax2, [47.5, 50.5]);
    xlabel(ax2, "Time (s) - Two 34 s Uphill Cycles [2, 25, 2, 5] s", ...
        "Color", palette.text, "FontWeight", "bold");
    title(ax2, "Zoomed Uphill Trapezoidal Load & Dynamic Terminal Response", ...
        "Color", palette.text, "FontSize", 10, "FontWeight", "bold");
    lgd2 = legend(ax2, "Location", "southeast", "TextColor", palette.text, ...
        "Color", palette.lgdBg, "EdgeColor", palette.lgdEdge, "FontSize", 8);
    lgd2.Box = "on";

    %% Tile 3: 30-min Thermal Rise vs Steady-State Analytical Bound
    ax3 = styleAxes(nexttile(tlo, 3), palette);
    plot(ax3, tMin, tsA.T_cell_C - tsA.T_cell_C(1), "-", "Color", palette.torque, ...
        "LineWidth", 2.2, "DisplayName", sprintf("Simscape 30-min Transient (\\DeltaT = %.2f ^\\circC)", ...
        simM.DeltaT_sim_30min_C));
    yline(ax3, mechPrimary.DeltaT_cell_C, "--", "Color", palette.purple, "LineWidth", 1.8, ...
        "DisplayName", sprintf("Analytical Steady-State (\\DeltaT = %.2f ^\\circC)", ...
        mechPrimary.DeltaT_cell_C));
    yline(ax3, 10.0, ":", "Color", palette.peak, "LineWidth", 1.8, ...
        "DisplayName", "Design Limit (\DeltaT = 10.0 ^\circC)");
    xlabel(ax3, "Mission Time (min)", "Color", palette.text, "FontWeight", "bold");
    ylabel(ax3, "Cell Temperature Rise \DeltaT (^\circC)", "Color", palette.text, "FontWeight", "bold");
    ylim(ax3, [0.0, 11.5]);
    title(ax3, sprintf("Thermal Verification (T_{amb}=25 ^\\circC, R_{th}=%.2f K/W, C_{th}=1512 J/K)", ...
        simM.R_th_ext_KW), "Color", palette.text, "FontSize", 10, "FontWeight", "bold");
    lgd3 = legend(ax3, "Location", "northwest", "TextColor", palette.text, ...
        "Color", palette.lgdBg, "EdgeColor", palette.lgdEdge, "FontSize", 8);
    lgd3.Box = "on";

    %% Tile 4: Scenario B 2-s Peak Pulse at 20% SoC (End-of-Discharge)
    ax4 = styleAxes(nexttile(tlo, 4), palette);
    yyaxis(ax4, "left");
    plot(ax4, tsB.t, tsB.V_pack, "-", "Color", palette.speed, "LineWidth", 2.2, ...
        "DisplayName", sprintf("Simscape V_{pack} (V_{min}=%.2f V, \\DeltaV=%.2f V)", ...
        simM.V_min_loaded_sim_V, simM.DeltaV_sag_sim_V));
    yline(ax4, elecRes.V_eod_sag_V, "--", "Color", palette.torque, "LineWidth", 1.6, ...
        "DisplayName", sprintf("Analytical V_{EoD,sag} = %.2f V", elecRes.V_eod_sag_V));
    yline(ax4, specs.V_min, "--", "Color", palette.peak, "LineWidth", 1.8, ...
        "DisplayName", sprintf("Cutoff V_{min} = %.1f V", specs.V_min));
    ylabel(ax4, "Pack Voltage (V)", "Color", palette.speed, "FontWeight", "bold");
    set(ax4, "YColor", palette.speed);
    ylim(ax4, [34.0, 42.0]);

    yyaxis(ax4, "right");
    plot(ax4, tsB.t, tsB.I_pack, "-", "Color", palette.cont, "LineWidth", 1.8, ...
        "DisplayName", sprintf("Pulse I_{peak} = %.2f A", simM.I_pulse_measured_A));
    ylabel(ax4, "Pulse Current (A)", "Color", palette.cont, "FontWeight", "bold");
    set(ax4, "YColor", palette.cont);
    ylim(ax4, [-1.0, 22.0]);
    xlabel(ax4, "Pulse Window Time (s)", "Color", palette.text, "FontWeight", "bold");
    title(ax4, sprintf("Scenario B: 2 s Peak Pulse at 20%% SOC (R_{non-cell}=%.2f m\\Omega)", ...
        simM.R_non_cell_injected_mOhm), "Color", palette.text, "FontSize", 10, "FontWeight", "bold");
    lgd4 = legend(ax4, "Location", "southwest", "TextColor", palette.text, ...
        "Color", palette.lgdBg, "EdgeColor", palette.lgdEdge, "FontSize", 8);
    lgd4.Box = "on";

    exportgraphics(fig, outFile, "Resolution", 250, "BackgroundColor", palette.figBg);
    clear figGuard;
end

function palette = getSimPlotPalette(theme)
%GETSIMPLOTPALETTE Return high-contrast light or dark color palette.

    if theme == "light"
        palette = struct( ...
            "figBg", [1.00, 1.00, 1.00], ...
            "axBg", [0.985, 0.985, 0.995], ...
            "speed", [0.00, 0.45, 0.74], ...
            "torque", [0.85, 0.33, 0.10], ...
            "cont", [0.13, 0.55, 0.27], ...
            "peak", [0.80, 0.16, 0.16], ...
            "text", [0.10, 0.10, 0.12], ...
            "grid", [0.75, 0.75, 0.78], ...
            "purple", [0.49, 0.18, 0.56], ...
            "lgdBg", [1.00, 1.00, 1.00], ...
            "lgdEdge", [0.70, 0.70, 0.74]);
    else
        palette = struct( ...
            "figBg", [0.12, 0.12, 0.14], ...
            "axBg", [0.08, 0.08, 0.10], ...
            "speed", [0.20, 0.70, 1.00], ...
            "torque", [1.00, 0.55, 0.20], ...
            "cont", [0.25, 0.80, 0.45], ...
            "peak", [0.95, 0.35, 0.35], ...
            "text", [0.92, 0.92, 0.95], ...
            "grid", [0.35, 0.35, 0.40], ...
            "purple", [0.85, 0.40, 0.95], ...
            "lgdBg", [0.15, 0.15, 0.18], ...
            "lgdEdge", [0.30, 0.30, 0.35]);
    end
end

function ax = styleAxes(ax, palette)
%STYLEAXES Apply consistent theme styling to axes.

    set(ax, "Color", palette.axBg, "XColor", palette.text, "YColor", palette.text, ...
        "GridColor", palette.grid, "GridAlpha", 0.45);
    hold(ax, "on");
    grid(ax, "on");
end
