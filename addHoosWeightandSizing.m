function [aircraft, wing, fuselage, hTail, vTail, payload, designprob] = ...
    addHoosWeightandSizing(aircraft, wing, fuselage, hTail, vTail, payload, designprob)

%% ========================
%% Wing geometry constraints
%% ========================

% Wing tip chord
wing.TipChord = wing.TaperRatio * wing.RootChord;

% Minimum tip chord constraint (m)
designprob.Constraints.WingTipChord = wing.TipChord >= 0.1016;  % 10.16 cm

% Wing span constraints (72 in < span < 120 in)
minSpan = 72 * 0.0254;   % m
maxSpan = 120 * 0.0254;  % m

% Compute span from planform area and average chord
wing.Span = 2 * wing.HalfSpan; 

designprob.Constraints.WingSpanMin = wing.Span >= minSpan;
designprob.Constraints.WingSpanMax = wing.Span <= maxSpan;

%% ========================
%% Fuselage mass
%% ========================

% Fixed fuselage width (already matches 2 bottles across)
% Fuselage mass contribution
fuselage.Mass = fuselage.Density * 0.75 * fuselage.WettedArea;

% Fuselage must be long enough to fit payload
fuselage.MinLengthReq = payload.Length; 
designprob.Constraints.fuselageLength = fuselage.Length >= fuselage.MinLengthReq;


%% ========================
%% Tail mass
%% ========================

wing.Mass = wing.Density * wing.PlanformArea;
hTail.Mass = hTail.Density * hTail.PlanformArea;
vTail.Mass = vTail.Density * vTail.PlanformArea;

%% ========================
%% Payload mass (continuous)
%% ========================

% Number of bottles along fuselage (continuous)
nCols = 2;  
nAlong = payload.Length / payload.Cyl.Height;

% Total payload mass
payload.Mass = nCols * nAlong * payload.Cyl.MassEach;

designprob.Constraints.PayloadFit = payload.XLoc + payload.Length <= fuselage.Length;


%% ========================
%% Gross aircraft mass
%% ========================

aircraft.Mass = fuselage.Mass + wing.Mass + hTail.Mass + vTail.Mass ...
                + aircraft.Avionics.Mass + payload.Mass;

% SAE max weight constraint
designprob.Constraints.GrossWeight = aircraft.Mass <= 24.9;

%% ========================
%% Aircraft CG
%% ========================

wing.Xcg = wing.XLoc + 0.3 * wing.RootChord;          % 0.3 chord assumed
payload.Xcg = payload.XLoc + payload.Length/2;        % continuous payload
hTail.Xcg = fuselage.Length - 0.6 * hTail.Chord;     % assumed
vTail.Xcg = fuselage.Length - 0.6 * vTail.Chord;     % assumed

% Weighted average CG
aircraft.Xcg = (fuselage.Mass * fuselage.Xcg + ...
                wing.Mass * wing.Xcg + ...
                hTail.Mass * hTail.Xcg + ...
                vTail.Mass * vTail.Xcg + ...
                aircraft.Avionics.Xcg * aircraft.Avionics.Mass + ...
                payload.Xcg * payload.Mass) / aircraft.Mass;

%% ========================
%% Tail positioning constraints
%% ========================

% Ensure horizontal and vertical tails are aft of wing
designprob.Constraints.HTailLoc = fuselage.Length - hTail.Chord - (wing.XLoc + wing.RootChord) >= 0.1;
designprob.Constraints.VTailLoc = fuselage.Length - vTail.Chord - (wing.XLoc + wing.RootChord) >= 0.1;

end










