function [aircraft, wing, fuselage, hTail, vTail, payload, initialValues] = HoosInitializeAircraft
    
    %WING PARAMETERS---------------------------------------------------
    wing.Airfoil.Name = 'Selig 1223';                                      % Airfoil Name
    wing.Airfoil.ClAlpha = 0.145*180/pi;                                   % Airfoil Lift Slope [per deg]
    wing.Airfoil.Cd0 = 0.04;                                               % Airfoil Zero Lift Drag Coefficient
    wing.Airfoil.Cl0 = 1.2;                                                % Airfoil Lift at 0 AoA
    wing.Airfoil.Alpha0L = -5*pi/180;                                      % Airfoil Zero Lift AoA
    wing.Airfoil.K = 0;                                                    % Airfoil Parasitic Drag efficiency 
    wing.Airfoil.StallAoA = 15*pi/180;                                     % Airfoil Aerodynamic Stall Angle of Attack [deg]

    wing.Density = 1.5;                                                    % Mass per unit area [kg/m^2]
    wing.HalfSpan = optimvar('b_w','LowerBound',0.914,'UpperBound',1.524);       % Half Span [m]
    initialValues.b_w = 1;                                                 % Half Span Initial Value [m]
    wing.RootChord = optimvar('cr_w','LowerBound',0.101);                      % Root Chord [m]
    initialValues.cr_w = 0.12;                                              % Root Chord Initial Value [m]
    wing.TaperRatio = optimvar('lambda_w','LowerBound',0,'UpperBound',1);  % Taper Ratio
    initialValues.lambda_w = 0.99;                                         % Taper Ratio Initial Value
    wing.MeanChord = (1+wing.TaperRatio)...
        *wing.RootChord/2;                                                 % Mean Chord [m]
    wing.AspectRatio = 2*wing.HalfSpan/wing.MeanChord;                     % Aspect Ratio
    wing.PlanformArea = (1+wing.TaperRatio)...
        *wing.RootChord*wing.HalfSpan;                                     % Planform Area [m^2]
    wing.XLoc = optimvar('X_w','LowerBound', 0);                           % Placement Location in X-dir [m]
    initialValues.X_w = 0.31;                                              % X Location Initial Value [m]
    wing.Xac = wing.XLoc+0.25*wing.RootChord;                              % Aerodynamic Center [m]


    %Avionics------------------------------------------------------------------
    % ========================
    % Avionics Parameters
    % ========================
    aircraft.Avionics.Mass   = 1.5;    % Weight of Electronics [kg]
    aircraft.Avionics.Xcg    = 0.05;   % CG Location of Electronics [m]
    aircraft.Avionics.Length = 0.25;   % Length of fuselage occupied by Electronics [m]

    % ========================
    % FUSELAGE
    % ========================
    
    % Fixed width to fit 2 bottles across (along wing axis)
    nCols = 2;                                  % number of bottles across width
    payload.Cyl.Radius = 0.055;                 % [m] ~ 11 cm radius
    payload.Cyl.Height = 0.32;                  % [m] ~ 32 cm tall
    payload.Cyl.MassEach = 1.81;                % [kg] per filled bottle
    
    payload.Width  = 2 * payload.Cyl.Radius * nCols;  % fuselage width
    payload.Height = 2 * payload.Cyl.Radius;         % single layer height
    
    % Fuselage width fixed
    fuselage.SideLength = payload.Width;       % square cross-section, fixed
    fuselage.Density = 2;                      % kg/m^2
    
    % Fuselage length as an optimization variable (can stretch to fit payload)
    fuselage.Length = optimvar('l_f','LowerBound',0.5,'UpperBound',3);  % reasonable bounds
    initialValues.l_f = 1;
    
    % Derived properties
    fuselage.Fineness   = fuselage.Length / sqrt(4/pi * fuselage.SideLength^2); % Fineness ratio
    fuselage.WettedArea = 4*fuselage.SideLength * fuselage.Length;
    fuselage.Volume = fuselage.Length * fuselage.SideLength^2;
    fuselage.Xcg = fuselage.Length/2;

    % ========================
    % PAYLOAD
    % ========================
    
    % Continuous payload length along fuselage
    payload.Length = optimvar('payloadLength','LowerBound',payload.Cyl.Height,'UpperBound',3); 
    initialValues.payloadLength = 0.64;  % starting guess (~2 bottles stacked)
    
    % Compute total payload mass (continuous)
    nAlong = payload.Length / payload.Cyl.Height;         
    payload.Mass = nCols * nAlong * payload.Cyl.MassEach; 
    
    % Payload location along fuselage
    payload.XLoc = optimvar('X_p','LowerBound',0.1,'UpperBound',2); 
    initialValues.X_p = 0.1;
    
    % Payload CG along fuselage
    payload.Xcg = payload.XLoc + payload.Length/2;
    
    % ========================
    % FUSELAGE FIT CONSTRAINTS
    % ========================
    fuselage.MinLengthReq = payload.Length;  % fuselage must be at least long enough to fit payload
    
    



   

    %Horizontal Tail ----------------------------------------------------
    hTail.Airfoil.Name = 'NACA 0012';                                      % Airfoil Name
    hTail.Airfoil.ClAlpha = 0.1*180/pi;                                    % Airfoil Lift Slope [per deg]
    hTail.Airfoil.Cd0 = 0.03;                                              % Airfoil Zero Lift Drag Coefficient
    hTail.Airfoil.K = 0;                                                   % Airfoil Drag efficiency 
    hTail.Density = 2;                                                     % Tail mass per unit area [kg/m^2]
    hTail.Airfoil.StallAoA = 10.5*pi/180;                                  % Airfoil Aerodynamic Stall Angle of Attack [deg]
    hTail.HalfSpan = optimvar('b_ht','LowerBound',0.2,'UpperBound',0.42);  % Half Span [m]
    initialValues.b_ht = 0.3;                                              % Half Span Initial Value [m]
    hTail.Chord = optimvar('c_ht','LowerBound',0.08);                      % Chord Length [m]
    initialValues.c_ht = 0.12;                                             % Chord Length Initial Value [m]
    hTail.AspectRatio = 2*hTail.HalfSpan/hTail.Chord;                      % Aspect Ratio
    hTail.PlanformArea = 2*hTail.Chord*hTail.HalfSpan;                     % Planform Area [m^2]
    hTail.Xac = fuselage.Length-0.75*hTail.Chord;                          % Aerodynamic Center [m]
    hTail.XLoc = fuselage.Length-hTail.Chord; 
    
    
    %Vertical Tail---------------------------------------------------------
    vTail.Airfoil.Name = 'NACA 0012';                                      % Airfoil Name
    vTail.Airfoil.ClAlpha = 0.1*180/pi;                                    % Airfoil Lift Slope [per deg]
    vTail.Airfoil.Cd0 = 0.03;                                              % Airfoil Zero Lift Drag Coefficient
    vTail.Airfoil.K = 0;                                                   % Airfoil Drag efficiency 
    vTail.Density = 2;                                                     % Tail mass per unit area [kg/m^2]
    vTail.Airfoil.StallAoA = 10.5*pi/180;                                  % Airfoil Aerodynamic Stall Angle of Attack [deg]
    vTail.HalfSpan = optimvar('b_vt','LowerBound',0.2);  % Half Span [m]
    initialValues.b_vt = 1;                                              % Half Span Initial Value [m]
    vTail.Chord = optimvar('c_vt','LowerBound',0.08);                      % Chord Length [m]
    initialValues.c_vt = 0.12;                                             % Chord Length Initial Value [m]
    vTail.AspectRatio = vTail.HalfSpan/vTail.Chord;                        % Aspect Ratio
    vTail.PlanformArea = vTail.Chord*vTail.HalfSpan;                       % Planform Area [m^2]
    vTail.Xac = fuselage.Length-0.75*vTail.Chord;                          % Aerodynamic Center [m]
    vTail.XLoc = fuselage.Length-vTail.Chord;                              % Leading Edge Location [m]
    
    

    %Thrust--------------------------------------------------------------
    aircraft.MaxThrust = 35;                                             % Max Thrust [N]
    aircraft.DynamicThrustQuad = -0.0006;                                 % Quadratic Term Dynamic Thrust Coefficient [kg*m]

    %General Aircraft Parameters-----------------------------------------
    aircraft.RePerLength = 5e5;                                           % Reynolds Number per unit length [per m]
    aircraft.ReferenceArea = wing.PlanformArea;                           % Reference Area [m^2]
    aircraft.StallAoA = wing.Airfoil.StallAoA;                            % Stall Aerodynamic Angle of Attack [deg]
    aircraft.RollingResistance = 0.004;                                   % Rolling Resistance
    aircraft.TakeOffAoA = 5*pi/180;                                       % Aerodynamic Angle of Attack at Take off [deg]

end