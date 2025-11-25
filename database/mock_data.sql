-- ========================================
-- WMPPS Mock Data - Comprehensive Dataset
-- ========================================

BEGIN;

-- Clean existing data (keeping users)
DELETE FROM alert_assignments;
DELETE FROM patrol_logs;
DELETE FROM tasks;
DELETE FROM gps_locations;
DELETE FROM incidents;
DELETE FROM alerts;
DELETE FROM animals;
DELETE FROM species WHERE species_id > 5;
DELETE FROM rangers;

-- ========================================
-- SPECIES DATA
-- ========================================

INSERT INTO species (species_id, common_name, scientific_name, conservation_status, description, average_lifespan, adult_weight_kg, population_estimate, created_at) VALUES
(6, 'Black Rhino', 'Diceros bicornis', 'critically_endangered', 'Also known as the hook-lipped rhinoceros', 35, 1200, 150, CURRENT_TIMESTAMP),
(7, 'Cheetah', 'Acinonyx jubatus', 'vulnerable', 'Fastest land animal, can reach speeds of 120 km/h', 12, 55, 450, CURRENT_TIMESTAMP),
(8, 'Wild Dog', 'Lycaon pictus', 'endangered', 'Highly social and cooperative hunters', 11, 25, 280, CURRENT_TIMESTAMP),
(9, 'Giraffe', 'Giraffa camelopardalis', 'vulnerable', 'Tallest land animal with distinctive long neck', 25, 1200, 800, CURRENT_TIMESTAMP),
(10, 'Zebra', 'Equus quagga', 'near_threatened', 'Distinctive black and white striped coat', 25, 350, 1200, CURRENT_TIMESTAMP);

-- ========================================
-- ANIMALS DATA (30+ Animals)
-- ========================================

INSERT INTO animals (animal_id, species_id, name, tag_id, gender, date_of_birth, health_status, last_seen_location, last_seen_at, notes, created_at) VALUES
-- Elephants
('a1', 1, 'Tembo', 'ELE-001', 'male', '2015-03-15', 'healthy', ST_SetSRID(ST_MakePoint(36.8219, -1.2921), 4326), CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Alpha male of the northern herd', CURRENT_TIMESTAMP),
('a2', 1, 'Shani', 'ELE-002', 'female', '2018-07-22', 'healthy', ST_SetSRID(ST_MakePoint(36.8245, -1.2935), 4326), CURRENT_TIMESTAMP - INTERVAL '1 hour', 'Matriarch with 2 calves', CURRENT_TIMESTAMP),
('a3', 1, 'Kifaru', 'ELE-003', 'male', '2020-01-10', 'injured', ST_SetSRID(ST_MakePoint(36.8198, -1.2888), 4326), CURRENT_TIMESTAMP - INTERVAL '5 hours', 'Minor injury to left front leg, monitoring', CURRENT_TIMESTAMP),
('a4', 1, 'Nala', 'ELE-004', 'female', '2019-11-05', 'healthy', ST_SetSRID(ST_MakePoint(36.8267, -1.2952), 4326), CURRENT_TIMESTAMP - INTERVAL '30 minutes', 'Young adult, very active', CURRENT_TIMESTAMP),

-- Lions
('a5', 2, 'Simba', 'LION-001', 'male', '2016-06-20', 'healthy', ST_SetSRID(ST_MakePoint(36.8310, -1.2805), 4326), CURRENT_TIMESTAMP - INTERVAL '3 hours', 'Pride leader, 7 members', CURRENT_TIMESTAMP),
('a6', 2, 'Nala', 'LION-002', 'female', '2017-04-12', 'healthy', ST_SetSRID(ST_MakePoint(36.8325, -1.2815), 4326), CURRENT_TIMESTAMP - INTERVAL '3 hours', 'Breeding female', CURRENT_TIMESTAMP),
('a7', 2, 'Mufasa', 'LION-003', 'male', '2014-08-30', 'sick', ST_SetSRID(ST_MakePoint(36.8290, -1.2790), 4326), CURRENT_TIMESTAMP - INTERVAL '12 hours', 'Respiratory infection, under treatment', CURRENT_TIMESTAMP),
('a8', 2, 'Sarabi', 'LION-004', 'female', '2018-09-15', 'healthy', ST_SetSRID(ST_MakePoint(36.8335, -1.2820), 4326), CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Recently gave birth to 3 cubs', CURRENT_TIMESTAMP),

-- Leopards
('a9', 3, 'Shadow', 'LEO-001', 'male', '2017-02-28', 'healthy', ST_SetSRID(ST_MakePoint(36.8412, -1.2678), 4326), CURRENT_TIMESTAMP - INTERVAL '8 hours', 'Solitary, nocturnal hunter', CURRENT_TIMESTAMP),
('a10', 3, 'Spots', 'LEO-002', 'female', '2019-05-17', 'healthy', ST_SetSRID(ST_MakePoint(36.8445, -1.2695), 4326), CURRENT_TIMESTAMP - INTERVAL '6 hours', 'Excellent climber', CURRENT_TIMESTAMP),
('a11', 3, 'Ghost', 'LEO-003', 'male', '2016-12-03', 'healthy', ST_SetSRID(ST_MakePoint(36.8398, -1.2660), 4326), CURRENT_TIMESTAMP - INTERVAL '10 hours', 'Rarely seen, very elusive', CURRENT_TIMESTAMP),

-- Black Rhinos
('a12', 6, 'Tank', 'RHI-001', 'male', '2012-10-08', 'healthy', ST_SetSRID(ST_MakePoint(36.8156, -1.3045), 4326), CURRENT_TIMESTAMP - INTERVAL '4 hours', 'Large male, horn length 85cm', CURRENT_TIMESTAMP),
('a13', 6, 'Hope', 'RHI-002', 'female', '2015-03-22', 'healthy', ST_SetSRID(ST_MakePoint(36.8178, -1.3060), 4326), CURRENT_TIMESTAMP - INTERVAL '4 hours', 'Pregnant, due in 2 months', CURRENT_TIMESTAMP),
('a14', 6, 'Guardian', 'RHI-003', 'male', '2018-07-14', 'healthy', ST_SetSRID(ST_MakePoint(36.8134, -1.3028), 4326), CURRENT_TIMESTAMP - INTERVAL '6 hours', 'Young adult male', CURRENT_TIMESTAMP),

-- Cheetahs
('a15', 7, 'Flash', 'CHE-001', 'male', '2019-04-05', 'healthy', ST_SetSRID(ST_MakePoint(36.8523, -1.2556), 4326), CURRENT_TIMESTAMP - INTERVAL '5 hours', 'Fastest in the park', CURRENT_TIMESTAMP),
('a16', 7, 'Lightning', 'CHE-002', 'female', '2018-11-20', 'healthy', ST_SetSRID(ST_MakePoint(36.8545, -1.2575), 4326), CURRENT_TIMESTAMP - INTERVAL '7 hours', 'Mother of 4 cubs', CURRENT_TIMESTAMP),
('a17', 7, 'Bolt', 'CHE-003', 'male', '2020-02-12', 'healthy', ST_SetSRID(ST_MakePoint(36.8510, -1.2540), 4326), CURRENT_TIMESTAMP - INTERVAL '9 hours', 'Juvenile male', CURRENT_TIMESTAMP),

-- Wild Dogs
('a18', 8, 'Alpha', 'DOG-001', 'male', '2017-09-18', 'healthy', ST_SetSRID(ST_MakePoint(36.8634, -1.2445), 4326), CURRENT_TIMESTAMP - INTERVAL '3 hours', 'Pack alpha, 12 members', CURRENT_TIMESTAMP),
('a19', 8, 'Beta', 'DOG-002', 'female', '2018-01-25', 'healthy', ST_SetSRID(ST_MakePoint(36.8645, -1.2455), 4326), CURRENT_TIMESTAMP - INTERVAL '3 hours', 'Alpha female', CURRENT_TIMESTAMP),
('a20', 8, 'Scout', 'DOG-003', 'male', '2019-06-30', 'injured', ST_SetSRID(ST_MakePoint(36.8620, -1.2435), 4326), CURRENT_TIMESTAMP - INTERVAL '8 hours', 'Bite wound from hyena encounter', CURRENT_TIMESTAMP),

-- Giraffes
('a21', 9, 'Stretch', 'GIR-001', 'male', '2014-05-12', 'healthy', ST_SetSRID(ST_MakePoint(36.8756, -1.2334), 4326), CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Tallest in the herd, 5.8m', CURRENT_TIMESTAMP),
('a22', 9, 'Grace', 'GIR-002', 'female', '2016-08-19', 'healthy', ST_SetSRID(ST_MakePoint(36.8778, -1.2345), 4326), CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Elegant movements', CURRENT_TIMESTAMP),
('a23', 9, 'Spot', 'GIR-003', 'male', '2020-03-07', 'healthy', ST_SetSRID(ST_MakePoint(36.8745, -1.2320), 4326), CURRENT_TIMESTAMP - INTERVAL '1 hour', 'Young male, distinctive spots', CURRENT_TIMESTAMP),

-- Zebras
('a24', 10, 'Stripes', 'ZEB-001', 'male', '2018-02-14', 'healthy', ST_SetSRID(ST_MakePoint(36.8867, -1.2223), 4326), CURRENT_TIMESTAMP - INTERVAL '4 hours', 'Herd stallion', CURRENT_TIMESTAMP),
('a25', 10, 'Zara', 'ZEB-002', 'female', '2019-07-28', 'healthy', ST_SetSRID(ST_MakePoint(36.8889, -1.2234), 4326), CURRENT_TIMESTAMP - INTERVAL '4 hours', 'Lead mare', CURRENT_TIMESTAMP),
('a26', 10, 'Ziggy', 'ZEB-003', 'male', '2021-01-20', 'healthy', ST_SetSRID(ST_MakePoint(36.8845, -1.2212), 4326), CURRENT_TIMESTAMP - INTERVAL '3 hours', 'Young colt, very playful', CURRENT_TIMESTAMP),

-- Buffalo
('a27', 4, 'Boss', 'BUF-001', 'male', '2013-11-10', 'healthy', ST_SetSRID(ST_MakePoint(36.8978, -1.2112), 4326), CURRENT_TIMESTAMP - INTERVAL '5 hours', 'Large male, herd protector', CURRENT_TIMESTAMP),
('a28', 4, 'Bella', 'BUF-002', 'female', '2016-04-22', 'healthy', ST_SetSRID(ST_MakePoint(36.8995, -1.2125), 4326), CURRENT_TIMESTAMP - INTERVAL '5 hours', 'Mature breeding female', CURRENT_TIMESTAMP),
('a29', 4, 'Bruno', 'BUF-003', 'male', '2019-09-15', 'healthy', ST_SetSRID(ST_MakePoint(36.8965, -1.2100), 4326), CURRENT_TIMESTAMP - INTERVAL '6 hours', 'Young bull', CURRENT_TIMESTAMP),

-- Hippos
('a30', 5, 'Henry', 'HIP-001', 'male', '2012-07-05', 'healthy', ST_SetSRID(ST_MakePoint(36.9089, -1.2001), 4326), CURRENT_TIMESTAMP - INTERVAL '1 hour', 'Dominant male in river section', CURRENT_TIMESTAMP),
('a31', 5, 'Hilda', 'HIP-002', 'female', '2015-12-18', 'healthy', ST_SetSRID(ST_MakePoint(36.9095, -1.2008), 4326), CURRENT_TIMESTAMP - INTERVAL '1 hour', 'With young calf', CURRENT_TIMESTAMP),
('a32', 5, 'Hugo', 'HIP-003', 'male', '2020-05-30', 'healthy', ST_SetSRID(ST_MakePoint(36.9078, -1.1995), 4326), CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Juvenile male', CURRENT_TIMESTAMP);

-- ========================================
-- GPS LOCATIONS (Tracking History)
-- ========================================

-- Tembo (Elephant) movement history
INSERT INTO gps_locations (animal_id, location, accuracy_meters, altitude_meters, speed_kmh, recorded_at) VALUES
('a1', ST_SetSRID(ST_MakePoint(36.8195, -1.2905), 4326), 15, 1650, 4.5, CURRENT_TIMESTAMP - INTERVAL '24 hours'),
('a1', ST_SetSRID(ST_MakePoint(36.8205, -1.2912), 4326), 12, 1648, 5.2, CURRENT_TIMESTAMP - INTERVAL '18 hours'),
('a1', ST_SetSRID(ST_MakePoint(36.8210, -1.2918), 4326), 10, 1645, 4.8, CURRENT_TIMESTAMP - INTERVAL '12 hours'),
('a1', ST_SetSRID(ST_MakePoint(36.8215, -1.2920), 4326), 8, 1643, 3.5, CURRENT_TIMESTAMP - INTERVAL '6 hours'),
('a1', ST_SetSRID(ST_MakePoint(36.8219, -1.2921), 4326), 10, 1642, 2.1, CURRENT_TIMESTAMP - INTERVAL '2 hours');

-- Simba (Lion) movement history
INSERT INTO gps_locations (animal_id, location, accuracy_meters, speed_kmh, recorded_at) VALUES
('a5', ST_SetSRID(ST_MakePoint(36.8290, -1.2795), 4326), 20, 8.5, CURRENT_TIMESTAMP - INTERVAL '24 hours'),
('a5', ST_SetSRID(ST_MakePoint(36.8295, -1.2800), 4326), 18, 6.2, CURRENT_TIMESTAMP - INTERVAL '18 hours'),
('a5', ST_SetSRID(ST_MakePoint(36.8300, -1.2802), 4326), 15, 4.8, CURRENT_TIMESTAMP - INTERVAL '12 hours'),
('a5', ST_SetSRID(ST_MakePoint(36.8305, -1.2803), 4326), 12, 3.2, CURRENT_TIMESTAMP - INTERVAL '6 hours'),
('a5', ST_SetSRID(ST_MakePoint(36.8310, -1.2805), 4326), 10, 1.5, CURRENT_TIMESTAMP - INTERVAL '3 hours');

-- ========================================
-- RANGERS DATA
-- ========================================

INSERT INTO rangers (ranger_id, user_id, badge_number, assigned_area, current_location, availability_status, on_duty, last_location_update) VALUES
('r1', (SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'), 'RNG-001', 
    ST_SetSRID(ST_GeomFromText('POLYGON((36.80 -1.25, 36.85 -1.25, 36.85 -1.30, 36.80 -1.30, 36.80 -1.25))'), 4326),
    ST_SetSRID(ST_MakePoint(36.8250, -1.2750), 4326), 'available', true, CURRENT_TIMESTAMP),
('r2', (SELECT user_id FROM users WHERE email = 'ranger2@wmpps.org'), 'RNG-002', 
    ST_SetSRID(ST_GeomFromText('POLYGON((36.85 -1.25, 36.90 -1.25, 36.90 -1.30, 36.85 -1.30, 36.85 -1.25))'), 4326),
    ST_SetSRID(ST_MakePoint(36.8750, -1.2650), 4326), 'on_patrol', true, CURRENT_TIMESTAMP),
('r3', (SELECT user_id FROM users WHERE email = 'ranger3@wmpps.org'), 'RNG-003', 
    ST_SetSRID(ST_GeomFromText('POLYGON((36.80 -1.20, 36.85 -1.20, 36.85 -1.25, 36.80 -1.25, 36.80 -1.20))'), 4326),
    ST_SetSRID(ST_MakePoint(36.8200, -1.2250), 4326), 'available', true, CURRENT_TIMESTAMP);

-- ========================================
-- ALERTS DATA
-- ========================================

INSERT INTO alerts (alert_id, alert_type, priority, status, location, location_description, description, source_type, alert_metadata, created_at, acknowledged_at) VALUES
-- Critical Alerts
('alt1', 'poaching_activity', 'critical', 'new', ST_SetSRID(ST_MakePoint(36.8155, -1.3048), 4326), 'Near Rhino sanctuary', 'Gunshots heard near black rhino area. Immediate response required.', 'ranger_report', 
    '{"reporter": "Ranger John", "shots_fired": 3, "distance": "500m"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '15 minutes', NULL),

('alt2', 'injured_animal', 'high', 'acknowledged', ST_SetSRID(ST_MakePoint(36.8198, -1.2888), 4326), 'Northern plains', 'Elephant with severe limp spotted. Appears to be infection.', 'camera_trap',
    '{"animal_id": "a3", "severity": "moderate", "requires_vet": true}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '5 hours', CURRENT_TIMESTAMP - INTERVAL '4 hours'),

('alt3', 'suspicious_activity', 'high', 'investigating', ST_SetSRID(ST_MakePoint(36.8620, -1.2435), 4326), 'Eastern border fence', 'Multiple individuals spotted near fence line with equipment.', 'camera_trap',
    '{"individuals": 4, "time": "night", "equipment_visible": true}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '2 hours', CURRENT_TIMESTAMP - INTERVAL '1 hour'),

-- Medium Priority Alerts  
('alt4', 'boundary_breach', 'medium', 'investigating', ST_SetSRID(ST_MakePoint(36.9100, -1.2050), 4326), 'Southern fence section 7', 'Fence damage detected, possible animal or human intrusion.', 'sensor',
    '{"fence_section": "S-07", "breach_type": "cut_wire"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '8 hours', CURRENT_TIMESTAMP - INTERVAL '7 hours'),

('alt5', 'animal_distress', 'medium', 'new', ST_SetSRID(ST_MakePoint(36.8290, -1.2790), 4326), 'Western grasslands', 'Lion showing signs of illness, not moving with pride.', 'ranger_report',
    '{"animal_id": "a7", "symptoms": "lethargy, coughing", "separated_from_group": true}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '12 hours', NULL),

('alt6', 'unusual_behavior', 'medium', 'resolved', ST_SetSRID(ST_MakePoint(36.8545, -1.2575), 4326), 'Cheetah territory', 'Cheetah with cubs moving unusual pattern, possible threat nearby.', 'camera_trap',
    '{"animal_id": "a16", "cubs": 4, "pattern": "erratic"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '18 hours', CURRENT_TIMESTAMP - INTERVAL '10 hours'),

-- Low Priority Alerts
('alt7', 'maintenance_required', 'low', 'new', ST_SetSRID(ST_MakePoint(36.8450, -1.2700), 4326), 'Water point 12', 'Water pump malfunction at wildlife water point.', 'sensor',
    '{"pump_id": "WP-12", "issue": "low_pressure"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '24 hours', NULL),

('alt8', 'camera_malfunction', 'low', 'new', ST_SetSRID(ST_MakePoint(36.8750, -1.2350), 4326), 'Camera trap station 45', 'Camera not transmitting images, battery or hardware issue.', 'system',
    '{"camera_id": "CT-45", "last_transmission": "48 hours ago"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '30 hours', NULL);

-- ========================================
-- ALERT ASSIGNMENTS
-- ========================================

INSERT INTO alert_assignments (alert_id, ranger_id, assigned_by, assigned_at, accepted_at, status) VALUES
('alt2', 'r1', (SELECT user_id FROM users WHERE email = 'admin@wmpps.org'), CURRENT_TIMESTAMP - INTERVAL '4 hours', CURRENT_TIMESTAMP - INTERVAL '3 hours 50 minutes', 'accepted'),
('alt3', 'r2', (SELECT user_id FROM users WHERE email = 'admin@wmpps.org'), CURRENT_TIMESTAMP - INTERVAL '1 hour', CURRENT_TIMESTAMP - INTERVAL '55 minutes', 'accepted'),
('alt4', 'r3', (SELECT user_id FROM users WHERE email = 'admin@wmpps.org'), CURRENT_TIMESTAMP - INTERVAL '7 hours', CURRENT_TIMESTAMP - INTERVAL '6 hours 45 minutes', 'accepted');

-- ========================================
-- INCIDENTS DATA
-- ========================================

INSERT INTO incidents (incident_id, incident_type, location, location_description, reported_by, reported_at, occurred_at, severity, status, title, description, suspects_count, weapons_found, arrests_made) VALUES
('inc1', 'poaching_attempt', ST_SetSRID(ST_MakePoint(36.8175, -1.3055), 4326), 'Rhino sanctuary north entrance', 
    (SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'),
    CURRENT_TIMESTAMP - INTERVAL '3 days', CURRENT_TIMESTAMP - INTERVAL '3 days 2 hours', 'high', 'closed',
    'Attempted Rhino Poaching Thwarted', 
    'Rangers intercepted two suspects attempting to approach rhino sanctuary. Found with hunting rifles and tracking equipment. Both suspects arrested and handed to authorities.',
    2, true, 2),

('inc2', 'illegal_logging', ST_SetSRID(ST_MakePoint(36.8950, -1.2150), 4326), 'Eastern forest section',
    (SELECT user_id FROM users WHERE email = 'ranger2@wmpps.org'),
    CURRENT_TIMESTAMP - INTERVAL '7 days', CURRENT_TIMESTAMP - INTERVAL '7 days 5 hours', 'medium', 'closed',
    'Illegal Logging Activity Discovered',
    'Multiple trees cut down in protected forest area. Suspects fled before rangers arrived. Chainsaws and equipment confiscated.',
    3, false, 0),

('inc3', 'trespassing', ST_SetSRID(ST_MakePoint(36.8350, -1.2850), 4326), 'Central plains',
    (SELECT user_id FROM users WHERE email = 'ranger3@wmpps.org'),
    CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours', 'low', 'investigating',
    'Unauthorized Tourists Found in Restricted Area',
    'Group of 5 tourists found taking photos in restricted wildlife area. No malicious intent. Escorted out and warned.',
    5, false, 0),

('inc4', 'snare_trap_found', ST_SetSRID(ST_MakePoint(36.8680, -1.2480), 4326), 'Wild dog territory',
    (SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'),
    CURRENT_TIMESTAMP - INTERVAL '10 hours', CURRENT_TIMESTAMP - INTERVAL '12 hours', 'high', 'investigating',
    'Wire Snare Traps Discovered',
    'Multiple wire snare traps found in wild dog area. One wild dog freed from trap with minor injuries. Area being swept for more traps.',
    0, false, 0);

-- ========================================
-- PATROL LOGS
-- ========================================

INSERT INTO patrol_logs (ranger_id, start_time, end_time, observations, notes) VALUES
('r1', CURRENT_TIMESTAMP - INTERVAL '6 hours', CURRENT_TIMESTAMP - INTERVAL '2 hours',
    'Elephant herd of 8 spotted near water hole. All appeared healthy. Lion tracks seen heading east.',
    'No suspicious activity. All animals calm. Water levels good.'),

('r2', CURRENT_TIMESTAMP - INTERVAL '5 hours', CURRENT_TIMESTAMP - INTERVAL '1 hour',
    'Giraffe herd of 12 in acacia grove. Fresh tire tracks near eastern fence - investigating.',
    'Tire tracks appear recent (within 24 hours). Reported to command center.'),

('r3', CURRENT_TIMESTAMP - INTERVAL '8 hours', CURRENT_TIMESTAMP - INTERVAL '4 hours',
    'Zebra migration movement observed heading north. Estimated 200+ individuals. Cheetah family spotted.',
    'Migration pattern normal for season. Camera trap CT-23 needs battery replacement.'),

('r1', CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '2 days' + INTERVAL '4 hours',
    'Night patrol. Heard elephants communicating in distance. No poaching activity detected.',
    'Quiet night. Used thermal imaging - all clear.'),

('r2', CURRENT_TIMESTAMP - INTERVAL '4 days', CURRENT_TIMESTAMP - INTERVAL '4 days' + INTERVAL '5 hours',
    'Rhino count completed. All 3 tagged rhinos accounted for and healthy. Monitored drinking at waterhole.',
    'Excellent visibility. Rhino horn growth normal. No threats observed.');

-- ========================================
-- TASKS
-- ========================================

INSERT INTO tasks (title, description, assigned_to, assigned_by, priority, status, due_date, location) VALUES
-- Urgent Tasks
('Investigate Suspicious Activity', 'Check the area near alert ALT-003 for any signs of poachers or illegal activity.',
    (SELECT user_id FROM users WHERE email = 'ranger2@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'admin@wmpps.org'),
    'critical', 'in_progress', CURRENT_TIMESTAMP + INTERVAL '4 hours',
    ST_SetSRID(ST_MakePoint(36.8620, -1.2435), 4326)),

('Monitor Injured Elephant', 'Daily check on elephant Kifaru (ELE-003) leg injury. Report any changes.',
    (SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'admin@wmpps.org'),
    'high', 'in_progress', CURRENT_TIMESTAMP + INTERVAL '12 hours',
    ST_SetSRID(ST_MakePoint(36.8198, -1.2888), 4326)),

-- Regular Tasks
('Fence Repair Section S-07', 'Repair damaged fence wire at southern section. Bring wire cutters and replacement wire.',
    (SELECT user_id FROM users WHERE email = 'ranger3@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'manager@wmpps.org'),
    'medium', 'pending', CURRENT_TIMESTAMP + INTERVAL '2 days',
    ST_SetSRID(ST_MakePoint(36.9100, -1.2050), 4326)),

('Camera Trap Maintenance', 'Replace batteries and check memory cards for camera traps in zone B.',
    (SELECT user_id FROM users WHERE email = 'ranger2@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'manager@wmpps.org'),
    'medium', 'pending', CURRENT_TIMESTAMP + INTERVAL '3 days',
    ST_SetSRID(ST_MakePoint(36.8750, -1.2350), 4326)),

('Waterhole Inspection', 'Check all waterholes in assigned sector. Test water quality and pump functionality.',
    (SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'manager@wmpps.org'),
    'medium', 'pending', CURRENT_TIMESTAMP + INTERVAL '5 days',
    ST_SetSRID(ST_MakePoint(36.8450, -1.2700), 4326)),

-- Completed Tasks
('Weekly Rhino Count', 'Complete weekly rhino population count and health check.',
    (SELECT user_id FROM users WHERE email = 'ranger3@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'admin@wmpps.org'),
    'high', 'completed', CURRENT_TIMESTAMP - INTERVAL '2 days',
    ST_SetSRID(ST_MakePoint(36.8156, -1.3045), 4326)),

('Northern Perimeter Patrol', 'Complete standard patrol of northern boundary.',
    (SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'manager@wmpps.org'),
    'low', 'completed', CURRENT_TIMESTAMP - INTERVAL '1 day',
    NULL);

COMMIT;

-- ========================================
-- VERIFICATION QUERIES
-- ========================================

-- Count summary
SELECT 'Animals' as entity, COUNT(*) as count FROM animals
UNION ALL
SELECT 'Species', COUNT(*) FROM species
UNION ALL
SELECT 'GPS Locations', COUNT(*) FROM gps_locations
UNION ALL
SELECT 'Rangers', COUNT(*) FROM rangers
UNION ALL
SELECT 'Alerts', COUNT(*) FROM alerts
UNION ALL
SELECT 'Alert Assignments', COUNT(*) FROM alert_assignments
UNION ALL
SELECT 'Incidents', COUNT(*) FROM incidents
UNION ALL
SELECT 'Patrol Logs', COUNT(*) FROM patrol_logs
UNION ALL
SELECT 'Tasks', COUNT(*) FROM tasks;

-- Display alert status summary
SELECT status, COUNT(*) as count, priority
FROM alerts
GROUP BY status, priority
ORDER BY priority DESC, status;

ANALYZE;

