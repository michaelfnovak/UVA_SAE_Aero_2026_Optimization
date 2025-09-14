function [aircraft,designprob] = addHoosPerformance(aircraft, S, cbar, designprob)

    gravity = 9.81;                                                                    % Acceleration of gravity [m/s^2]
    airDensity = 1.225;  

    %Static Margin--------------------------------------------------------
    aircraft.StaticMargin = (aircraft.NeutralPoint - aircraft.Xcg)/cbar;
    designprob.Constraints.StaticMarginU = aircraft.StaticMargin<=0.25;
    designprob.Constraints.StaticMarginL = aircraft.StaticMargin>=0.05;

    %Ground Roll Distance-------------------------------------------------
    aircraft.WingLoading = aircraft.Mass*gravity/aircraft.ReferenceArea;              % Wing Loading [N/m^2]
    aircraft.StallSpeed = sqrt(2*aircraft.WingLoading/(airDensity*aircraft.ClMax));   % Stall Speed [m/s]
    aircraft.TakeOffSpeed = 1.15*aircraft.StallSpeed;                                 % Take off speed [m/s]
    aircraft.ClTO = aircraft.Mass*gravity/...
         (1/2*airDensity*aircraft.TakeOffSpeed^2*S);
    KT = aircraft.MaxThrust/(aircraft.Mass*gravity)-aircraft.RollingResistance;
    KA = (airDensity/(2*aircraft.WingLoading))*...
         (aircraft.RollingResistance*aircraft.ClTO-aircraft.Cd0-aircraft.K...
         *aircraft.ClTO^2);
    aircraft.GroundRoll = log(1+KA/KT*aircraft.TakeOffSpeed^2)/(2*gravity*KA);        % Ground Roll before take off [m]
    
    designprob.Constraints.GroundRoll = aircraft.GroundRoll<=30.48; %must be <100 ft 
end