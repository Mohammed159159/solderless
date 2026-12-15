function specs = loadMissionSpecs(profileName, matFilePath)
%LOADMISSIONSPECS Load mobile base mission profile and battery sizing specs.
%   SPECS = LOADMISSIONSPECS() loads the default "pdf1_consistent" baseline
%   matching base_sizing_analytical_approach.pdf (p. 6) and defaults in
%   battery_sizing_analytical_approach.pdf (p. 1).
%
%   SPECS = LOADMISSIONSPECS(PROFILENAME, MATFILEPATH) selects one of:
%     "pdf1_consistent"   - Consistent +5/0/-5 deg analytical baseline
%     "pdf2_usedphases"   - UsedPhases table from battery sizing PDF p. 2
%     "actuator_runs_mat" - Loads saved run data from MATFILEPATH if present
%
%   Outputs a struct SPECS containing mobile base dynamics, motor/driver
%   parameters, battery policy, per-mission power/energy profiles, and
%   exact trapezoidal RMS battery currents (I_rms_mission, I_rms_worst,
%   I_rms_mix) for Joule heating analysis.

    arguments
        profileName (1,1) string {mustBeMember(profileName, ...
            ["pdf1_consistent", "pdf2_usedphases", "actuator_runs_mat"])} = "pdf1_consistent"
        matFilePath (1,1) string = fullfile("D:", "Projects", "MATLAB", ...
            "sizing_mobile_base", "actuator_runs.mat")
    end

    %% Mobile base mechanical parameters (verified from PDFs)
    specs = struct();
    specs.profileName = profileName;
    specs.m = 60.0;
    specs.m_wheel = 0.8;
    specs.J_motor = 2.5e-5;
    specs.R = 0.1;
    specs.cr = 0.015;
    specs.v_max = 2.0;
    specs.a_acc = 1.0;
    specs.a_dec = 1.0;
    specs.eta_g = 0.85;
    specs.G = 20.0;
    specs.sf = 1.2;
    specs.n_wheels = 2.0;
    specs.omega_wheel_max = 20.0;
    specs.alpha_deg = [5.0, 0.0, -5.0];

    %% Phase durations and torques: [ACC, CRUISE, DEC, DWELL]
    specs.phaseNames = ["ACC", "CRUISE", "DEC", "DWELL"];
    specs.missionNames = ["Uphill", "Flat", "Downhill"];
    specs.t_up = [2.0, 25.0, 2.0, 5.0];
    specs.t_flat = [2.0, 25.0, 2.0, 5.0];
    specs.t_down = [2.0, 25.0, 2.0, 5.0];

    specs.T_up = [8.6750, 4.2420, -0.1379, 3.6212];
    specs.T_flat = [5.0562, 0.6232, -2.7525, 0.0000];
    T_down_pdf1 = [1.4326, -2.1677, -5.3705, -2.6163];
    T_down_pdf2 = [2.1564, -1.6448, -4.8476, -2.0940];

    switch profileName
        case "pdf1_consistent"
            specs.T_down = T_down_pdf1;
            specs.sourceDescription = "PDF1 consistent baseline (alpha = +5, 0, -5 deg)";
        case "pdf2_usedphases"
            specs.T_down = T_down_pdf2;
            specs.sourceDescription = "PDF2 UsedPhases table (battery sizing PDF p. 2)";
        case "actuator_runs_mat"
            if isfile(matFilePath)
                loadedData = load(matFilePath);
                reqFields = ["T_up", "T_flat", "T_down", "t_up", "t_flat", ...
                    "t_down", "cfg_up", "cfg_flat", "cfg_down"];
                if all(isfield(loadedData, reqFields))
                    pUp = loadedData.cfg_up.params;
                    specs.omega_wheel_max = double(pUp.omega_wheel_max);
                    specs.n_wheels = double(pUp.n_wheels);
                    specs.G = double(pUp.G);
                    specs.T_up = double(loadedData.T_up);
                    specs.T_flat = double(loadedData.T_flat);
                    specs.T_down = double(loadedData.T_down);
                    specs.t_up = double(loadedData.t_up);
                    specs.t_flat = double(loadedData.t_flat);
                    specs.t_down = double(loadedData.t_down);
                    specs.alpha_deg = [double(loadedData.cfg_up.alpha_deg), ...
                        double(loadedData.cfg_flat.alpha_deg), ...
                        double(loadedData.cfg_down.alpha_deg)];
                    specs.sourceDescription = "Loaded from " + matFilePath;
                else
                    warning("loadMissionSpecs:MissingFields", ...
                        "File '%s' is missing required fields. Falling back to pdf1_consistent.", ...
                        matFilePath);
                    specs.T_down = T_down_pdf1;
                    specs.sourceDescription = "Fallback pdf1_consistent (incomplete MAT file)";
                end
            else
                warning("loadMissionSpecs:FileNotFound", ...
                    "File '%s' not found. Falling back to pdf1_consistent.", matFilePath);
                specs.T_down = T_down_pdf1;
                specs.sourceDescription = "Fallback pdf1_consistent (MAT file missing)";
            end
        otherwise
            % Exhaustively checked by mustBeMember in arguments block
            error("loadMissionSpecs:InvalidProfile", "Unsupported profile: %s", profileName);
    end

    %% Motor, driver, electronics, and battery policy parameters
    specs.Kt = 0.04;
    specs.R_ll = 0.6;
    specs.eta_drv = 0.95;
    specs.P_aux = 40.0;
    specs.P_aux_max = 80.0;

    specs.mix = [0.20, 0.60, 0.20];
    specs.t_runtime_hr = 2.0;
    specs.N_series = 12;
    specs.V_cell_nom_pdf = 3.7;
    specs.V_nom = specs.N_series*specs.V_cell_nom_pdf;
    specs.V_min = 36.0;
    specs.V_max = 50.4;
    specs.DoD = 0.80;
    specs.k_eol = 0.80;
    specs.k_temp = 0.90;
    specs.k_rate = 0.95;
    specs.k_total = specs.DoD*specs.k_eol*specs.k_temp*specs.k_rate;
    specs.eta_wiring = 0.95;

    %% Per-mission profiles (bus side, no regeneration, no holding brake)
    torquesByMission = {specs.T_up, specs.T_flat, specs.T_down};
    durationsByMission = {specs.t_up, specs.t_flat, specs.t_down};
    numMissions = numel(torquesByMission);

    missionTemplate = struct( ...
        "name", "", ...
        "T_wheel", zeros(1, 4), ...
        "t_ph", zeros(1, 4), ...
        "P_cu", zeros(1, 4), ...
        "P_mech", zeros(1, 4), ...
        "E_ph", zeros(1, 4), ...
        "t_cycle", 0.0, ...
        "E_cycle", 0.0, ...
        "P_avg", 0.0, ...
        "P_peak", 0.0, ...
        "P_batt_rms", 0.0, ...
        "I_rms_mission", 0.0);
    missions = repmat(missionTemplate, 1, numMissions);

    P_trac_avg_m = zeros(1, numMissions);
    P_total_avg_m = zeros(1, numMissions);
    P_trac_peak_m = zeros(1, numMissions);
    P_rms_mission = zeros(1, numMissions);
    I_rms_mission = zeros(1, numMissions);

    for idxM = 1:numMissions
        mProf = computeMissionProfile( ...
            specs.missionNames(idxM), ...
            torquesByMission{idxM}, ...
            durationsByMission{idxM}, ...
            specs);
        missions(idxM) = mProf;
        P_trac_avg_m(idxM) = specs.n_wheels*mProf.P_avg;
        P_total_avg_m(idxM) = P_trac_avg_m(idxM) + specs.P_aux;
        P_trac_peak_m(idxM) = specs.n_wheels*mProf.P_peak;
        P_rms_mission(idxM) = mProf.P_batt_rms;
        I_rms_mission(idxM) = mProf.I_rms_mission;
    end

    specs.mission = missions;
    specs.P_trac_avg_m = P_trac_avg_m;
    specs.P_total_avg_m = P_total_avg_m;

    %% Aggregate power, current, and energy requirements (PDF Stage 1)
    specs.P_trac_avg = sum(specs.mix.*P_trac_avg_m);
    specs.P_avg_total = specs.P_trac_avg + specs.P_aux;
    specs.P_trac_peak = max(P_trac_peak_m);
    specs.P_peak_total = specs.P_trac_peak + specs.P_aux_max;
    specs.P_cont_total = max(P_total_avg_m);

    specs.I_peak = specs.P_peak_total/(specs.eta_wiring*specs.V_min);
    specs.I_cont = specs.P_cont_total/(specs.eta_wiring*specs.V_nom);

    specs.E_draw_Wh = specs.P_avg_total*specs.t_runtime_hr/specs.eta_wiring;
    specs.E_req_Wh = specs.E_draw_Wh/specs.k_total;
    specs.Ah_req = specs.E_req_Wh/specs.V_nom;

    allTorques = [specs.T_up, specs.T_flat, specs.T_down];
    specs.I_motor_peak = max(abs(allTorques))/(specs.G*specs.Kt);
    specs.V_motor_needed = specs.Kt*specs.G*specs.omega_wheel_max + specs.I_motor_peak*specs.R_ll;

    %% Rigorous trapezoidal RMS battery currents for thermal analysis
    specs.P_rms_mission = P_rms_mission;
    specs.I_rms_mission = I_rms_mission;
    specs.I_rms_worst = max(I_rms_mission);
    specs.I_rms_mix = sqrt(sum(specs.mix.*(I_rms_mission.^2)));
end

function mProf = computeMissionProfile(missionName, T_wheel, t_ph, specs)
%COMPUTEMISSIONPROFILE Compute bus-side energy, peak power, and RMS current.

    T_m = T_wheel/specs.G;
    w_m = specs.G*specs.omega_wheel_max;

    P_cu = ((T_m/specs.Kt).^2)*specs.R_ll;
    P_mech = max(T_m, 0.0)*w_m;

    k_mean = [0.5, 1.0, 0.5, 0.0];
    E_ph = ((k_mean.*P_mech + P_cu).*t_ph)/specs.eta_drv;

    t_cycle = sum(t_ph);
    E_cycle = sum(E_ph);
    P_avg = E_cycle/t_cycle;
    P_peak = max((P_mech.*[1.0, 1.0, 1.0, 0.0] + P_cu)/specs.eta_drv);

    % Total bus power at phase start and phase end over [ACC, CRUISE, DEC, DWELL]
    nW = specs.n_wheels;
    etaD = specs.eta_drv;
    P_aux = specs.P_aux;

    P_start = [ ...
        nW*P_cu(1)/etaD + P_aux, ...
        nW*(P_mech(2) + P_cu(2))/etaD + P_aux, ...
        nW*(P_mech(3) + P_cu(3))/etaD + P_aux, ...
        nW*P_cu(4)/etaD + P_aux];
    P_end = [ ...
        nW*(P_mech(1) + P_cu(1))/etaD + P_aux, ...
        nW*(P_mech(2) + P_cu(2))/etaD + P_aux, ...
        nW*P_cu(3)/etaD + P_aux, ...
        nW*P_cu(4)/etaD + P_aux];

    % Exact integral of linear ramp P(t)^2 over dt is (P0^2 + P0*P1 + P1^2)/3 * dt
    meanSquareP = (P_start.^2 + P_start.*P_end + P_end.^2)/3.0;
    P_batt_rms = sqrt(sum(meanSquareP.*t_ph)/t_cycle);
    I_rms_mission = P_batt_rms/(specs.eta_wiring*specs.V_nom);

    mProf = struct( ...
        "name", missionName, ...
        "T_wheel", T_wheel, ...
        "t_ph", t_ph, ...
        "P_cu", P_cu, ...
        "P_mech", P_mech, ...
        "E_ph", E_ph, ...
        "t_cycle", t_cycle, ...
        "E_cycle", E_cycle, ...
        "P_avg", P_avg, ...
        "P_peak", P_peak, ...
        "P_batt_rms", P_batt_rms, ...
        "I_rms_mission", I_rms_mission);
end
