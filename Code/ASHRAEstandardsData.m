function [ASHRAE_62p1, ASHRAE_241] = ASHRAEstandardsData(nsd)
%ASHRAESTANDARDSDATA  Comprehensive ASHRAE 62.1-2022 & 241-2024 ventilation standards
%
%   [ASHRAE_62p1, ASHRAE_241] = ASHRAEstandardsData(nsd) returns two richly
%   annotated tables containing all relevant space types from:
%     • ASHRAE Standard 62.1-2022 (Ventilation for Acceptable Indoor Air Quality)
%     • ASHRAE Standard 241-2024 (Control of Infectious Aerosols)
%
%   Each table includes:
%     - Occupant density (#/100 m²)
%     - Typical exposure duration (h)
%     - Required outdoor/equivalent clean air rate (L/s·p)
%     - Typical MET value
%     - Derived spaciousness Vp (m³/person) assuming 3 m ceiling height
%     - clean air equivalent qc (L/s·p) = outdoor air + nsd×Vp/3.6
%     - Age distribution of occupants (17 age bands) for population-averaged risk
%
%   Input
%   -----
%    nsd : Non-ventilation removal rate (deposition + inactivation) [h⁻¹]
%          Default = 0.93 h⁻¹ (typical SARS-CoV-2 value from van Doremalen et al. (2020))
%
%   Output
%   ------
%    ASHRAE_62p1 : table for Standard 62.1-2022 (89 space types)
%    ASHRAE_241  : table for Standard 241-2024 (29 high-risk space types)
%
%   References
%   ----------
%   ASHRAE (2022). ANSI/ASHRAE Standard 62.1-2022.
%   ASHRAE (2024). ANSI/ASHRAE Standard 241-2024.
%   U.S. Census Bureau age distribution (2023–2025 estimates)
%   inhalation data estimated from inhalationRateByAgeGender.m
%
%   Author
%   ------
%   Jia Wei
%   The University of Hong Kong
%   u3554086@connect.hku.hk
%
%   Last update: 2025-12-09


    % Default non-ventilation removal rate
    if nargin < 1 || isempty(nsd)
        nsd = 0.93; % h⁻¹ (typical for SARS-CoV-2: deposition + inactivation)
    end
    if ~isscalar(nsd) || nsd < 0
        error('nsd must be a non-negative scalar (h⁻¹).');
    end
    
    % U.S. population age distribution (2023–2025 average, 17 bands)
    agePop = [0.11/10/12*1, 0.11/10/12*2, 0.11/10/12*3, 0.11/10/12*6, ...
          0.11/10*1, 0.11/10*1, 0.11/10*3, 0.11/10*4 + 0.13/10*1, ...
          0.13/10*5, 0.13/10*4 + 0.13/10*1, 0.13/10*9, 0.14, 0.13, ...
          0.12, 0.12, 0.08, 0.04];  % sums to 1

    % Helper: normalize age vector
    normalizeAge = @(v) v(:).' ./ sum(v);
    
    % Pre-defined age distributions (used multiple times)
    ageDist = struct(...
        'all',            normalizeAge(agePop), ...
        'age_over0',      normalizeAge(agePop), ...
        'age_over5',      normalizeAge(agePop .* [0 0 0 0 0 0 1/3 1 1 1 1 1 1 1 1 1 1]), ...
        'age_over8',      normalizeAge(agePop .* [0 0 0 0 0 0 0 1/5*3 1 1 1 1 1 1 1 1 1]), ...
        'age_over16',     normalizeAge(agePop .* [0 0 0 0 0 0 0 0 0 1 1 1 1 1 1 1 1]), ...        
        'age_over18',     normalizeAge(agePop .* [0 0 0 0 0 0 0 0 0 1/5*3 1 1 1 1 1 1 1]), ...
        'age_over21',     normalizeAge(agePop .* [0 0 0 0 0 0 0 0 0 0 1 1 1 1 1 1 1]), ...
        'age_over65',     normalizeAge(agePop .* [0 0 0 0 0 0 0 0 0 0 0 0 0 0 1/10*5 1 1]), ...
        'age_0_4',        normalizeAge(agePop .* [1 1 1 1 1 1 1/3*2 0 0 0 0 0 0 0 0 0 0]), ...
        'age_5_8',        normalizeAge(agePop .* [0 0 0 0 0 0 1/3 1/5*3 0 0 0 0 0 0 0 0 0]), ...
        'age_5_18',       normalizeAge(agePop .* [0 0 0 0 0 0 1/3*1 1 1 1/5*3 0 0 0 0 0 0 0]), ...
        'age_5_11',       normalizeAge(agePop .* [0 0 0 0 0 0 1/3*1 1 1/5*1 0 0 0 0 0 0 0 0]), ...
        'age_5_12',       normalizeAge(agePop .* [0 0 0 0 0 0 1/3 1 1/5*2 0 0 0 0 0 0 0 0]), ...
        'age_5_22',       normalizeAge(agePop .* [0 0 0 0 0 0 1/3 1 1 1 1/9*2 0 0 0 0 0 0]), ...
        'age_6_18',       normalizeAge(agePop .* [0 0 0 0 0 0 0 1 1 1/5*3 0 0 0 0 0 0 0]), ...
        'age_9_17',       normalizeAge(agePop .* [0 0 0 0 0 0 0 1/5*2 1 1/5*2 0 0 0 0 0 0 0]), ...
        'age_10_18',      normalizeAge(agePop .* [0 0 0 0 0 0 0 1/5*1 1 1/5*3 0 0 0 0 0 0 0]), ...
        'age_12_18',      normalizeAge(agePop .* [0 0 0 0 0 0 0 0 1/5*4 1/5*3 0 0 0 0 0 0 0]), ...
        'age_12_22',      normalizeAge(agePop .* [0 0 0 0 0 0 0 0 1/5*4 1 1/9*2 0 0 0 0 0 0]), ...
        'age_16_25',      normalizeAge(agePop .* [0 0 0 0 0 0 0 0 0 1 1/9*5 0 0 0 0 0 0]), ...         
        'age_18_25',      normalizeAge(agePop .* [0 0 0 0 0 0 0 0 0 1/5*3 1/9*5 0 0 0 0 0 0]), ...
        'age_18_35',      normalizeAge(agePop .* [0 0 0 0 0 0 0 0 0 1/5*3 1 1/10*6 0 0 0 0 0]), ...
        'age_18_64',      normalizeAge(agePop .* [0 0 0 0 0 0 0 0 0 1/5*3 1 1 1 1 1/10*5 0 0]), ...
        'age_18_65',      normalizeAge(agePop .* [0 0 0 0 0 0 0 0 0 1/5*3 1 1 1 1 1/10*6 0 0]), ...
        'age_less18',     normalizeAge(agePop .* [1 1 1 1 1 1 1 1 1 1/5*2 0 0 0 0 0 0 0]) ...
    );
    
    % ASHRAE 62.1-2022 data (89 space types)    
    spaceTypes62 = {...
        'Lobbies (public assembly spaces)'; 'Telephone/data entry'; 'Lobbies/prefunction'; 'Main entry lobbies (office buildings)';            ... % exposure duration: 0.1h
        'Occupiable storage rooms for liquids and gels'; 'Occupiable storage rooms for dry materials'; 'Animal surgery scrub';                  ... % exposure duration: 0.1h
        'Booking/waiting'; 'Mall common areas'; 'Reception areas'; 'Coffee stations'; 'Bank vaults or safe deposit';                            ... % exposure duration: 0.5h
        'Animal exam room'; 'Animal preparation rooms'; 'Animal procedure room'; 'Large-animal holding room';                                   ... % exposure duration: 0.5h
        'Lecture hall (fixed seats)'; 'Multi-use assembly'; 'Bars, cocktail lounges'; 'Cafeteria/fast-food dining';                             ... % exposure duration: 1.0h
        'Transportation waiting'; 'Restaurant dining rooms'; 'Lecture classroom'; 'Break rooms (crowded)'; 'Bowling Alley';                     ... % exposure duration: 1.0h
        'Health club (aerobic rooms)'; 'Classroom (age 9 plus)'; 'Music/theater/dance'; 'Classroom (ages 5-8)';                                 ... % exposure duration: 1.0h
        'Computer lab'; 'Daycare (through age 4)'; 'Media center'; 'Science laboratories'; 'University/college laboratories';                   ... % exposure duration: 1.0h
        'Break rooms (spacious)'; 'Art classroom'; 'Wood/metal shop'; 'Kitchen (cooking)'; 'Coin-operated laundries';                           ... % exposure duration: 1.0h
        'Banks or bank lobbies'; 'Health club (weight rooms)'; 'Laundry rooms, central'; 'Laundry rooms within dwelling units';                 ... % exposure duration: 1.0h
        'Pharmacy (prep. area)'; 'Photo studios'; 'Pet shops (animal areas)'; 'Libraries (public assembly spaces)';                             ... % exposure duration: 1.0h
        'Supermarket'; 'Gym, sports arena (play area)'; 'Shipping/receiving'; 'Animal imaging (MRI/CT/PET)'; 'Animal necropsy';                 ... % exposure duration: 1.0h
        'Animal postoperative recovery room'; 'Small-animal-cage room (static cages)'; 'Small-animal-cage room (ventilated cages)';             ... % exposure duration: 1.0h
        'Auditorium seating area'; 'Spectator areas'; 'Places of religious worship'; 'Multi-purpose assembly'; 'Disco/Dance floors';            ... % exposure duration: 2.0h
        'Courtrooms'; 'Stages, studios'; 'Conference/meeting'; 'Museums (children)'; 'Museums (galleries)'; 'Dayroom'; 'Daycare sickroom';      ... % exposure duration: 2.0h
        'Barbershop'; 'Beauty and nail salons'; 'Sorting, packing, light assembly' ; 'Computer (not printing)'; 'Animal operating rooms';       ... % exposure duration: 2.0h
        'Gambling Casinos'; 'Legislative chambers'; 'Cell'; 'Game arcades'; 'Guard stations'; 'Sales (except as below)';                        ... % exposure duration: 4.0h
        'Libraries (educational facilities)'; 'Manufacturing (excludes heavy industrial and process using chemicals )';                         ... % exposure duration: 4.0h
        'Barracks, sleeping areas'; 'Bedroom/living room'; 'office space'; 'Manufacturing where hazardous materials are not used'               ... % exposure duration: 4.0h
        };

    data62 = ...
        [150	0.1	    2.7	    1.5; 60	    0.1	    3.0	    1.5
        30	    0.1	    4.8	    2.0; 10	    0.1	    5.5	    2.0
        2	    0.1	    32.5    1.5; 2	    0.1	    17.5	1.5
        20	    0.1	    9.5	    2.3; 50	    0.5	    4.4	    1.5        
        40	    0.5	    4.6	    2.3; 30	    0.5	    3.5	    1.5        
        20	    0.5	    4.0	    1.5; 5	    0.5	    8.5	    2.3      
        20	    0.5	    8.0	    2.8; 20	    0.5	    9.5	    3.5      
        20	    0.5	    9.5	    3.0; 20	    0.5	    9.5	    3.5       
        150	    1.0	    4.0	    1.8; 100	1.0	    4.1	    1.8       
        100	    1.0	    4.7	    2.0; 100	1.0	    4.7	    2.0  
        100		1.0	    4.1	    3.5; 70		1.0	    5.1	    2.0       
        65		1.0	    4.3	    1.8; 50		1.0	    3.7	    1.5     
        40		1.0	    6.5	    3.8; 40		1.0	    10.8	8.0       
        35		1.0	    6.7	    1.8; 35		1.0	    5.9	    7.8       
        25		1.0	    7.4	    1.8; 25		1.0	    7.4	    1.5        
        25		1.0	    8.6	    3.3; 25		1.0	    7.4	    1.5        
        25		1.0	    8.6	    4.5; 25		1.0	    8.6	    3.5        
        25		1.0	    3.7	    1.5; 20		1.0	    9.5	    3.3      
        20		1.0	    9.5	    3.3; 20		1.0	    6.8	    3.3        
        20	    1.0	    6.8	    2.0; 15	    1.0	    5.8	    2.0      
        10	    1.0	    13.0	6.0; 10	    1.0	    8.5	    4.0      
        10	    1.0	    8.5	    4.0; 10	    1.0	    11.5	1.8      
        10	    1.0	    8.5	    1.8; 10	    1.0	    12.8	4.3       
        10	    1.0	    8.5	    1.5; 8	    1.0	    7.6	    2.3     
        7	    1.0	    22.9	7.0; 2	    1.0	    35.0	8.0        
        20	    1.0	    9.5	    3.0; 20	    1.0	    9.5	    4.5        
        20	    1.0	    9.5	    2.5; 20	    1.0	    9.5	    2.3     
        20	    1.0	    9.5	    2.3; 150	2.0	    2.7	    1.5       
        150		2.0	    4.0	    3.3; 120	2.0	    2.8	    1.3        
        120		2.0	    2.8	    1.5; 100	2.0	    10.3	7.8        
        70		2.0	    2.9	    1.5; 70		2.0	    5.4	    3.3       
        50		2.0	    3.1	    1.5; 40		2.0	    5.3	    3.3      
        40		2.0	    4.6	    2.0; 30		2.0	    3.5	    1.3      
        25		2.0	    8.6	    1.3; 25		2.0	    5.0	    1.3       
        25		2.0	    12.4	1.3; 7		2.0	    12.4	3.5     
        4		2.0	    10.0	1.5; 20		2.0	    9.5	    3.5        
        120		4.0	    4.6	    2.5; 50		4.0	    3.1	    1.5        
        25		4.0	    4.9	    1.0; 20		4.0	    8.3	    5.8        
        15		4.0	    4.5	    1.3; 15		4.0	    7.8	    2.3        
        10		4.0	    8.5	    1.5; 7		4.0	    17.9	3.0        
        20		8.0	    4.0	    1.0; 10		8.0	    5.5	    1.3       
        5		8.0	    8.5	    1.5; 7		8.0	    17.9	3.0];
        
    % Derived columns
    Vp62 = 100 ./ data62(:,1) * 3;                    % m³/person (3 m ceiling)
    qc62 = data62(:,3) + nsd .* Vp62 / 3.6;           % L/s·p (outdoor + equivalent from nsd)
    
    ASHRAE_62p1 = table(data62(:,1), data62(:,2), data62(:,3), data62(:,4), ...
        Vp62, qc62, ...
        'RowNames', spaceTypes62, ...
        'VariableNames', {'occupants (#/100 m2)','exposureDuration (h)','outdoorAirRate (L/s.p)',...
        'typicalMET','Vp (m3/person)','qc_CleanAirEquivalent (L/s.p)'});
    
    % Attach age distributions (89 × 17 matrix in a cell array)
    ASHRAE_62p1.age_population_percentage = {... % one row per space type
        ageDist.age_over0;                                  % Lobbies (public assembly spaces): All ages (0+ years)
        ageDist.age_18_64;                                  % Telephone/data entry: Adults (18─64 years)
        0.05*ageDist.age_less18 + 0.95*ageDist.age_over18;  % Lobbies/prefunction: Mostly adults (18+ years: 95%, few children: 5%)
        ageDist.age_18_64;                                  % Main entry lobbies (office buildings): Adults (18─64 years)
        ageDist.age_18_65;                                  % Occupiable storage rooms for liquids and gels: Working age (18─65 years)
        ageDist.age_18_65;                                  % Occupiable storage rooms for dry materials: Working age (18─65 years)
        ageDist.age_18_65;                                  % Animal surgery scrub: Working age (18─65 years)
        0.85*ageDist.age_over18 + 0.15*ageDist.age_18_65;   % Booking/waiting: 85% Adults (18+ years) + 15% staff (18–65 years)
        ageDist.age_over0;                                  % Mall common areas: All ages (0+ years)
        ageDist.age_over18;                                 % Reception areas: Mostly adults (18+ years)
        ageDist.age_18_64;                                  % Coffee stations: Adults (18─64 years)
        ageDist.age_over18;                                 % Bank vaults or safe deposit: Adults (18+ years)
        0.4*ageDist.age_over0 + 0.6*ageDist.age_18_65;      % Animal exam room: 60% Working age (18─65 years) + 40% pet owner (all ages)
        ageDist.age_18_65;                                  % Animal preparation rooms: Working age (18─65 years)
        ageDist.age_18_65;                                  % Animal procedure room: Working age (18─65 years)
        ageDist.age_18_65;                                  % Large-animal holding room: Working age (18─65 years)
        0.95*ageDist.age_16_25 + 0.05*ageDist.age_18_65;    % Lecture hall (fixed seats): 95% Students (16–25 years) + 5% educators (18–65 years)  
        0.85*ageDist.age_5_18 + 0.15*ageDist.age_18_65;     % Multi-use assembly: 85% Students (5–18 years) + 15% school community (18─65 years)
        ageDist.age_over21;                                 % Bars, cocktail lounges: Adults (21+ years, region-dependent)
        ageDist.age_over0;                                  % Cafeteria/fast-food dining: All ages (0+ years)
        ageDist.age_over0;                                  % Transportation waiting: All ages (0+ years)
        ageDist.age_over0;                                  % Restaurant dining rooms: All ages (0+ years)
        0.95*ageDist.age_12_22 + 0.05*ageDist.age_18_65;    % Lecture classroom: 95% Students (12–22 years) + 5% educators (18–65 years)
        ageDist.age_18_64;                                  % Break rooms (crowded): Adults (18─64 years)
        ageDist.age_over16;                                 % Bowling Alley: All ages (16+ years)
        ageDist.age_over16;                                 % Health club (aerobic rooms): Mostly adults (16+ years)
        0.90*ageDist.age_9_17 + 0.10*ageDist.age_18_65;     % Classroom (age 9 plus): 90% Students (9–17 years) + 10% educators (18–65 years)
        0.85*ageDist.age_5_18 + 0.15*ageDist.age_18_65;     % Music/theater/dance: 85% Students (5─18 years) + 15% educators(18─65 years)
        0.85*ageDist.age_5_8 + 0.15*ageDist.age_18_65;      % Classroom (ages 5-8): 85% Students (5─8 years) + 15% educators(18─65 years)
        0.90*ageDist.age_10_18 + 0.10*ageDist.age_18_65;    % Computer lab: 90% Students (10─18 years) + 10% educators(18─65 years)
        0.85*ageDist.age_0_4 + 0.15*ageDist.age_18_65;      % Daycare (through age 4): 85% Infants/toddlers (0─4 years)+ 15% educators (18─65 years)
        0.85*ageDist.age_5_18 + 0.15*ageDist.age_18_65;     % Media center: 85% Students (5─18 years) + 15% educators (18─65 years)
        0.70*ageDist.age_12_22 + 0.30*ageDist.age_18_65;    % Science laboratories: 70% Students (12─22 years) + 30% researchers (18─65 years)
        0.80*ageDist.age_18_25 + 0.20*ageDist.age_18_65;    % University/college laboratories: 80% Students (18─25 years) + 20% researchers (18─65 years)
        ageDist.age_18_64;                                  % Break rooms (spacious): Adults (18─64 years)
        0.70*ageDist.age_5_18 + 0.30*ageDist.age_18_65;     % Art classroom: 70% Students (5─18 years) + 30% for educators (18─65 years)
        0.85*ageDist.age_12_18 + 0.15*ageDist.age_18_65;    % Wood/metal shop: 85% Students (12─18 years) + 15% educators (18─65 years)
        ageDist.age_18_65;                                  % Kitchen (cooking): Working age (18–65 years)
        ageDist.age_over18;                                 % Coin-operated laundries: All ages (18+ years, primary users)
        ageDist.age_over18;                                 % Banks or bank lobbies: Mostly adults (18+ years)
        ageDist.age_over16;                                 % Health club (weight rooms): Mostly adults (16+ years)
        ageDist.age_over18;                                 % Laundry rooms, central: Mostly adults (18+ years)
        ageDist.age_over16;                                 % Laundry rooms within dwelling units: All ages (0+ years, adults primary)
        ageDist.age_18_65;                                  % Pharmacy (prep. area): Working age (18─65 years)
        0.70*ageDist.age_over0 + 0.30*ageDist.age_18_65;    % Photo studios: 30% Working age (18─65 years) + 70% clients (all ages)
        0.60*ageDist.age_over0 + 0.40*ageDist.age_18_65;    % Pet shops (animal areas): 40% Working age (18─65 years) + 60% customer (all ages)
        ageDist.age_over0;                                  % Libraries (public assembly spaces): All ages (0+ years)
        ageDist.age_over0;                                  % Supermarket: All ages (0+ years)
        ageDist.age_over0;                                  % Gym, sports arena (play area): All ages (0+ years)
        ageDist.age_18_65;                                  % Shipping/receiving: Working age (18─65 years)
        ageDist.age_18_65;                                  % Animal imaging (MRI/CT/PET): Working age (18─65 years)
        ageDist.age_18_65;                                  % Animal necropsy: Working age (18─65 years)
        ageDist.age_18_65;                                  % Animal postoperative recovery room: Working age (18─65 years)
        ageDist.age_18_65;                                  % Small-animal-cage room (static cages): Working age (18─65 years)
        ageDist.age_18_65;                                  % Small-animal-cage room (ventilated cages): Working age (18─65 years)
        ageDist.age_over0;                                  % Auditorium seating area: All ages (0+ years)
        ageDist.age_over0;                                  % Spectator areas: All ages (0+ years)
        ageDist.age_over0;                                  % Places of religious worship: All ages (0+ years)
        ageDist.age_over0;                                  % Multi-purpose assembly: All ages (0+ years)
        ageDist.age_over16;                                 % Disco/Dance floors: Teens and adults (16+ years)
        ageDist.age_over18;                                 % Courtrooms: Mostly adults (18+ years)
        0.75*ageDist.age_over5 + 0.25*ageDist.age_over18;   % Stages, studios: 75% All ages (5+ years, performed) + 25% adults (staff)
        ageDist.age_over18;                                 % Conference/meeting: Adults (18+ years)
        0.80*ageDist.age_5_12 + 0.20*ageDist.age_over18;    % Museums (children's): 80% Children (5─12 years) + 20% adults (chaperones)
        ageDist.age_over0;                                  % Museums (galleries): All ages (0+ years)
        0.85*ageDist.age_over18 + 0.15*ageDist.age_18_65;   % Dayroom: 85% Adults (18+ years) + 15% staff (18–65 years)
        0.90*ageDist.age_0_4 + 0.10*ageDist.age_18_65;      % Daycare sickroom: 90% Students (0─4 years, daycare attendees) + 10% nurses(18─65 years)
        0.10*ageDist.age_less18 + 0.90*ageDist.age_over18;  % Barbershop: 90% Mostly adults (18+ years) + 10% children (accompanied)
        ageDist.age_over18;                                 % Beauty and nail salons: Mostly adults (18+ years)
        ageDist.age_18_65;                                  % Sorting, packing, light assembly: Working age (18─65 years)
        ageDist.age_over8;                                  % Computer (not printing): All ages (8+ years)
        ageDist.age_18_65;                                  % Animal operating rooms: Working age (18─65 years)
        ageDist.age_over21;                                 % Gambling Casinos: Adults (21+ years, region-dependent)
        ageDist.age_over18;                                 % Legislative chambers: Adults (18+ years)
        ageDist.age_over18;                                 % Cell: Adults (18+ years)
        ageDist.age_6_18;                                   % Game arcades: Children and teens (6─18 years)
        ageDist.age_18_65;                                  % Guard stations: Working age (18─65 years)
        ageDist.age_over0;                                  % Sales (except as below): All ages (0+ years)
        0.80*ageDist.age_5_22 + 0.20*ageDist.age_18_65;     % Libraries (educational facilities): 80% Students (5–22 years) + 20% educators&staff (18–65 years)
        ageDist.age_18_65;                                  % Manufacturing (excludes heavy industrial and process using chemicals): Working age (18─65 years)
        0.95*ageDist.age_18_35 + 0.05*ageDist.age_18_65;    % Barracks, sleeping areas: 95% Adults (18–35 years, primary) + 5% staff (18–65 years)
        ageDist.age_over0;                                  % Bedroom/living room: All ages (0+ years)
        ageDist.age_18_64;                                  % office space: Adults (18─64 years)
        ageDist.age_18_65;                                  % Manufacturing where hazardous materials are not used: Working age (18─65 years)
        }; 
    
    % ASHRAE 241-2024 data (29 high-risk space types)
    spaceTypes241 = ...
        {'Audotorium'; 'Cafeteria'; 'Call center'; 'Convention'; 'corectional cell'; 'correctional dayroom'; 'Daycare';
        'Elementary School'; 'Gym'; 'Health care exam room'; 'Health care group treament area'; 'Health care patient room';
        'Health care resident room'; 'Health care waiting room'; 'High school'; 'Lecture hall'; 'Lobbies'; 'Manufacturing';
        'Museum'; 'Office'; 'Place of religious workship'; 'Residential common space'; 'Residential dwelling unit';
        'Restaurant'; 'Retail'; 'Sorting, packagin, light assembly'; 'Spectator area'; 'Transportation waiting'; 'Warehouse'};
    data241 = ...
        [150	2.0	    25	    1.3; 100		1.0	    30	    2.0
        60		4.0	    15	    1.5; 150		4.0	    30	    1.3
        25		8.0	    15	    1.0; 30		    4.0	    20	    1.3
        25		4.0	    20	    1.8; 25		    4.0	    20	    1.3
        7		1.0	    40	    7.0; 20		    1.0	    20	    1.3
        20		1.0	    35	    1.3; 20		    8.0	    35	    1.0
        20		8.0	    25	    1.0; 50		    2.0	    45	    1.3
        35		4.0	    20	    1.3; 150		1.0	    25	    1.3
        150		0.5	    25	    1.5; 7		    4.0	    25	    3.0
        40		4.0	    30	    1.8; 5		    4.0	    15	    1.5
        120		2.0	    25	    1.3; 30		    4.0	    25	    1.3
        3		8.0	    15	    1.0; 70		    1.0	    30	    2.0
        15		1.0	    20	    1.8; 7		    4.0	    10	    3.5
        150		2.0	    25	    1.3; 100		1.0	    30	    1.3
        2		4.0	    10	    2.0];
   
    Vp241 = 100 ./ data241(:,1) * 3;                % m³/person (3 m ceiling)
    qc241 = data241(:,3) + nsd .* Vp241 / 3.6;      % L/s·p (outdoor + equivalent from nsd)
    
    ASHRAE_241 = table(data241(:,1), data241(:,2), data241(:,3), data241(:,4), ...
        Vp241, qc241, ...
        'RowNames', spaceTypes241, ...
        'VariableNames', {'occupants (#/100 m2)','exposureDuration (h)','ECAi rate (L/s.p)',...
        'typicalMET','Vp (m3/person)','qc_CleanAirEquivalent (L/s.p)'});

    ASHRAE_241.age_population_percentage = {...
        ageDist.age_over0;                                  % Audotorium: All ages (0+ years)
        ageDist.age_over0;                                  % Cafeteria: All ages (0+ years)
        ageDist.age_18_64;                                  % Call center: Adults (18–64 years)
        0.95*ageDist.age_over18 + 0.05*ageDist.age_less18;  % Convention: Mostly adults (95% 18+ years, 5% few children)
        ageDist.age_over18;                                 % Corectional cell: Adults (18+ years)
        0.85*ageDist.age_over18 + 0.15*ageDist.age_18_65;   % Correctional dayroom: 85% Adults (18+ years) + 15% staff (18–65 years)
        0.85*ageDist.age_0_4 + 0.15*ageDist.age_18_65;      % Daycare: 85% Infants/toddlers (0–4 years) + 15% educators (18–65 years)
        0.85*ageDist.age_5_11 + 0.15*ageDist.age_18_65;     % Elementary School: 85% Students (5–11 years) + 15% educators (18–65 years)
        ageDist.age_over0;                                  % Gym: All ages (0+ years)
        0.70*ageDist.age_over0 + 0.30*ageDist.age_18_65;    % Health care exam room: 70% All ages (0+ years, patients) + 30% clinicians (18–65 years)
        0.75*ageDist.age_over0 + 0.25*ageDist.age_18_65;    % Health care group treament area: 75% All ages (0+ years, patients) + 25% clinicians (18–65 years)        
        0.80*ageDist.age_over0 + 0.20*ageDist.age_18_65;    % Health care patient room: 80% All ages (0+ years, patients) + 20% nurses (18–65 years)
        0.85*ageDist.age_over65 + 0.15*ageDist.age_18_65;   % Health care resident room: 85% Elderly (65+ years, residents) + 15% caregivers (18–65 years)
        0.90*ageDist.age_over0 + 0.10*ageDist.age_18_65;    % Health care waiting room: 90% All ages (0+ years, visitors/patients) + 10% staff (18–65 years)
        0.90*ageDist.age_12_18 + 0.10*ageDist.age_18_65;    % High school: 90% Students (12–18 years) + 10% educators (18–65 years)
        0.95*ageDist.age_16_25 + 0.05*ageDist.age_18_65;    % Lecture hall: 95% Students (16–25 years) + 5% educators (18–65 years)
        ageDist.age_over0;                                  % Lobbies: All ages (0+ years)
        ageDist.age_18_65;                                  % Manufacturing: Working age (18–65 years)
        ageDist.age_over0;                                  % Museum: All ages (0+ years)
        ageDist.age_18_64;                                  % Office: Adults (18–64 years)
        ageDist.age_over0;                                  % Place of religious workship: All ages (0+ years)
        ageDist.age_over0;                                  % Residential common space: All ages (0+ years, residents)
        ageDist.age_over0;                                  % Residential dwelling unit: All ages (0+ years, residents)
        ageDist.age_over0;                                  % Restaurant: All ages (0+ years)
        ageDist.age_over0;                                  % Retail: All ages (0+ years)
        ageDist.age_18_65;                                  % Sorting, packagin, light assembly: Working age (18–65 years)
        ageDist.age_over0;                                  % Spectator area: All ages (0+ years)
        ageDist.age_over0;                                  % Transportation waiting: All ages (0+ years)
        ageDist.age_18_65                                   % Warehouse: Working age (18–65 years)
        };
end