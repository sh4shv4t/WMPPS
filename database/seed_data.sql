-- Seed Data for Wildlife Monitoring and Poaching Prevention System

-- Insert Roles
INSERT INTO roles (role_name, description) VALUES
    ('admin', 'System administrator with full access'),
    ('manager', 'Conservation manager with strategic access'),
    ('ranger', 'Field ranger with operational access'),
    ('analyst', 'Wildlife analyst with read and reporting access'),
    ('viewer', 'View-only access for stakeholders');

-- Insert Sample Users (password: "password123" for all)
-- Note: In production, use bcrypt to hash passwords
INSERT INTO users (email, password_hash, full_name, contact_number, role_id) VALUES
    ('admin@wmpps.org', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYIvApOyIe2', 'System Administrator', '+254700000001', 1),
    ('manager@wmpps.org', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYIvApOyIe2', 'John Manager', '+254700000002', 2),
    ('ranger1@wmpps.org', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYIvApOyIe2', 'Jane Ranger', '+254700000003', 3),
    ('ranger2@wmpps.org', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYIvApOyIe2', 'Mike Ranger', '+254700000004', 3),
    ('analyst@wmpps.org', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYIvApOyIe2', 'Sarah Analyst', '+254700000005', 4);

-- Insert Species
INSERT INTO species (common_name, scientific_name, conservation_status, description) VALUES
    ('African Elephant', 'Loxodonta africana', 'EN', 'Large herbivorous mammal found in African savanna'),
    ('Black Rhinoceros', 'Diceros bicornis', 'CR', 'Critically endangered rhinoceros species'),
    ('Lion', 'Panthera leo', 'VU', 'Large carnivorous cat, social predator'),
    ('Leopard', 'Panthera pardus', 'VU', 'Solitary large cat with spotted coat'),
    ('African Buffalo', 'Syncerus caffer', 'NT', 'Large bovine found in African savannas'),
    ('Giraffe', 'Giraffa camelopardalis', 'VU', 'Tallest living terrestrial animal'),
    ('Cheetah', 'Acinonyx jubatus', 'VU', 'Fastest land animal'),
    ('Zebra', 'Equus quagga', 'NT', 'African equid with distinctive black and white stripes');

-- Insert Sample Animals
INSERT INTO animals (species_id, name, tag_number, age, sex, collar_id, status) VALUES
    (1, 'Jumbo', 'E-001', 15, 'male', 'COL-E-001', 'active'),
    (1, 'Dumbo', 'E-002', 12, 'female', 'COL-E-002', 'active'),
    (2, 'Thunder', 'R-001', 8, 'male', 'COL-R-001', 'active'),
    (3, 'Simba', 'L-001', 6, 'male', 'COL-L-001', 'active'),
    (3, 'Nala', 'L-002', 5, 'female', 'COL-L-002', 'active'),
    (4, 'Spotty', 'LP-001', 4, 'male', 'COL-LP-001', 'active'),
    (6, 'Geoffrey', 'G-001', 10, 'male', 'COL-G-001', 'active'),
    (7, 'Flash', 'C-001', 3, 'female', 'COL-C-001', 'active');

-- Insert Sample Rangers
INSERT INTO rangers (user_id, badge_number, availability_status, on_duty)
SELECT user_id, CONCAT('RNG-', LPAD((ROW_NUMBER() OVER ())::TEXT, 3, '0')), 'available', true
FROM users WHERE role_id = 3;

-- Insert Sample Geofence (Reserve boundary)
INSERT INTO geofences (name, description, boundary, fence_type, is_active) VALUES
    ('Main Reserve', 'Primary conservation area', 
     ST_GeomFromText('POLYGON((36.5 -1.5, 37.0 -1.5, 37.0 -1.0, 36.5 -1.0, 36.5 -1.5))', 4326),
     'reserve', true);

-- Insert Sample GPS Locations
INSERT INTO gps_locations (animal_id, latitude, longitude, timestamp, battery_level)
SELECT 
    animal_id,
    -1.2345 + (RANDOM() * 0.1),
    36.7890 + (RANDOM() * 0.1),
    CURRENT_TIMESTAMP - (INTERVAL '1 hour' * (RANDOM() * 24)),
    75 + (RANDOM() * 20)::INTEGER
FROM animals
WHERE status = 'active'
LIMIT 20;

-- Insert Sample Alerts
INSERT INTO alerts (alert_type, priority, status, location, location_description, description, source_type) VALUES
    ('human_detection', 'high', 'new', ST_GeomFromText('POINT(36.7890 -1.2345)', 4326), 'Northern Boundary', 'Human detected by Camera Trap 42', 'camera'),
    ('geofence_breach', 'medium', 'investigating', ST_GeomFromText('POINT(36.7920 -1.2380)', 4326), 'East Sector', 'Elephant E-001 crossed reserve boundary', 'gps'),
    ('movement_anomaly', 'low', 'resolved', ST_GeomFromText('POINT(36.7850 -1.2300)', 4326), 'Central Zone', 'Lion L-001 stationary for 8 hours', 'gps');

-- Insert Sample Incident
INSERT INTO incidents (incident_type, title, location, location_description, description, reported_by, severity, status)
SELECT 
    'intrusion_attempt',
    'Suspicious activity reported',
    ST_GeomFromText('POINT(36.7900 -1.2350)', 4326),
    'Northern Section',
    'Rangers discovered evidence of camp and snare traps',
    user_id,
    'high',
    'investigating'
FROM users WHERE role_id = 3 LIMIT 1;

-- Update location_geom for GPS locations
UPDATE gps_locations 
SET location_geom = ST_SetSRID(ST_MakePoint(longitude, latitude), 4326)
WHERE location_geom IS NULL;

COMMIT;

