function [aircraft, wing, fuselage, hTail, vTail, designprob] = ...
        addHoosAerodynamics(aircraft, wing, fuselage, hTail, vTail, designprob)

    numcoeff = 10;
    B = fcn2optimexpr(@PrandtlCoefficients,wing.HalfSpan,...
        wing.RootChord,wing.TaperRatio,wing.Airfoil, ...
        numcoeff,'OutputSize',[numcoeff,1],'ReuseEvaluation',true);             % Prandtl Lifting Line Coefficients
    wing.ClAlpha = B(1)*pi*wing.AspectRatio;                                    % Lift Slope
    wing.Cd0 = wing.Airfoil.Cd0;                                                % Parasitic Drag
    wing.K = (1:2:2*numcoeff-1)*(B./B(1)).^2 ...
                    /(pi*wing.AspectRatio);                                     % Induced Drag               
    wing.K = wing.K+wing.Airfoil.K;   

    %aspect ratio considerations
    designprob.Constraints.WingAR = wing.AspectRatio>=6;
    designprob.Constraints.HTailAR = wing.AspectRatio<=12;

    %downwash
    hTail.Efficiency = 1;                                                       % Horizontal Tail Dynamic Pressure Ratio
    hTail.Downwash = 2/(2+wing.AspectRatio);                                    % Horizontal Tail Downwash gradient


    %horizontal tail
    numcoeff = 10;
    B = fcn2optimexpr(@PrandtlCoefficients,hTail.HalfSpan,...
    hTail.Chord,1,hTail.Airfoil, numcoeff,...
    'OutputSize',[numcoeff,1],'ReuseEvaluation',true);                      % Prandtl lifting-line Coefficients
    hTail.ClAlpha = B(1)*pi*hTail.AspectRatio;                                  % Lift Slope
    hTail.Cd0 = hTail.Airfoil.Cd0; 

    designprob.Constraints.HTailAR = hTail.AspectRatio>=4;
    designprob.Constraints.HTailAR = hTail.AspectRatio<=8;

    %vertical tail 


    numcoeff = 10;
    B = fcn2optimexpr(@PrandtlCoefficients,vTail.HalfSpan/2,...
    vTail.Chord,1,vTail.Airfoil, numcoeff,...
    'OutputSize',[numcoeff,1],'ReuseEvaluation',true);                      % Prandtl lifting-line Coefficients
    vTail.CFBeta = B(1)*pi*vTail.AspectRatio;                                   % Side Force Slope
    vTail.Cd0 = vTail.Airfoil.Cd0; 

    designprob.Constraints.VTailAR = vTail.AspectRatio>=3;
    designprob.Constraints.HTailAR = vTail.AspectRatio<=6;

    %fuselage drag 
    Cf = 0.455*(log(10)/log(aircraft.RePerLength*fuselage.Length))^2.58;        % Skin Friction Coefficient
    FF = (1+60/fuselage.Fineness^3 + fuselage.Fineness/400);                    % Form Factor
    fuselage.Cd = Cf*FF*fuselage.WettedArea/aircraft.ReferenceArea;             % Skin Friction Drag

    %whole aircraft coefficients
    aircraft.Cd0 = wing.Cd0 + fuselage.Cd...
    +hTail.Cd0*hTail.Efficiency*(hTail.PlanformArea/aircraft.ReferenceArea)...
    +vTail.Cd0*(vTail.PlanformArea/aircraft.ReferenceArea);                 % Parastic Drag
    aircraft.K = wing.K;                                                        % Lift Dependent Drag
    aircraft.ClAlpha = wing.ClAlpha;                                            % Lift Slope
    aircraft.ClMax = aircraft.ClAlpha*aircraft.StallAoA;                        % Max Lift
end