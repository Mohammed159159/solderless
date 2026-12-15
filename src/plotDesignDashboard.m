function figureFiles = plotDesignDashboard(specs, tradeTable, detailedResults, mechPrimary, mechSecondary, outputDir, theme)
%PLOTDESIGNDASHBOARD Generate analytical and CAD design figures.
%   FIGUREFILES = PLOTDESIGNDASHBOARD(SPECS, TRADETABLE, DETAILEDRESULTS,
%   MECHPRIMARY, MECHSECONDARY, OUTPUTDIR, THEME) generates four high-DPI PNG
%   figures in OUTPUTDIR using headless tiledlayout figures ("light" default
%   for publication or "dark" for dark-theme backup):
%     1. fig1_cell_trade_study.png
%     2. fig2_contact_and_imbalance.png
%     3. fig3_spacing_pareto_and_layout.png
%     4. fig4_mass_and_thermal_budget.png

    arguments
        specs (1,1) struct
        tradeTable table
        detailedResults (1,1) struct
        mechPrimary (1,1) struct
        mechSecondary (1,1) struct
        outputDir (1,1) string = fullfile(pwd, "outputs", "figures")
        theme (1,1) string {mustBeMember(theme, ["light", "dark"])} = "light"
    end

    if ~isfolder(outputDir)
        mkdir(outputDir);
    end

    palette = getDashboardPalette(theme);

    f1 = fullfile(outputDir, "fig1_cell_trade_study.png");
    f2 = fullfile(outputDir, "fig2_contact_and_imbalance.png");
    f3 = fullfile(outputDir, "fig3_spacing_pareto_and_layout.png");
    f4 = fullfile(outputDir, "fig4_mass_and_thermal_budget.png");

    plotCellTradeStudy(specs, tradeTable, palette, f1);
    plotContactAndImbalance(specs, detailedResults, palette, f2);
    plotSpacingParetoAndLayout(mechPrimary, palette, f3);
    plotMassAndThermalBudget(mechPrimary, mechSecondary, palette, f4);

    figureFiles = [f1; f2; f3; f4];
end

function palette = getDashboardPalette(theme)
%GETDASHBOARDPALETTE Return high-contrast light or dark plot color palette.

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
            "aux", [0.42, 0.45, 0.50], ...
            "purple", [0.49, 0.18, 0.56], ...
            "lgdBg", [1.00, 1.00, 1.00], ...
            "lgdEdge", [0.70, 0.70, 0.74], ...
            "markerEdge", [0.15, 0.15, 0.18], ...
            "brickFill", [0.94, 0.95, 0.97], ...
            "busbarAlpha", 0.18);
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
            "aux", [0.60, 0.60, 0.65], ...
            "purple", [0.85, 0.40, 0.95], ...
            "lgdBg", [0.15, 0.15, 0.18], ...
            "lgdEdge", [0.30, 0.30, 0.35], ...
            "markerEdge", [1.00, 1.00, 1.00], ...
            "brickFill", [0.14, 0.14, 0.18], ...
            "busbarAlpha", 0.12);
    end
end

function ax = styleAxes(ax, palette)
%STYLEAXES Apply consistent theme styling to axes.

    set(ax, "Color", palette.axBg, "XColor", palette.text, "YColor", palette.text, ...
        "GridColor", palette.grid, "GridAlpha", 0.45);
    hold(ax, "on");
    grid(ax, "on");
end

function plotCellTradeStudy(specs, tradeTable, palette, outFile)
%PLOTCELLTRADESTUDY Render cell mass, energy, resistance, and sag trade study.

    fig = figure("Visible", "off", "Name", "Cell Trade Study", ...
        "Color", palette.figBg, "Position", [100, 100, 1200, 500]);
    cleanupObj = onCleanup(@() close(fig));

    tlo = tiledlayout(fig, 1, 2, "Padding", "compact", "TileSpacing", "loose");
    shortLabels = replace(tradeTable.CellName, ["Molicel_INR", "Samsung_INR", "Panasonic_NCR"], "");

    % Tile 1: Cell Mass & Energy
    ax1 = styleAxes(nexttile(tlo, 1), palette);
    nC = height(tradeTable);
    b1 = bar(ax1, 1:nC, tradeTable.CellMass_kg, 0.55, "FaceColor", "flat", "EdgeColor", "none");
    for idx = 1:nC
        if tradeTable.FormFactor(idx) == "21700"
            b1.CData(idx, :) = palette.speed;
        else
            b1.CData(idx, :) = palette.torque;
        end
        lbl = sprintf("%.2f kg\n%dS%dP (%d)", tradeTable.CellMass_kg(idx), ...
            tradeTable.N_series(idx), tradeTable.N_parallel(idx), tradeTable.TotalCells(idx));
        text(ax1, idx, tradeTable.CellMass_kg(idx) + 0.05, lbl, ...
            "Color", palette.text, "HorizontalAlignment", "center", ...
            "VerticalAlignment", "bottom", "FontSize", 8, "FontWeight", "bold");
    end
    xticks(ax1, 1:nC);
    xticklabels(ax1, shortLabels);
    xtickangle(ax1, 15);
    set(ax1, "TickLabelInterpreter", "none");
    ylim(ax1, [0, max(tradeTable.CellMass_kg)*1.32]);
    ylabel(ax1, "Total Cell Mass (kg)", "Color", palette.text, "FontWeight", "bold");
    title(ax1, "12S Pack Cell Mass & Architecture (Blue=21700, Amber=18650)", ...
        "Color", palette.text, "FontSize", 10, "FontWeight", "bold");

    % Tile 2: Pack Resistance & EoD Sag Voltage
    ax2 = styleAxes(nexttile(tlo, 2), palette);
    yyaxis(ax2, "left");
    bar(ax2, 1:nC, tradeTable.R_pack_mOhm, 0.45, "FaceColor", palette.purple, ...
        "EdgeColor", "none", "FaceAlpha", 0.75, "DisplayName", "R_{pack} (m\Omega)");
    ylabel(ax2, "Pack Resistance R_{pack} (m\Omega)", "Color", palette.purple, "FontWeight", "bold");
    set(ax2, "YColor", palette.purple);
    ylim(ax2, [0, max(tradeTable.R_pack_mOhm)*1.35]);

    yyaxis(ax2, "right");
    plot(ax2, 1:nC, tradeTable.V_eod_sag_V, "-o", "Color", palette.cont, ...
        "LineWidth", 2.0, "MarkerFaceColor", palette.cont, "MarkerEdgeColor", palette.markerEdge, ...
        "DisplayName", "V_{EoD,sag} (V)");
    yline(ax2, specs.V_min, "--", "Color", palette.peak, "LineWidth", 1.8, ...
        "DisplayName", sprintf("V_{min} = %.1f V", specs.V_min));
    ylabel(ax2, "Loaded EoD Voltage V_{EoD,sag} (V)", "Color", palette.cont, "FontWeight", "bold");
    set(ax2, "YColor", palette.cont);
    ylim(ax2, [32.0, 41.0]);

    xticks(ax2, 1:nC);
    xticklabels(ax2, shortLabels);
    xtickangle(ax2, 15);
    set(ax2, "TickLabelInterpreter", "none");
    title(ax2, "Pack Impedance vs End-of-Discharge Voltage Under Peak Sag", ...
        "Color", palette.text, "FontSize", 10, "FontWeight", "bold");
    lgd = legend(ax2, "Location", "southeast", "TextColor", palette.text, ...
        "Color", palette.lgdBg, "EdgeColor", palette.lgdEdge, "FontSize", 8);
    lgd.Box = "on";

    exportgraphics(fig, outFile, Resolution=300, BackgroundColor="current");
    clear cleanupObj;
end

function plotContactAndImbalance(specs, detailedResults, palette, outFile)
%PLOTCONTACTANDIMBALANCE Render contact resistance sweep and Kirchhoff imbalance.

    fig = figure("Visible", "off", "Name", "Contact Resistance and Kirchhoff Imbalance", ...
        "Color", palette.figBg, "Position", [100, 100, 1200, 500]);
    cleanupObj = onCleanup(@() close(fig));

    tlo = tiledlayout(fig, 1, 2, "Padding", "compact", "TileSpacing", "loose");
    p45b = detailedResults.cells(1);
    s30q = detailedResults.cells(3);

    % Tile 1: Contact resistance sensitivity sweep
    ax1 = styleAxes(nexttile(tlo, 1), palette);
    rc = p45b.Sweep.R_contact_mOhm;

    yyaxis(ax1, "left");
    plot(ax1, rc, p45b.Sweep.V_eod_sag_V, "-", "Color", palette.speed, "LineWidth", 2.2, ...
        "DisplayName", "P45B 12S2P V_{EoD,sag}");
    plot(ax1, rc, s30q.Sweep.V_eod_sag_V, "--", "Color", palette.torque, "LineWidth", 2.0, ...
        "DisplayName", "30Q 12S3P V_{EoD,sag}");
    yline(ax1, specs.V_min, ":", "Color", palette.peak, "LineWidth", 1.8, ...
        "DisplayName", sprintf("V_{min} = %.1f V", specs.V_min));
    ylabel(ax1, "V_{EoD,sag} at Peak Load (V)", "Color", palette.speed, "FontWeight", "bold");
    set(ax1, "YColor", palette.speed);

    yyaxis(ax1, "right");
    plot(ax1, rc, p45b.Sweep.Q_total_worst_W, "-", "Color", palette.cont, "LineWidth", 2.0, ...
        "DisplayName", "P45B Q_{total,worst} (W)");
    plot(ax1, rc, s30q.Sweep.Q_total_worst_W, "--", "Color", palette.purple, "LineWidth", 1.8, ...
        "DisplayName", "30Q Q_{total,worst} (W)");
    ylabel(ax1, "Worst-Case Pack Joule Heat (W)", "Color", palette.cont, "FontWeight", "bold");
    set(ax1, "YColor", palette.cont);

    xlabel(ax1, "Single Contact Resistance R_{contact} (m\Omega)", ...
        "Color", palette.text, "FontWeight", "bold");
    title(ax1, "Contact Resistance Sensitivity (0.3 to 5.0 m\Omega)", ...
        "Color", palette.text, "FontSize", 10, "FontWeight", "bold");
    legend(ax1, "Location", "southwest", "TextColor", palette.text, ...
        "Color", palette.lgdBg, "EdgeColor", palette.lgdEdge, "FontSize", 8);

    % Tile 2: Kirchhoff current-sharing imbalance for 12S2P P45B
    ax2 = styleAxes(nexttile(tlo, 2), palette);
    imb = p45b.Imbalance;
    nF = height(imb);
    branchI = [imb.I_healthy_peak_A, imb.I_degraded_peak_A];
    b2 = bar(ax2, 1:nF, branchI, 0.65, "grouped", "EdgeColor", "none");
    b2(1).FaceColor = palette.cont;
    b2(2).FaceColor = palette.peak;

    for idx = 1:nF
        text(ax2, idx - 0.18, imb.I_healthy_peak_A(idx) + 0.30, ...
            sprintf("%.2f A\n(%.2fx)", imb.I_healthy_peak_A(idx), imb.OverloadRatio(idx)), ...
            "Color", palette.text, "HorizontalAlignment", "center", ...
            "VerticalAlignment", "bottom", "FontSize", 7.5, "FontWeight", "bold");
        text(ax2, idx + 0.18, imb.I_degraded_peak_A(idx) + 0.30, ...
            sprintf("%.2f A\n(%.2f W)", imb.I_degraded_peak_A(idx), imb.P_fault_joint_peak_W(idx)), ...
            "Color", palette.torque, "HorizontalAlignment", "center", ...
            "VerticalAlignment", "bottom", "FontSize", 7.5);
    end

    yline(ax2, specs.I_peak/p45b.P, "--", "Color", palette.speed, "LineWidth", 1.5, ...
        "DisplayName", "Balanced Share (I_{peak}/2)");
    xticks(ax2, 1:nF);
    xticklabels(ax2, compose("%.0f m\\Omega", imb.R_contact_fault_mOhm));
    ylim(ax2, [0, max(imb.I_healthy_peak_A)*1.38]);
    xlabel(ax2, "Degraded Joint Resistance R_{contact,fault}", ...
        "Color", palette.text, "FontWeight", "bold");
    ylabel(ax2, "Peak Branch Current (A)", "Color", palette.text, "FontWeight", "bold");
    title(ax2, "12S2P P45B Kirchhoff Imbalance (1 Degraded Cell vs Healthy)", ...
        "Color", palette.text, "FontSize", 10, "FontWeight", "bold");
    legend(ax2, ["Healthy Cell", "Degraded Cell", "Balanced Share"], ...
        "Location", "northeast", "TextColor", palette.text, ...
        "Color", palette.lgdBg, "EdgeColor", palette.lgdEdge, "FontSize", 8);

    exportgraphics(fig, outFile, Resolution=300, BackgroundColor="current");
    clear cleanupObj;
end

function plotSpacingParetoAndLayout(mechPrimary, palette, outFile)
%PLOTSPACINGPARETOANDLAYOUT Render cell spacing Pareto sweep and 6S2P brick CAD layout.

    fig = figure("Visible", "off", "Name", "Spacing Pareto and 6S2P Layout", ...
        "Color", palette.figBg, "Position", [100, 100, 1250, 520]);
    cleanupObj = onCleanup(@() close(fig));

    tlo = tiledlayout(fig, 1, 2, "Padding", "compact", "TileSpacing", "loose");
    pt = mechPrimary.paretoTable;

    % Tile 1: Spacing Pareto sweep
    ax1 = styleAxes(nexttile(tlo, 1), palette);
    yyaxis(ax1, "left");
    plot(ax1, pt.Gap_mm, pt.EnergyDens_sq_WhL, "-o", "Color", palette.speed, ...
        "LineWidth", 2.0, "MarkerSize", 4, "DisplayName", "Inline Square (Wh/L)");
    plot(ax1, pt.Gap_mm, pt.EnergyDens_hex_WhL, "--s", "Color", palette.aux, ...
        "LineWidth", 1.8, "MarkerSize", 4, "DisplayName", "Staggered Hex (Wh/L)");
    ylabel(ax1, "Pack Volumetric Energy Density (Wh/L)", "Color", palette.speed, "FontWeight", "bold");
    set(ax1, "YColor", palette.speed);

    yyaxis(ax1, "right");
    plot(ax1, pt.Gap_mm, pt.DeltaT_sq_C, "-^", "Color", palette.torque, ...
        "LineWidth", 2.0, "MarkerSize", 4, "DisplayName", "Inline \DeltaT_{cell} (degC)");
    yline(ax1, 10.0, ":", "Color", palette.peak, "LineWidth", 1.8, ...
        "DisplayName", "10 degC Thermal Limit");
    ylabel(ax1, "Continuous Uphill \DeltaT_{cell} (degC)", "Color", palette.torque, "FontWeight", "bold");
    set(ax1, "YColor", palette.torque);

    xline(ax1, mechPrimary.s_min_mm, "--", "Color", palette.peak, "LineWidth", 1.6, ...
        "DisplayName", sprintf("s_{min} = %.2f mm", mechPrimary.s_min_mm));
    xline(ax1, mechPrimary.s_opt_mm, "-.", "Color", palette.cont, "LineWidth", 1.8, ...
        "DisplayName", sprintf("s_{opt} = %.2f mm", mechPrimary.s_opt_mm));

    xlabel(ax1, "Cell-to-Cell Air Gap s (mm)", "Color", palette.text, "FontWeight", "bold");
    title(ax1, "Cell Spacing Pareto: Energy Density vs Passive Convection \DeltaT", ...
        "Color", palette.text, "FontSize", 10, "FontWeight", "bold");
    legend(ax1, "Location", "northeast", "TextColor", palette.text, ...
        "Color", palette.lgdBg, "EdgeColor", palette.lgdEdge, "FontSize", 7.5);

    % Tile 2: Top-down 6S x P brick CAD layout
    ax2 = styleAxes(nexttile(tlo, 2), palette);
    L = mechPrimary.L_brick_mm;
    W = mechPrimary.W_brick_mm;
    rectangle(ax2, "Position", [-0.5*L, -0.5*W, L, W], "Curvature", 0.04, ...
        "EdgeColor", palette.text, "LineWidth", 1.6, "FaceColor", palette.brickFill);

    % Serpentine top busbar footprints (stages 1-2, 3-4, 5-6) and bottom bridges (2-3, 4-5)
    p = mechPrimary.pitch_opt_mm;
    bw = mechPrimary.busbar.Width_mm;
    ySpan = (mechPrimary.P - 1)*p + bw;
    yBus = -0.5*ySpan;
    for stageStart = [1, 3, 5]
        xLeft = (stageStart - 0.5*(mechPrimary.S_brick + 1))*p - 0.5*bw;
        rectangle(ax2, "Position", [xLeft, yBus, p + bw, ySpan], "Curvature", 0.05, ...
            "EdgeColor", palette.torque, "LineStyle", "-", "LineWidth", 1.2, ...
            "FaceColor", [palette.torque, palette.busbarAlpha]);
    end

    % Draw cells
    cc = mechPrimary.cellCoords;
    rCell = 0.5*mechPrimary.D_max_mm;
    theta = linspace(0.0, 2.0*pi, 60);
    for idx = 1:height(cc)
        xc = cc.X_mm(idx) + rCell*cos(theta);
        yc = cc.Y_mm(idx) + rCell*sin(theta);
        if cc.TopPolarity(idx) == "+"
            cFill = palette.peak;
        else
            cFill = palette.speed;
        end
        patch(ax2, xc, yc, cFill, "FaceAlpha", 0.35, "EdgeColor", cFill, "LineWidth", 1.5);
        text(ax2, cc.X_mm(idx), cc.Y_mm(idx), sprintf("S%d%s", cc.SeriesStage(idx), cc.TopPolarity(idx)), ...
            "Color", palette.text, "HorizontalAlignment", "center", ...
            "VerticalAlignment", "middle", "FontSize", 8, "FontWeight", "bold");
    end

    % Draw M4 tie-rod bolt holes
    bc = mechPrimary.boltCoords;
    rBolt = 0.5*4.4;
    for idx = 1:height(bc)
        xb = bc.X_mm(idx) + rBolt*cos(theta);
        yb = bc.Y_mm(idx) + rBolt*sin(theta);
        patch(ax2, xb, yb, palette.cont, "FaceAlpha", 0.85, "EdgeColor", palette.markerEdge, "LineWidth", 1.0);
    end

    axis(ax2, "equal");
    xlim(ax2, [-0.58*L, 0.58*L]);
    ylim(ax2, [-0.85*W, 0.85*W]);
    xlabel(ax2, "Brick X (mm) - Series Direction", "Color", palette.text, "FontWeight", "bold");
    ylabel(ax2, "Brick Y (mm) - Parallel Direction", "Color", palette.text, "FontWeight", "bold");
    title(ax2, sprintf("6S%dP Brick CAD Layout (%.1f x %.1f mm, %d M4 Bolts, s=%.1f mm)", ...
        mechPrimary.P, L, W, height(bc), mechPrimary.s_opt_mm), ...
        "Color", palette.text, "FontSize", 10, "FontWeight", "bold");

    exportgraphics(fig, outFile, Resolution=300, BackgroundColor="current");
    clear cleanupObj;
end

function plotMassAndThermalBudget(mechPrimary, mechSecondary, palette, outFile)
%PLOTMASSANDTHERMALBUDGET Render pack mass breakdown and normalized design margins.

    fig = figure("Visible", "off", "Name", "Mass Budget and Safety Margins", ...
        "Color", palette.figBg, "Position", [100, 100, 1200, 500]);
    cleanupObj = onCleanup(@() close(fig));

    tlo = tiledlayout(fig, 1, 2, "Padding", "compact", "TileSpacing", "loose");

    % Tile 1: Stacked mass budget (Primary 12S2P 21700 vs Secondary 12S3P 18650)
    ax1 = styleAxes(nexttile(tlo, 1), palette);
    mb1 = mechPrimary.massBudget;
    mb2 = mechSecondary.massBudget;
    massMat = [ ...
        mb1.Cells_kg, mb1.HoldersAndPlates_kg, mb1.Busbars_kg, ...
        mb1.FastenersAndSprings_kg, mb1.BMS_Wiring_Fuse_kg, mb1.Pads_Insulation_Wrap_kg; ...
        mb2.Cells_kg, mb2.HoldersAndPlates_kg, mb2.Busbars_kg, ...
        mb2.FastenersAndSprings_kg, mb2.BMS_Wiring_Fuse_kg, mb2.Pads_Insulation_Wrap_kg];

    packLabels = [ ...
        sprintf("P45B 12S%dP (%.2f kg)", mechPrimary.P, mb1.TotalPackMass_kg); ...
        sprintf("30Q 12S%dP (%.2f kg)", mechSecondary.P, mb2.TotalPackMass_kg)];

    bs = bar(ax1, categorical(packLabels, packLabels), massMat, 0.45, "stacked", "EdgeColor", "none");
    stackColors = [ ...
        palette.speed; ...
        palette.aux; ...
        palette.torque; ...
        palette.cont; ...
        palette.purple; ...
        palette.peak];
    for idx = 1:6
        bs(idx).FaceColor = stackColors(idx, :);
    end
    text(ax1, 1, mb1.TotalPackMass_kg + 0.08, sprintf("%.0f Wh/kg", mb1.SpecificEnergy_Whkg), ...
        "Color", palette.text, "HorizontalAlignment", "center", "FontSize", 9, "FontWeight", "bold");
    text(ax1, 2, mb2.TotalPackMass_kg + 0.08, sprintf("%.0f Wh/kg", mb2.SpecificEnergy_Whkg), ...
        "Color", palette.text, "HorizontalAlignment", "center", "FontSize", 9, "FontWeight", "bold");
    ylim(ax1, [0, max(sum(massMat, 2))*1.45]);
    ylabel(ax1, "Mass (kg)", "Color", palette.text, "FontWeight", "bold");
    title(ax1, "Complete Solderless Pack Mass Breakdown", ...
        "Color", palette.text, "FontSize", 10, "FontWeight", "bold");
    legend(ax1, ["Cells", "Holders & Plates", "Cu Busbars", "M4 Bolts & Springs", "BMS / Fuse / Wire", "Pads & Wrap"], ...
        "Location", "north", "NumColumns", 2, "TextColor", palette.text, ...
        "Color", palette.lgdBg, "EdgeColor", palette.lgdEdge, "FontSize", 8);

    % Tile 2: Normalized safety & thermal margins (Primary 12S2P 21700)
    ax2 = styleAxes(nexttile(tlo, 2), palette);
    marginLabels = [ ...
        "Cell \DeltaT (<10 C)"; ...
        "Busbar J_{cont} (<2 A/mm^2)"; ...
        "Busbar J_{peak} (<5 A/mm^2)"; ...
        "Creep SF (>=3.0)"; ...
        "M4 Bolt SF (>=3.0)"; ...
        "Belleville Travel (>=0.6 mm)"];

    marginRatios = [ ...
        10.0/mechPrimary.DeltaT_cell_C; ...
        2.0/mechPrimary.busbar.J_cont_Amm2; ...
        5.0/mechPrimary.busbar.J_peak_Amm2; ...
        mechPrimary.fasteners.SF_creep/3.0; ...
        mechPrimary.fasteners.SF_bolt/3.0; ...
        mechPrimary.fasteners.stackWorkingTravel_mm/0.60];

    bM = bar(ax2, 1:numel(marginRatios), marginRatios, 0.55, "FaceColor", palette.cont, "EdgeColor", "none");
    bM.FaceAlpha = 0.85;
    yline(ax2, 1.0, "--", "Color", palette.peak, "LineWidth", 1.8, "DisplayName", "Minimum Requirement (1.0x)");
    for idx = 1:numel(marginRatios)
        text(ax2, idx, marginRatios(idx) + 0.12, sprintf("%.2fx", marginRatios(idx)), ...
            "Color", palette.text, "HorizontalAlignment", "center", ...
            "VerticalAlignment", "bottom", "FontSize", 8.5, "FontWeight", "bold");
    end
    xticks(ax2, 1:numel(marginRatios));
    xticklabels(ax2, marginLabels);
    xtickangle(ax2, 18);
    ylim(ax2, [0, max(marginRatios)*1.22]);
    ylabel(ax2, "Design Margin Ratio (>= 1.0 PASS)", "Color", palette.text, "FontWeight", "bold");
    title(ax2, "12S2P P45B Electro-Thermo-Mechanical Margin Ratios", ...
        "Color", palette.text, "FontSize", 10, "FontWeight", "bold");

    exportgraphics(fig, outFile, Resolution=300, BackgroundColor="current");
    clear cleanupObj;
end
