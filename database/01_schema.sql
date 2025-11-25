-- Wildlife Monitoring and Poaching Prevention System
-- Database Schema
-- PostgreSQL 14+ with PostGIS 3.2+

-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Drop tables if they exist (for development)
DROP TABLE IF EXISTS audit_logs CASCADE;
DROP TABLE IF EXISTS evidence CASCADE;
DROP TABLE IF EXISTS resolutions CASCADE;
DROP TABLE IF EXISTS incidents CASCADE;
DROP TABLE IF EXISTS notifications CASCADE;
DROP TABLE IF EXISTS alert_assignments CASCADE;
DROP TABLE IF EXISTS alerts CASCADE;
DROP TABLE IF EXISTS tasks CASCADE;
DROP TABLE IF EXISTS patrol_logs CASCADE;
DROP TABLE IF EXISTS rangers CASCADE;
DROP TABLE IF EXISTS boundary_violations CASCADE;
DROP TABLE IF EXISTS geofences CASCADE;
DROP TABLE IF EXISTS gps_locations CASCADE;
DROP TABLE IF EXISTS animals CASCADE;
DROP TABLE IF EXISTS species CASCADE;
DROP TABLE IF EXISTS sessions CASCADE;
DROP TABLE IF EXISTS role_permissions CASCADE;
DROP TABLE IF EXISTS permissions CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS roles CASCADE;

-- Roles table
CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Users table
CREATE TABLE users (
    user_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(200) NOT NULL,
    contact_number VARCHAR(20),
    role_id INTEGER NOT NULL REFERENCES roles(role_id),
    status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
    profile_image VARCHAR(500),
    preferences JSONB DEFAULT '{}',
    failed_login_attempts INTEGER DEFAULT 0,
    locked_until TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role_id ON users(role_id);

-- Species table
CREATE TABLE species (
    species_id SERIAL PRIMARY KEY,
    common_name VARCHAR(100) NOT NULL,
    scientific_name VARCHAR(200) UNIQUE NOT NULL,
    conservation_status VARCHAR(10) CHECK (conservation_status IN ('LC', 'NT', 'VU', 'EN', 'CR', 'EW', 'EX')),
    description TEXT,
    photo VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Animals table
CREATE TABLE animals (
    animal_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    species_id INTEGER NOT NULL REFERENCES species(species_id),
    name VARCHAR(100),
    tag_number VARCHAR(50) UNIQUE,
    age INTEGER,
    sex VARCHAR(10) CHECK (sex IN ('male', 'female', 'unknown')),
    collar_id VARCHAR(50) UNIQUE,
    weight DECIMAL(10, 2),
    health_status TEXT,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'deceased', 'relocated')),
    notes TEXT,
    photo VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_animals_species_id ON animals(species_id);
CREATE INDEX idx_animals_status ON animals(status);

-- GPS Locations table
CREATE TABLE gps_locations (
    location_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    animal_id VARCHAR(36) NOT NULL REFERENCES animals(animal_id) ON DELETE CASCADE,
    latitude DECIMAL(10, 8) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude DECIMAL(11, 8) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    altitude DECIMAL(10, 2),
    accuracy DECIMAL(10, 2),
    speed DECIMAL(10, 2),
    heading DECIMAL(5, 2),
    timestamp TIMESTAMP NOT NULL,
    location_geom GEOMETRY(Point, 4326),
    battery_level INTEGER CHECK (battery_level BETWEEN 0 AND 100),
    temperature DECIMAL(5, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_gps_locations_animal_id ON gps_locations(animal_id);
CREATE INDEX idx_gps_locations_timestamp ON gps_locations(timestamp DESC);
CREATE INDEX idx_gps_locations_geom ON gps_locations USING GIST (location_geom);

-- Geofences table
CREATE TABLE geofences (
    geofence_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    boundary GEOMETRY(Polygon, 4326) NOT NULL,
    fence_type VARCHAR(50) CHECK (fence_type IN ('reserve', 'danger', 'corridor', 'study')),
    area DECIMAL(15, 2),
    created_by VARCHAR(36) REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_geofences_boundary ON geofences USING GIST (boundary);

-- Alerts table
CREATE TABLE alerts (
    alert_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    alert_type VARCHAR(50) NOT NULL CHECK (alert_type IN ('gunshot', 'human_detection', 'geofence_breach', 'movement_anomaly', 'camera_failure')),
    priority VARCHAR(20) NOT NULL CHECK (priority IN ('critical', 'high', 'medium', 'low')),
    status VARCHAR(30) DEFAULT 'new' CHECK (status IN ('new', 'assigned', 'investigating', 'resolved', 'false_alarm', 'escalated')),
    location GEOMETRY(Point, 4326) NOT NULL,
    location_description VARCHAR(200),
    description TEXT,
    source_type VARCHAR(50) CHECK (source_type IN ('camera', 'acoustic', 'gps', 'manual')),
    source_id VARCHAR(36),
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    acknowledged_at TIMESTAMP,
    resolved_at TIMESTAMP,
    resolution_notes TEXT
);

CREATE INDEX idx_alerts_location ON alerts USING GIST (location);
CREATE INDEX idx_alerts_status ON alerts(status);
CREATE INDEX idx_alerts_created_at ON alerts(created_at DESC);

-- Rangers table
CREATE TABLE rangers (
    ranger_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    user_id VARCHAR(36) UNIQUE NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    badge_number VARCHAR(50) UNIQUE,
    assigned_area GEOMETRY(Polygon, 4326),
    current_location GEOMETRY(Point, 4326),
    availability_status VARCHAR(20) DEFAULT 'off_duty' CHECK (availability_status IN ('available', 'on_patrol', 'responding', 'off_duty')),
    on_duty BOOLEAN DEFAULT FALSE,
    last_location_update TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_rangers_user_id ON rangers(user_id);
CREATE INDEX idx_rangers_current_location ON rangers USING GIST (current_location);

-- Alert Assignments table
CREATE TABLE alert_assignments (
    assignment_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    alert_id VARCHAR(36) NOT NULL REFERENCES alerts(alert_id) ON DELETE CASCADE,
    ranger_id VARCHAR(36) NOT NULL REFERENCES users(user_id),
    assigned_by VARCHAR(36) NOT NULL REFERENCES users(user_id),
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    accepted_at TIMESTAMP,
    declined_at TIMESTAMP,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'declined', 'cancelled')),
    decline_reason TEXT
);

CREATE INDEX idx_alert_assignments_alert_id ON alert_assignments(alert_id);
CREATE INDEX idx_alert_assignments_ranger_id ON alert_assignments(ranger_id);

-- Incidents table
CREATE TABLE incidents (
    incident_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    incident_type VARCHAR(50) NOT NULL CHECK (incident_type IN ('poaching', 'intrusion_attempt', 'animal_injury', 'property_damage', 'other')),
    location GEOMETRY(Point, 4326) NOT NULL,
    location_description VARCHAR(200),
    reported_by VARCHAR(36) NOT NULL REFERENCES users(user_id),
    reported_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    occurred_at TIMESTAMP,
    severity VARCHAR(20) CHECK (severity IN ('critical', 'high', 'medium', 'low')),
    status VARCHAR(30) DEFAULT 'reported' CHECK (status IN ('reported', 'investigating', 'resolved', 'closed')),
    title VARCHAR(200),
    description TEXT,
    related_alert_id VARCHAR(36) REFERENCES alerts(alert_id),
    suspects_count INTEGER DEFAULT 0,
    weapons_found BOOLEAN DEFAULT FALSE,
    arrests_made INTEGER DEFAULT 0,
    resolution_summary TEXT,
    closed_at TIMESTAMP
);

CREATE INDEX idx_incidents_location ON incidents USING GIST (location);
CREATE INDEX idx_incidents_reported_at ON incidents(reported_at DESC);

-- Patrol Logs table
CREATE TABLE patrol_logs (
    log_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    ranger_id VARCHAR(36) NOT NULL REFERENCES rangers(ranger_id),
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    observations TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_patrol_logs_ranger_id ON patrol_logs(ranger_id);

-- Tasks table
CREATE TABLE tasks (
    task_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    assigned_to VARCHAR(36) REFERENCES users(user_id),
    assigned_by VARCHAR(36) REFERENCES users(user_id),
    priority VARCHAR(20) CHECK (priority IN ('critical', 'high', 'medium', 'low')),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'cancelled')),
    due_date TIMESTAMP,
    location GEOMETRY(Point, 4326),
    completed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_tasks_assigned_to ON tasks(assigned_to);
CREATE INDEX idx_tasks_status ON tasks(status);

-- Audit Logs table
CREATE TABLE audit_logs (
    log_id VARCHAR(36) PRIMARY KEY DEFAULT uuid_generate_v4()::TEXT,
    user_id VARCHAR(36) REFERENCES users(user_id) ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    resource VARCHAR(100),
    resource_id VARCHAR(100),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address INET,
    user_agent TEXT,
    changes JSONB,
    result VARCHAR(20) CHECK (result IN ('success', 'failure'))
);

CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_timestamp ON audit_logs(timestamp DESC);

