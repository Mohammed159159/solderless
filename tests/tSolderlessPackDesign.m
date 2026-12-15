classdef tSolderlessPackDesign < matlab.unittest.TestCase
%TSOLDERLESSPACKDESIGN Unit and integration tests for solderless pack design.
%   Verifies mission specification reproduction against reference PDFs,
%   analytical Ohm/Joule reductions, Kirchhoff current conservation,
%   electro-thermo-mechanical constraint satisfaction, and CAD/figure outputs.

    properties (Access = private)
        ProjectRoot (1,1) string
        SrcDir (1,1) string
    end

    methods (TestClassSetup)
        function addProjectSourcePath(testCase)
            testDir = fileparts(mfilename("fullpath"));
            testCase.ProjectRoot = string(fileparts(testDir));
            testCase.SrcDir = fullfile(testCase.ProjectRoot, "src");
            addpath(testCase.SrcDir);
            testCase.addTeardown(@() rmpath(testCase.SrcDir));
        end
    end

    methods (Test)
        function testPdf2UsedPhasesExactMatch(testCase)
            % Verify exact match with battery_sizing_analytical_approach.pdf p. 5
            specs2 = loadMissionSpecs("pdf2_usedphases");

            testCase.verifyEqual(round(specs2.P_peak_total), 594, "AbsTol", 1.0);
            testCase.verifyEqual(round(specs2.P_cont_total), 221, "AbsTol", 1.0);
            testCase.verifyEqual(round(specs2.P_avg_total), 96, "AbsTol", 1.0);
            testCase.verifyEqual(specs2.I_peak, 17.4, "AbsTol", 0.1);
            testCase.verifyEqual(specs2.I_cont, 5.2, "AbsTol", 0.1);
            testCase.verifyEqual(specs2.Ah_req, 8.35, "AbsTol", 0.05);
            testCase.verifyEqual(specs2.V_motor_needed, 22.5, "AbsTol", 0.1);
        end

        function testPdf1ConsistentAndRmsCurrents(testCase)
            % Verify pdf1_consistent baseline and trapezoidal RMS current properties
            specs1 = loadMissionSpecs("pdf1_consistent");

            testCase.verifyEqual(numel(specs1.I_rms_mission), 3);
            testCase.verifyTrue(all(isfinite(specs1.I_rms_mission)));
            testCase.verifyGreaterThan(specs1.I_rms_worst, specs1.I_cont);
            testCase.verifyGreaterThanOrEqual(specs1.I_rms_worst, specs1.I_rms_mix);
            testCase.verifyLessThan(specs1.I_rms_worst, specs1.I_peak);
            testCase.verifyEqual(specs1.k_total, 0.5472, "AbsTol", 1e-12);
        end

        function testActuatorRunsMatProfileLoads(testCase)
            % Verify actuator_runs_mat profile executes cleanly
            specsMat = loadMissionSpecs("actuator_runs_mat");
            testCase.verifyTrue(isfinite(specsMat.E_req_Wh));
            testCase.verifyGreaterThan(specsMat.P_peak_total, 0.0);
        end

        function testSingleCellOhmsAndJoulesReduction(testCase)
            % Verify S=1, P=1 reduces exactly to Ohm's law and Joule's law
            specs1 = loadMissionSpecs("pdf1_consistent");
            specs1.N_series = 1;
            specs1.V_min = 2.0;
            specs1.V_max = 5.0;
            specs1.V_motor_needed = 1.0;

            cells = getCellDatabase();
            oneCell = cells(1, :);
            oneCell.Capacity_Ah = 200.0;
            oneCell.I_cont_max_A = 100.0;
            oneCell.DCIR_mOhm = 15.0;
            oneCell.V_eod_ocv_V = 3.25;

            rC = 2.0;
            rBus = 8.0;
            rBms = 10.0;
            [tTbl, det] = sizePackElectrical(specs1, oneCell, ...
                R_contact_mOhm=rC, R_bus_series_mOhm=rBus, R_bms_fuse_mOhm=rBms);

            rExpected_mOhm = 15.0 + 2.0*rC + rBus + rBms;
            rExpected_Ohm = rExpected_mOhm*1e-3;
            dVExpected = specs1.I_peak*rExpected_Ohm;
            qExpected = (specs1.I_rms_worst^2)*rExpected_Ohm;

            testCase.verifyEqual(tTbl.N_parallel(1), 1);
            testCase.verifyEqual(tTbl.R_pack_mOhm(1), rExpected_mOhm, "AbsTol", 1e-12);
            testCase.verifyEqual(tTbl.DeltaV_sag_V(1), dVExpected, "AbsTol", 1e-12);
            testCase.verifyEqual(tTbl.Q_total_worst_W(1), qExpected, "AbsTol", 1e-12);
            testCase.verifyEqual(det.cells(1).Imbalance.I_degraded_peak_A(1), specs1.I_peak, "AbsTol", 1e-12);
        end

        function testKirchhoffConservationAndMonotonicity(testCase)
            % Verify KCL current sum and monotonic current shift under joint fault
            specs1 = loadMissionSpecs("pdf1_consistent");
            cells = getCellDatabase();
            [~, det] = sizePackElectrical(specs1, cells);

            for idx = 1:height(cells)
                cDet = det.cells(idx);
                imb = cDet.Imbalance;
                P = cDet.P;

                % Exact balanced sharing at nominal 2.0 mOhm fault level
                testCase.verifyEqual(imb.I_healthy_peak_A(1), imb.I_degraded_peak_A(1), "AbsTol", 1e-10);
                testCase.verifyEqual(imb.OverloadRatio(1), 1.0, "AbsTol", 1e-10);

                % KCL conservation across all fault levels
                totalKcl = (P - 1)*imb.I_healthy_peak_A + imb.I_degraded_peak_A;
                testCase.verifyEqual(totalKcl, repmat(specs1.I_peak, height(imb), 1), "AbsTol", 1e-10);

                % Monotonic degradation as fault resistance increases
                testCase.verifyTrue(all(diff(imb.I_degraded_peak_A) < 0.0));
                testCase.verifyTrue(all(diff(imb.I_healthy_peak_A) > 0.0));
                testCase.verifyTrue(all(diff(imb.OverloadRatio) > 0.0));
            end
        end

        function testPrimaryAndSecondaryDesignsPassAllConstraints(testCase)
            % Verify 12S2P P45B and 12S3P 30Q pass all electro-thermo-mechanical checks
            specs1 = loadMissionSpecs("pdf1_consistent");
            cells = getCellDatabase();
            [tTbl, det] = sizePackElectrical(specs1, cells);

            testCase.verifyTrue(tTbl.AllChecksPass(1));
            testCase.verifyTrue(tTbl.AllChecksPass(3));
            testCase.verifyEqual(tTbl.N_parallel(1), 2);
            testCase.verifyEqual(tTbl.N_parallel(3), 3);

            mech1 = designSolderlessMechanics(specs1, cells(1, :), det.cells(1));
            mech2 = designSolderlessMechanics(specs1, cells(3, :), det.cells(3));

            for mObj = [mech1, mech2]
                chkNames = string(fieldnames(mObj.checks));
                for k = 1:numel(chkNames)
                    testCase.verifyTrue(mObj.checks.(chkNames(k)), ...
                        sprintf("Check %s failed for %s", chkNames(k), mObj.CellName));
                end
                testCase.verifyLessThan(mObj.DeltaT_cell_C, 10.0);
                testCase.verifyGreaterThanOrEqual(mObj.fasteners.SF_creep, 3.0);
                testCase.verifyGreaterThanOrEqual(mObj.fasteners.stackWorkingTravel_mm, 0.60);
                testCase.verifyLessThanOrEqual(mObj.busbar.R_bus_series_actual_mOhm, 8.0);
            end
        end

        function testOutputsExistAndContainFiniteData(testCase)
            % Verify CAD CSV/JSON exports and 4 dashboard PNG figures exist and are valid
            outDir = fullfile(testCase.ProjectRoot, "outputs");
            figDir = fullfile(outDir, "figures");

            expectedCsvJson = [ ...
                fullfile(outDir, "cad_parameters_12S2P_21700.csv"); ...
                fullfile(outDir, "cad_parameters_12S2P_21700.json"); ...
                fullfile(outDir, "bolt_and_cell_coords_6S2P_brick.csv"); ...
                fullfile(outDir, "cad_parameters_12S3P_18650.csv")];

            expectedPngs = [ ...
                fullfile(figDir, "fig1_cell_trade_study.png"); ...
                fullfile(figDir, "fig2_contact_and_imbalance.png"); ...
                fullfile(figDir, "fig3_spacing_pareto_and_layout.png"); ...
                fullfile(figDir, "fig4_mass_and_thermal_budget.png")];

            for idx = 1:numel(expectedCsvJson)
                testCase.verifyTrue(isfile(expectedCsvJson(idx)), ...
                    sprintf("Missing CAD file: %s", expectedCsvJson(idx)));
            end
            for idx = 1:numel(expectedPngs)
                testCase.verifyTrue(isfile(expectedPngs(idx)), ...
                    sprintf("Missing figure file: %s", expectedPngs(idx)));
                info = dir(expectedPngs(idx));
                testCase.verifyGreaterThan(info.bytes, 10000);
            end

            tParam = readtable(expectedCsvJson(1));
            testCase.verifyTrue(all(isfinite(tParam.Value)));

            tCoords = readtable(expectedCsvJson(3));
            testCase.verifyTrue(all(isfinite(tCoords.X_mm)));
            testCase.verifyTrue(all(isfinite(tCoords.Y_mm)));
            testCase.verifyGreaterThanOrEqual(height(tCoords), 21);
        end
    end
end
