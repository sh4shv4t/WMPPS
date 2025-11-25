-- ========================================
-- WMPPS Mock Data - Simplified
-- ========================================

BEGIN;

-- Clean existing non-user data
DELETE FROM alert_assignments;
DELETE FROM patrol_logs;
DELETE FROM tasks;
DELETE FROM gps_locations;
DELETE FROM incidents;
DELETE FROM alerts;
DELETE FROM animals WHERE animal_id NOT LIKE 'a%' OR LENGTH(animal_id) > 3;
DELETE FROM rangers;

-- ========================================
-- ADDITIONAL SPECIES
-- ========================================

INSERT INTO species (common_name, scientific_name, conservation_status, description) VALUES
('Black Rhino', 'Diceros bicornis', 'CR', 'Also known as the hook-lipped rhinoceros'),
('Cheetah', 'Acinonyx jubatus', 'VU', 'Fastest land animal'),
('Wild Dog', 'Lycaon pictus', 'EN', 'Highly social pack hunters'),
('Giraffe', 'Giraffa camelopardalis', 'VU', 'Tallest land animal'),
('Zebra', 'Equus quagga', 'NT', 'Distinctive black and white stripes')
ON CONFLICT (scientific_name) DO NOTHING;

-- ========================================
-- ADDITIONAL ANIMALS (20 more)
-- ========================================

INSERT INTO animals (tag_id, species_id, common_name, gender, date_of_birth, health_status, last_seen_location, last_seen_at, notes) VALUES
-- Elephants
('ELE-005', 1, 'Tembo', 'male', '2015-03-15', 'healthy', ST_SetSRID(ST_MakePoint(36.8219, -1.2921), 4326), CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Alpha male'),
('ELE-006', 1, 'Shani', 'female', '2018-07-22', 'healthy', ST_SetSRID(ST_MakePoint(36.8245, -1.2935), 4326), CURRENT_TIMESTAMP - INTERVAL '1 hour', 'Matriarch with 2 calves'),
('ELE-007', 1, 'Nala', 'female', '2019-11-05', 'healthy', ST_SetSRID(ST_MakePoint(36.8267, -1.2952), 4326), CURRENT_TIMESTAMP - INTERVAL '30 minutes', 'Young adult'),
-- Lions  
('LION-005', 2, 'Simba', 'male', '2016-06-20', 'healthy', ST_SetSRID(ST_MakePoint(36.8310, -1.2805), 4326), CURRENT_TIMESTAMP - INTERVAL '3 hours', 'Pride leader'),
('LION-006', 2, 'Sarabi', 'female', '2018-09-15', 'healthy', ST_SetSRID(ST_MakePoint(36.8335, -1.2820), 4326), CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Recently gave birth'),
-- Leopards
('LEO-004', 3, 'Shadow', 'male', '2017-02-28', 'healthy', ST_SetSRID(ST_MakePoint(36.8412, -1.2678), 4326), CURRENT_TIMESTAMP - INTERVAL '8 hours', 'Solitary hunter'),
('LEO-005', 3, 'Spots', 'female', '2019-05-17', 'healthy', ST_SetSRID(ST_MakePoint(36.8445, -1.2695), 4326), CURRENT_TIMESTAMP - INTERVAL '6 hours', 'Excellent climber'),
-- Rhinos
('RHI-001', 6, 'Tank', 'male', '2012-10-08', 'healthy', ST_SetSRID(ST_MakePoint(36.8156, -1.3045), 4326), CURRENT_TIMESTAMP - INTERVAL '4 hours', 'Large male'),
('RHI-002', 6, 'Hope', 'female', '2015-03-22', 'healthy', ST_SetSRID(ST_MakePoint(36.8178, -1.3060), 4326), CURRENT_TIMESTAMP - INTERVAL '4 hours', 'Pregnant'),
-- Cheetahs
('CHE-001', 7, 'Flash', 'male', '2019-04-05', 'healthy', ST_SetSRID(ST_MakePoint(36.8523, -1.2556), 4326), CURRENT_TIMESTAMP - INTERVAL '5 hours', 'Fastest in park'),
('CHE-002', 7, 'Lightning', 'female', '2018-11-20', 'healthy', ST_SetSRID(ST_MakePoint(36.8545, -1.2575), 4326), CURRENT_TIMESTAMP - INTERVAL '7 hours', 'Mother of 4 cubs'),
-- Wild Dogs
('DOG-001', 8, 'Alpha', 'male', '2017-09-18', 'healthy', ST_SetSRID(ST_MakePoint(36.8634, -1.2445), 4326), CURRENT_TIMESTAMP - INTERVAL '3 hours', 'Pack alpha'),
('DOG-002', 8, 'Beta', 'female', '2018-01-25', 'healthy', ST_SetSRID(ST_MakePoint(36.8645, -1.2455), 4326), CURRENT_TIMESTAMP - INTERVAL '3 hours', 'Alpha female'),
-- Giraffes
('GIR-001', 9, 'Stretch', 'male', '2014-05-12', 'healthy', ST_SetSRID(ST_MakePoint(36.8756, -1.2334), 4326), CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Tallest, 5.8m'),
('GIR-002', 9, 'Grace', 'female', '2016-08-19', 'healthy', ST_SetSRID(ST_MakePoint(36.8778, -1.2345), 4326), CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Elegant'),
-- Zebras
('ZEB-001', 10, 'Stripes', 'male', '2018-02-14', 'healthy', ST_SetSRID(ST_MakePoint(36.8867, -1.2223), 4326), CURRENT_TIMESTAMP - INTERVAL '4 hours', 'Herd stallion'),
('ZEB-002', 10, 'Zara', 'female', '2019-07-28', 'healthy', ST_SetSRID(ST_MakePoint(36.8889, -1.2234), 4326), CURRENT_TIMESTAMP - INTERVAL '4 hours', 'Lead mare'),
-- Buffalo
('BUF-004', 4, 'Boss', 'male', '2013-11-10', 'healthy', ST_SetSRID(ST_MakePoint(36.8978, -1.2112), 4326), CURRENT_TIMESTAMP - INTERVAL '5 hours', 'Herd protector'),
('BUF-005', 4, 'Bella', 'female', '2016-04-22', 'healthy', ST_SetSRID(ST_MakePoint(36.8995, -1.2125), 4326), CURRENT_TIMESTAMP - INTERVAL '5 hours', 'Breeding female'),
-- Hippos
('HIP-004', 5, 'Henry', 'male', '2012-07-05', 'healthy', ST_SetSRID(ST_MakePoint(36.9089, -1.2001), 4326), CURRENT_TIMESTAMP - INTERVAL '1 hour', 'Dominant male');

-- ========================================
-- RANGERS
-- ========================================

INSERT INTO rangers (user_id, badge_number, assigned_area, current_location, availability_status, on_duty, last_location_update) VALUES
((SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'), 'RNG-001', 
    ST_SetSRID(ST_GeomFromText('POLYGON((36.80 -1.25, 36.85 -1.25, 36.85 -1.30, 36.80 -1.30, 36.80 -1.25))'), 4326),
    ST_SetSRID(ST_MakePoint(36.8250, -1.2750), 4326), 'available', true, CURRENT_TIMESTAMP),
((SELECT user_id FROM users WHERE email = 'ranger2@wmpps.org'), 'RNG-002', 
    ST_SetSRID(ST_GeomFromText('POLYGON((36.85 -1.25, 36.90 -1.25, 36.90 -1.30, 36.85 -1.30, 36.85 -1.25))'), 4326),
    ST_SetSRID(ST_MakePoint(36.8750, -1.2650), 4326), 'on_patrol', true, CURRENT_TIMESTAMP),
((SELECT user_id FROM users WHERE email = 'ranger3@wmpps.org'), 'RNG-003', 
    ST_SetSRID(ST_GeomFromText('POLYGON((36.80 -1.20, 36.85 -1.20, 36.85 -1.25, 36.80 -1.25, 36.80 -1.20))'), 4326),
    ST_SetSRID(ST_MakePoint(36.8200, -1.2250), 4326), 'available', true, CURRENT_TIMESTAMP);

-- ========================================
-- ALERTS
-- ========================================

INSERT INTO alerts (alert_type, priority, status, location, location_description, description, source_type, alert_metadata, created_at) VALUES
('poaching_activity', 'critical', 'new', ST_SetSRID(ST_MakePoint(36.8155, -1.3048), 4326), 'Near Rhino sanctuary', 
    'Gunshots heard. Immediate response required.', 'ranger_report', 
    '{"reporter": "Ranger John", "shots_fired": 3}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '15 minutes'),

('injured_animal', 'high', 'acknowledged', ST_SetSRID(ST_MakePoint(36.8198, -1.2888), 4326), 'Northern plains', 
    'Elephant with severe limp spotted.', 'camera_trap',
    '{"severity": "moderate", "requires_vet": true}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '5 hours'),

('suspicious_activity', 'high', 'investigating', ST_SetSRID(ST_MakePoint(36.8620, -1.2435), 4326), 'Eastern border', 
    'Multiple individuals spotted near fence.', 'camera_trap',
    '{"individuals": 4, "time": "night"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '2 hours'),

('boundary_breach', 'medium', 'investigating', ST_SetSRID(ST_MakePoint(36.9100, -1.2050), 4326), 'Southern fence section 7', 
    'Fence damage detected.', 'sensor',
    '{"fence_section": "S-07", "breach_type": "cut_wire"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '8 hours'),

('animal_distress', 'medium', 'new', ST_SetSRID(ST_MakePoint(36.8290, -1.2790), 4326), 'Western grasslands', 
    'Lion showing signs of illness.', 'ranger_report',
    '{"symptoms": "lethargy, coughing"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '12 hours'),

('unusual_behavior', 'low', 'resolved', ST_SetSRID(ST_MakePoint(36.8545, -1.2575), 4326), 'Cheetah territory', 
    'Cheetah with cubs moving unusual pattern.', 'camera_trap',
    '{"cubs": 4, "pattern": "erratic"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '18 hours'),

('maintenance_required', 'low', 'new', ST_SetSRID(ST_MakePoint(36.8450, -1.2700), 4326), 'Water point 12', 
    'Water pump malfunction.', 'sensor',
    '{"pump_id": "WP-12", "issue": "low_pressure"}'::jsonb, CURRENT_TIMESTAMP - INTERVAL '24 hours');

-- ========================================
-- INCIDENTS
-- ========================================

INSERT INTO incidents (incident_type, location, location_description, reported_by, reported_at, occurred_at, severity, status, title, description, suspects_count, weapons_found, arrests_made) VALUES
('poaching_attempt', ST_SetSRID(ST_MakePoint(36.8175, -1.3055), 4326), 'Rhino sanctuary north', 
    (SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'),
    CURRENT_TIMESTAMP - INTERVAL '3 days', CURRENT_TIMESTAMP - INTERVAL '3 days 2 hours', 'high', 'closed',
    'Attempted Rhino Poaching Thwarted', 
    'Rangers intercepted two suspects. Both arrested.',
    2, true, 2),

('illegal_logging', ST_SetSRID(ST_MakePoint(36.8950, -1.2150), 4326), 'Eastern forest',
    (SELECT user_id FROM users WHERE email = 'ranger2@wmpps.org'),
    CURRENT_TIMESTAMP - INTERVAL '7 days', CURRENT_TIMESTAMP - INTERVAL '7 days 5 hours', 'medium', 'closed',
    'Illegal Logging Discovered',
    'Multiple trees cut. Equipment confiscated.',
    3, false, 0),

('trespassing', ST_SetSRID(ST_MakePoint(36.8350, -1.2850), 4326), 'Central plains',
    (SELECT user_id FROM users WHERE email = 'ranger3@wmpps.org'),
    CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day 3 hours', 'low', 'investigating',
    'Unauthorized Tourists',
    'Group of 5 found in restricted area.',
    5, false, 0),

('snare_trap_found', ST_SetSRID(ST_MakePoint(36.8680, -1.2480), 4326), 'Wild dog territory',
    (SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'),
    CURRENT_TIMESTAMP - INTERVAL '10 hours', CURRENT_TIMESTAMP - INTERVAL '12 hours', 'high', 'investigating',
    'Wire Snare Traps Found',
    'Multiple wire snares. One wild dog freed.',
    0, false, 0);

-- ========================================
-- PATROL LOGS
-- ========================================

INSERT INTO patrol_logs (ranger_id, start_time, end_time, observations, notes) VALUES
((SELECT ranger_id FROM rangers WHERE badge_number = 'RNG-001'), 
    CURRENT_TIMESTAMP - INTERVAL '6 hours', CURRENT_TIMESTAMP - INTERVAL '2 hours',
    'Elephant herd spotted. Lion tracks heading east.',
    'No suspicious activity. Water levels good.'),

((SELECT ranger_id FROM rangers WHERE badge_number = 'RNG-002'), 
    CURRENT_TIMESTAMP - INTERVAL '5 hours', CURRENT_TIMESTAMP - INTERVAL '1 hour',
    'Giraffe herd in acacia grove. Fresh tire tracks near fence.',
    'Tire tracks recent. Reported to command.'),

((SELECT ranger_id FROM rangers WHERE badge_number = 'RNG-003'), 
    CURRENT_TIMESTAMP - INTERVAL '8 hours', CURRENT_TIMESTAMP - INTERVAL '4 hours',
    'Zebra migration observed. 200+ individuals.',
    'Migration pattern normal.');

-- ========================================
-- TASKS
-- ========================================

INSERT INTO tasks (title, description, assigned_to, assigned_by, priority, status, due_date, location) VALUES
('Investigate Suspicious Activity', 'Check area for poachers.',
    (SELECT user_id FROM users WHERE email = 'ranger2@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'admin@wmpps.org'),
    'critical', 'in_progress', CURRENT_TIMESTAMP + INTERVAL '4 hours',
    ST_SetSRID(ST_MakePoint(36.8620, -1.2435), 4326)),

('Monitor Injured Elephant', 'Daily check on elephant leg injury.',
    (SELECT user_id FROM users WHERE email = 'ranger1@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'admin@wmpps.org'),
    'high', 'in_progress', CURRENT_TIMESTAMP + INTERVAL '12 hours',
    ST_SetSRID(ST_MakePoint(36.8198, -1.2888), 4326)),

('Fence Repair Section S-07', 'Repair damaged fence wire.',
    (SELECT user_id FROM users WHERE email = 'ranger3@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'manager@wmpps.org'),
    'medium', 'pending', CURRENT_TIMESTAMP + INTERVAL '2 days',
    ST_SetSRID(ST_MakePoint(36.9100, -1.2050), 4326)),

('Camera Trap Maintenance', 'Replace batteries and check memory.',
    (SELECT user_id FROM users WHERE email = 'ranger2@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'manager@wmpps.org'),
    'medium', 'pending', CURRENT_TIMESTAMP + INTERVAL '3 days',
    ST_SetSRID(ST_MakePoint(36.8750, -1.2350), 4326)),

('Weekly Rhino Count', 'Complete weekly rhino count.',
    (SELECT user_id FROM users WHERE email = 'ranger3@wmpps.org'),
    (SELECT user_id FROM users WHERE email = 'admin@wmpps.org'),
    'high', 'completed', CURRENT_TIMESTAMP - INTERVAL '2 days',
    ST_SetSRID(ST_MakePoint(36.8156, -1.3045), 4326));

COMMIT;

-- Summary
SELECT 'Animals' as entity, COUNT(*) as count FROM animals
UNION ALL
SELECT 'Alerts', COUNT(*) FROM alerts
UNION ALL
SELECT 'Incidents', COUNT(*) FROM incidents
UNION ALL
SELECT 'Rangers', COUNT(*) FROM rangers
UNION ALL
SELECT 'Tasks', COUNT(*) FROM tasks
UNION ALL
SELECT 'Patrol Logs', COUNT(*) FROM patrol_logs;

SELECT 'Success: Mock data inserted!' as message;

