[aircraft, wing, fuselage, hTail, vTail, payload, initialValues] = HoosInitializeAircraft;

designprob = optimproblem('ObjectiveSense','maximize');

[aircraft, wing, fuselage, hTail, vTail, designprob] = ...
    addHoosAerodynamics(aircraft, wing, fuselage, hTail, vTail, designprob);

[aircraft, wing, fuselage, hTail, vTail, payload, designprob] = ... 
    addHoosWeightandSizing(aircraft, wing, fuselage, hTail, vTail, payload, designprob);

[myAircraft, CruiseState] = createFixedWing(aircraft.Mass, wing, hTail, initialValues);

[aircraft, wing, vTail, designprob] = ...
    HoosAddStability(aircraft, wing, fuselage, hTail, vTail, payload, designprob, myAircraft, CruiseState);

[aircraft,designprob] =addHoosPerformance(aircraft, wing.PlanformArea, wing.MeanChord, designprob);

% Design optimization problem----------------------------
designprob.Objective = payload.Mass;  % maximize total payload mass

options = optimoptions(designprob);
options.MaxFunctionEvaluations = Inf;
options.MaxIterations = Inf;
options.FunctionTolerance = 1e-6; 
options.StepTolerance = 1e-8;
options.ConstraintTolerance = 1e-4;
options.PlotFcn = {'optimplotconstrviolation','optimplotfvalconstr'};
options.UseParallel = true;
options.Display = 'off';

% Solve the problem
[finalValues, maxScore] = solve(designprob, initialValues, 'Options', options);

% Display results
disp(['Maximum payload mass: ', num2str(maxScore), ' kg']);

% Compute equivalent number of 2L bottles
nCols = 2;
nBottles = nCols * (finalValues.payloadLength / payload.Cyl.Height);
fprintf('Equivalent number of 2L bottles: %.2f\n', nBottles);


