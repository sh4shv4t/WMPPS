# Database Design Document
## Wildlife Monitoring and Poaching Prevention System (WMPPS)

**Version**: 1.0  
**Date**: October 7, 2025  
**Database**: PostgreSQL 14+ with PostGIS 3.2+  

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Database Architecture](#2-database-architecture)
3. [Entity Relationship Diagram](#3-entity-relationship-diagram)
4. [Table Schemas](#4-table-schemas)
5. [Indexes and Constraints](#5-indexes-and-constraints)
6. [Stored Procedures and Functions](#6-stored-procedures-and-functions)
7. [Data Types and Conventions](#7-data-types-and-conventions)
8. [Backup and Recovery](#8-backup-and-recovery)

---

## 1. Introduction

### 1.1 Purpose

This document describes the database design for the Wildlife Monitoring and Poaching Prevention System. It includes table schemas, relationships, indexes, and optimization strategies.

### 1.2 Database Technology

**PostgreSQL 14+** chosen for:
- ACID compliance
- PostGIS extension for spatial data
- JSON/JSONB support
- Full-text search
- Excellent performance
- Open source

**PostGIS Extension** for:
- Spatial data types (Point, LineString, Polygon)
- Spatial indexes (GIST)
- Geospatial functions (distance, contains, etc.)

---

## 2. Database Architecture

### 2.1 Database Structure

```
wmpps_db
├── Public Schema
│   ├── User Management Tables
│   ├── Wildlife Tracking Tables
│   ├── Alert Management Tables
│   ├── Ranger Management Tables
│   ├── Camera Trap Tables
│   ├── Incident Management Tables
│   └── System Tables
├── Audit Schema
│   └── Audit Log Tables
└── PostGIS Extensions
```

### 2.2 Connection Configuration

```python
# Database URL format
DATABASE_URL = "postgresql://username:password@host:port/database"

# Connection Pool Settings
SQLALCHEMY_ENGINE_OPTIONS = {
    'pool_size': 10,
    'pool_recycle': 3600,
    'pool_pre_ping': True,
    'max_overflow': 20
}
```

---

## 3. Entity Relationship Diagram

```
┌──────────┐         ┌──────────┐         ┌──────────┐
│   User   │─────────│   Role   │─────────│Permission│
└────┬─────┘         └──────────┘         └──────────┘
     │
     │ 1:1
     │
┌────▼─────┐
│  Ranger  │
└────┬─────┘
     │
     │ 1:N
     │
┌────▼──────────┐       ┌─────────────┐
│PatrolLog      │───────│PatrolRoute  │
└───────────────┘       └─────────────┘

┌──────────┐         ┌──────────┐         ┌────────────┐
│ Species  │─────────│  Animal  │─────────│GPSLocation │
└──────────┘         └────┬─────┘         └────────────┘
                          │
                          │ M:N
                          │
                     ┌────▼─────┐
                     │ Geofence │
                     └──────────┘

┌──────────┐         ┌──────────┐         ┌──────────┐
│  Alert   │─────────│AlertAssgn│─────────│  Ranger  │
└────┬─────┘         └──────────┘         └──────────┘
     │
     │ 1:1
     │
┌────▼─────┐         ┌──────────┐
│ Incident │─────────│ Evidence │
└──────────┘         └──────────┘

┌────────────┐       ┌────────────┐       ┌────────────┐
│ CameraTrap │───────│CameraImage │───────│ Detection  │
└────────────┘       └────────────┘       └────────────┘
```

---

## 4. Table Schemas

### 4.1 User Management Tables

#### 4.1.1 users

```sql
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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

-- Indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role_id ON users(role_id);
CREATE INDEX idx_users_status ON users(status);

-- Comments
COMMENT ON TABLE users IS 'System users including rangers, analysts, and administrators';
COMMENT ON COLUMN users.password_hash IS 'Bcrypt hashed password (cost factor 12)';
COMMENT ON COLUMN users.preferences IS 'User preferences stored as JSON';
```

#### 4.1.2 roles

```sql
CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Initial roles
INSERT INTO roles (role_name, description) VALUES
    ('admin', 'System administrator with full access'),
    ('manager', 'Conservation manager with strategic access'),
    ('ranger', 'Field ranger with operational access'),
    ('analyst', 'Wildlife analyst with read and reporting access'),
    ('viewer', 'View-only access for stakeholders');
```

#### 4.1.3 permissions

```sql
CREATE TABLE permissions (
    permission_id SERIAL PRIMARY KEY,
    permission_name VARCHAR(100) UNIQUE NOT NULL,
    resource VARCHAR(50) NOT NULL,
    action VARCHAR(20) NOT NULL CHECK (action IN ('create', 'read', 'update', 'delete', 'execute')),
    description TEXT
);

CREATE TABLE role_permissions (
    role_id INTEGER REFERENCES roles(role_id) ON DELETE CASCADE,
    permission_id INTEGER REFERENCES permissions(permission_id) ON DELETE CASCADE,
    granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    granted_by UUID REFERENCES users(user_id),
    PRIMARY KEY (role_id, permission_id)
);
```

#### 4.1.4 sessions

```sql
CREATE TABLE sessions (
    session_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    token VARCHAR(500) UNIQUE NOT NULL,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NOT NULL,
    last_activity TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_sessions_user_id ON sessions(user_id);
CREATE INDEX idx_sessions_token ON sessions(token);
CREATE INDEX idx_sessions_expires_at ON sessions(expires_at);
```

### 4.2 Wildlife Tracking Tables

#### 4.2.1 species

```sql
CREATE TABLE species (
    species_id SERIAL PRIMARY KEY,
    common_name VARCHAR(100) NOT NULL,
    scientific_name VARCHAR(200) UNIQUE NOT NULL,
    conservation_status VARCHAR(10) CHECK (conservation_status IN ('LC', 'NT', 'VU', 'EN', 'CR', 'EW', 'EX')),
    description TEXT,
    average_lifespan INTEGER,
    average_weight DECIMAL(10, 2),
    habitat VARCHAR(200),
    photo VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sample data
INSERT INTO species (common_name, scientific_name, conservation_status) VALUES
    ('African Elephant', 'Loxodonta africana', 'EN'),
    ('Black Rhinoceros', 'Diceros bicornis', 'CR'),
    ('Lion', 'Panthera leo', 'VU'),
    ('Leopard', 'Panthera pardus', 'VU'),
    ('Giraffe', 'Giraffa camelopardalis', 'VU');
```

#### 4.2.2 animals

```sql
CREATE TABLE animals (
    animal_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
CREATE INDEX idx_animals_collar_id ON animals(collar_id);
CREATE INDEX idx_animals_status ON animals(status);
```

#### 4.2.3 gps_locations

```sql
CREATE TABLE gps_locations (
    location_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    animal_id UUID NOT NULL REFERENCES animals(animal_id) ON DELETE CASCADE,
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

-- Spatial index (critical for performance)
CREATE INDEX idx_gps_locations_geom ON gps_locations USING GIST (location_geom);

-- Regular indexes
CREATE INDEX idx_gps_locations_animal_id ON gps_locations(animal_id);
CREATE INDEX idx_gps_locations_timestamp ON gps_locations(timestamp DESC);
CREATE INDEX idx_gps_locations_animal_timestamp ON gps_locations(animal_id, timestamp DESC);

-- Trigger to automatically populate location_geom
CREATE OR REPLACE FUNCTION update_location_geom()
RETURNS TRIGGER AS $$
BEGIN
    NEW.location_geom = ST_SetSRID(ST_MakePoint(NEW.longitude, NEW.latitude), 4326);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_location_geom
BEFORE INSERT OR UPDATE ON gps_locations
FOR EACH ROW
EXECUTE FUNCTION update_location_geom();
```

#### 4.2.4 gps_collars

```sql
CREATE TABLE gps_collars (
    collar_id VARCHAR(50) PRIMARY KEY,
    model VARCHAR(100),
    manufacturer VARCHAR(100),
    serial_number VARCHAR(100) UNIQUE,
    battery_capacity INTEGER,
    current_battery INTEGER,
    transmission_frequency INTEGER,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'maintenance', 'lost')),
    deployment_date DATE,
    last_communication TIMESTAMP,
    firmware_version VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_gps_collars_status ON gps_collars(status);
```

#### 4.2.5 geofences

```sql
CREATE TABLE geofences (
    geofence_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(200) NOT NULL,
    description TEXT,
    boundary GEOMETRY(Polygon, 4326) NOT NULL,
    fence_type VARCHAR(50) CHECK (fence_type IN ('reserve', 'danger', 'corridor', 'study')),
    area DECIMAL(15, 2),
    perimeter DECIMAL(15, 2),
    created_by UUID REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_geofences_boundary ON geofences USING GIST (boundary);
CREATE INDEX idx_geofences_type ON geofences(fence_type);
CREATE INDEX idx_geofences_active ON geofences(is_active);
```

#### 4.2.6 boundary_violations

```sql
CREATE TABLE boundary_violations (
    violation_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    animal_id UUID NOT NULL REFERENCES animals(animal_id),
    geofence_id UUID NOT NULL REFERENCES geofences(geofence_id),
    location GEOMETRY(Point, 4326) NOT NULL,
    timestamp TIMESTAMP NOT NULL,
    alert_generated BOOLEAN DEFAULT FALSE,
    alert_id UUID REFERENCES alerts(alert_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_boundary_violations_animal ON boundary_violations(animal_id);
CREATE INDEX idx_boundary_violations_geofence ON boundary_violations(geofence_id);
CREATE INDEX idx_boundary_violations_timestamp ON boundary_violations(timestamp DESC);
```

### 4.3 Alert Management Tables

#### 4.3.1 alerts

```sql
CREATE TABLE alerts (
    alert_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    alert_type VARCHAR(50) NOT NULL CHECK (alert_type IN 
        ('gunshot', 'human_detection', 'geofence_breach', 'movement_anomaly', 'camera_failure')),
    priority VARCHAR(20) NOT NULL CHECK (priority IN ('critical', 'high', 'medium', 'low')),
    status VARCHAR(30) DEFAULT 'new' CHECK (status IN 
        ('new', 'assigned', 'investigating', 'resolved', 'false_alarm', 'escalated')),
    location GEOMETRY(Point, 4326) NOT NULL,
    location_description VARCHAR(200),
    description TEXT,
    source_type VARCHAR(50) CHECK (source_type IN ('camera', 'acoustic', 'gps', 'manual')),
    source_id UUID,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    acknowledged_at TIMESTAMP,
    resolved_at TIMESTAMP,
    resolution_notes TEXT
);

CREATE INDEX idx_alerts_location ON alerts USING GIST (location);
CREATE INDEX idx_alerts_status_priority ON alerts(status, priority, created_at DESC);
CREATE INDEX idx_alerts_type ON alerts(alert_type);
CREATE INDEX idx_alerts_created_at ON alerts(created_at DESC);
```

#### 4.3.2 alert_assignments

```sql
CREATE TABLE alert_assignments (
    assignment_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    alert_id UUID NOT NULL REFERENCES alerts(alert_id) ON DELETE CASCADE,
    ranger_id UUID NOT NULL REFERENCES users(user_id),
    assigned_by UUID NOT NULL REFERENCES users(user_id),
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    accepted_at TIMESTAMP,
    declined_at TIMESTAMP,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'declined', 'cancelled')),
    decline_reason TEXT
);

CREATE INDEX idx_alert_assignments_alert ON alert_assignments(alert_id);
CREATE INDEX idx_alert_assignments_ranger ON alert_assignments(ranger_id);
CREATE INDEX idx_alert_assignments_status ON alert_assignments(status);
```

#### 4.3.3 notifications

```sql
CREATE TABLE notifications (
    notification_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    alert_id UUID REFERENCES alerts(alert_id) ON DELETE SET NULL,
    channel VARCHAR(20) CHECK (channel IN ('sms', 'email', 'push', 'in_app')),
    recipient VARCHAR(200),
    message TEXT NOT NULL,
    sent_at TIMESTAMP,
    delivered_at TIMESTAMP,
    read_at TIMESTAMP,
    delivery_status VARCHAR(20) DEFAULT 'pending' CHECK (delivery_status IN 
        ('pending', 'sent', 'delivered', 'failed', 'read')),
    error_message TEXT
);

CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_alert ON notifications(alert_id);
CREATE INDEX idx_notifications_status ON notifications(delivery_status);
CREATE INDEX idx_notifications_sent_at ON notifications(sent_at DESC);
```

### 4.4 Ranger Management Tables

#### 4.4.1 rangers

```sql
CREATE TABLE rangers (
    ranger_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    badge_number VARCHAR(50) UNIQUE,
    assigned_area GEOMETRY(Polygon, 4326),
    current_location GEOMETRY(Point, 4326),
    availability_status VARCHAR(20) DEFAULT 'off_duty' CHECK (availability_status IN 
        ('available', 'on_patrol', 'responding', 'off_duty')),
    on_duty BOOLEAN DEFAULT FALSE,
    last_location_update TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_rangers_user ON rangers(user_id);
CREATE INDEX idx_rangers_current_location ON rangers USING GIST (current_location);
CREATE INDEX idx_rangers_availability ON rangers(availability_status);
```

#### 4.4.2 patrol_routes

```sql
CREATE TABLE patrol_routes (
    route_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(200) NOT NULL,
    description TEXT,
    waypoints GEOMETRY(LineString, 4326) NOT NULL,
    estimated_duration INTEGER,
    distance DECIMAL(10, 2),
    created_by UUID REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_patrol_routes_waypoints ON patrol_routes USING GIST (waypoints);
CREATE INDEX idx_patrol_routes_active ON patrol_routes(is_active);
```

#### 4.4.3 patrol_logs

```sql
CREATE TABLE patrol_logs (
    log_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ranger_id UUID NOT NULL REFERENCES rangers(ranger_id),
    route_id UUID REFERENCES patrol_routes(route_id),
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    observations TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE patrol_log_locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    log_id UUID NOT NULL REFERENCES patrol_logs(log_id) ON DELETE CASCADE,
    location GEOMETRY(Point, 4326) NOT NULL,
    timestamp TIMESTAMP NOT NULL,
    notes TEXT
);

CREATE TABLE patrol_log_photos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    log_id UUID NOT NULL REFERENCES patrol_logs(log_id) ON DELETE CASCADE,
    file_path VARCHAR(500) NOT NULL,
    location GEOMETRY(Point, 4326),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    description TEXT
);

CREATE INDEX idx_patrol_logs_ranger ON patrol_logs(ranger_id);
CREATE INDEX idx_patrol_logs_start_time ON patrol_logs(start_time DESC);
```

#### 4.4.4 tasks

```sql
CREATE TABLE tasks (
    task_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(200) NOT NULL,
    description TEXT,
    assigned_to UUID REFERENCES users(user_id),
    assigned_by UUID REFERENCES users(user_id),
    priority VARCHAR(20) CHECK (priority IN ('critical', 'high', 'medium', 'low')),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'cancelled')),
    due_date TIMESTAMP,
    location GEOMETRY(Point, 4326),
    completed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_tasks_assigned_to ON tasks(assigned_to);
CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_tasks_due_date ON tasks(due_date);
```

### 4.5 Incident Management Tables

#### 4.5.1 incidents

```sql
CREATE TABLE incidents (
    incident_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    incident_type VARCHAR(50) NOT NULL CHECK (incident_type IN 
        ('poaching', 'intrusion_attempt', 'animal_injury', 'property_damage', 'other')),
    location GEOMETRY(Point, 4326) NOT NULL,
    location_description VARCHAR(200),
    reported_by UUID NOT NULL REFERENCES users(user_id),
    reported_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    occurred_at TIMESTAMP,
    severity VARCHAR(20) CHECK (severity IN ('critical', 'high', 'medium', 'low')),
    status VARCHAR(30) DEFAULT 'reported' CHECK (status IN 
        ('reported', 'investigating', 'resolved', 'closed')),
    title VARCHAR(200),
    description TEXT,
    related_alert_id UUID REFERENCES alerts(alert_id),
    animals_involved UUID[],
    suspects_count INTEGER DEFAULT 0,
    weapons_found BOOLEAN DEFAULT FALSE,
    arrests_made INTEGER DEFAULT 0,
    resolution_summary TEXT,
    closed_at TIMESTAMP
);

CREATE INDEX idx_incidents_location ON incidents USING GIST (location);
CREATE INDEX idx_incidents_type ON incidents(incident_type);
CREATE INDEX idx_incidents_status ON incidents(status);
CREATE INDEX idx_incidents_occurred_at ON incidents(occurred_at DESC);
```

#### 4.5.2 evidence

```sql
CREATE TABLE evidence (
    evidence_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    incident_id UUID NOT NULL REFERENCES incidents(incident_id) ON DELETE CASCADE,
    evidence_type VARCHAR(50) CHECK (evidence_type IN 
        ('photo', 'video', 'audio', 'document', 'physical')),
    file_path VARCHAR(500),
    file_name VARCHAR(255),
    file_size BIGINT,
    mime_type VARCHAR(100),
    description TEXT,
    location GEOMETRY(Point, 4326),
    collected_by UUID REFERENCES users(user_id),
    collected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    chain_of_custody JSONB DEFAULT '[]'
);

CREATE INDEX idx_evidence_incident ON evidence(incident_id);
CREATE INDEX idx_evidence_type ON evidence(evidence_type);
```

#### 4.5.3 resolutions

```sql
CREATE TABLE resolutions (
    resolution_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    alert_id UUID REFERENCES alerts(alert_id),
    incident_id UUID REFERENCES incidents(incident_id),
    resolution_type VARCHAR(50) CHECK (resolution_type IN 
        ('threat_neutralized', 'false_alarm', 'animal_recovered', 'suspect_apprehended', 'ongoing_investigation')),
    summary TEXT NOT NULL,
    actions_taken TEXT,
    outcome TEXT,
    resolved_by UUID REFERENCES users(user_id),
    resolved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_resolutions_alert ON resolutions(alert_id);
CREATE INDEX idx_resolutions_incident ON resolutions(incident_id);
```

### 4.6 Camera Trap Tables

#### 4.6.1 camera_traps

```sql
CREATE TABLE camera_traps (
    camera_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    camera_name VARCHAR(100),
    camera_model VARCHAR(100),
    serial_number VARCHAR(100) UNIQUE,
    location GEOMETRY(Point, 4326) NOT NULL,
    location_description VARCHAR(200),
    installation_date DATE,
    battery_level INTEGER CHECK (battery_level BETWEEN 0 AND 100),
    storage_capacity BIGINT,
    storage_used BIGINT DEFAULT 0,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN 
        ('active', 'inactive', 'maintenance', 'lost', 'damaged')),
    last_communication TIMESTAMP,
    firmware_version VARCHAR(50),
    configuration JSONB DEFAULT '{}',
    installed_by UUID REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_camera_traps_location ON camera_traps USING GIST (location);
CREATE INDEX idx_camera_traps_status ON camera_traps(status);
```

#### 4.6.2 camera_images

```sql
CREATE TABLE camera_images (
    image_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    camera_id UUID NOT NULL REFERENCES camera_traps(camera_id) ON DELETE CASCADE,
    file_path VARCHAR(500) NOT NULL,
    thumbnail_path VARCHAR(500),
    file_size BIGINT,
    resolution VARCHAR(20),
    captured_at TIMESTAMP NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed BOOLEAN DEFAULT FALSE,
    processing_status VARCHAR(20) DEFAULT 'pending' CHECK (processing_status IN 
        ('pending', 'processing', 'completed', 'failed')),
    metadata JSONB DEFAULT '{}',
    temperature DECIMAL(5, 2),
    humidity DECIMAL(5, 2)
);

CREATE INDEX idx_camera_images_camera ON camera_images(camera_id);
CREATE INDEX idx_camera_images_captured_at ON camera_images(captured_at DESC);
CREATE INDEX idx_camera_images_processing_status ON camera_images(processing_status);
```

#### 4.6.3 detections

```sql
CREATE TABLE detections (
    detection_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    image_id UUID NOT NULL REFERENCES camera_images(image_id) ON DELETE CASCADE,
    detection_type VARCHAR(50) CHECK (detection_type IN 
        ('animal', 'human', 'vehicle', 'weapon', 'unknown')),
    species_id INTEGER REFERENCES species(species_id),
    confidence DECIMAL(5, 4) CHECK (confidence BETWEEN 0 AND 1),
    bounding_box JSONB,
    object_count INTEGER DEFAULT 1,
    classification_model VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verified BOOLEAN DEFAULT FALSE,
    verified_by UUID REFERENCES users(user_id),
    corrected_species_id INTEGER REFERENCES species(species_id)
);

CREATE INDEX idx_detections_image ON detections(image_id);
CREATE INDEX idx_detections_type ON detections(detection_type);
CREATE INDEX idx_detections_species ON detections(species_id);
CREATE INDEX idx_detections_verified ON detections(verified);
```

### 4.7 System Tables

#### 4.7.1 system_config

```sql
CREATE TABLE system_config (
    config_key VARCHAR(100) PRIMARY KEY,
    config_value TEXT NOT NULL,
    data_type VARCHAR(20) CHECK (data_type IN ('string', 'integer', 'boolean', 'json')),
    description TEXT,
    updated_by UUID REFERENCES users(user_id),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

#### 4.7.2 audit_logs

```sql
CREATE TABLE audit_logs (
    log_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    resource VARCHAR(100),
    resource_id VARCHAR(100),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address INET,
    user_agent TEXT,
    changes JSONB,
    result VARCHAR(20) CHECK (result IN ('success', 'failure'))
);

CREATE INDEX idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_timestamp ON audit_logs(timestamp DESC);
CREATE INDEX idx_audit_logs_resource ON audit_logs(resource, resource_id);

-- Partition by month for better performance
CREATE TABLE audit_logs_2025_10 PARTITION OF audit_logs
    FOR VALUES FROM ('2025-10-01') TO ('2025-11-01');
```

---

## 5. Indexes and Constraints

### 5.1 Spatial Indexes

```sql
-- Critical for geospatial queries
CREATE INDEX idx_gps_locations_geom ON gps_locations USING GIST (location_geom);
CREATE INDEX idx_geofences_boundary ON geofences USING GIST (boundary);
CREATE INDEX idx_alerts_location ON alerts USING GIST (location);
CREATE INDEX idx_rangers_current_location ON rangers USING GIST (current_location);
CREATE INDEX idx_camera_traps_location ON camera_traps USING GIST (location);
```

### 5.2 Composite Indexes

```sql
-- For common query patterns
CREATE INDEX idx_gps_locations_animal_timestamp ON gps_locations(animal_id, timestamp DESC);
CREATE INDEX idx_alerts_status_priority_time ON alerts(status, priority, created_at DESC);
CREATE INDEX idx_notifications_user_status ON notifications(user_id, delivery_status);
```

### 5.3 Partial Indexes

```sql
-- For active records only
CREATE INDEX idx_active_animals ON animals(animal_id) WHERE status = 'active';
CREATE INDEX idx_active_alerts ON alerts(alert_id) WHERE status IN ('new', 'assigned', 'investigating');
CREATE INDEX idx_on_duty_rangers ON rangers(ranger_id) WHERE on_duty = TRUE;
```

### 5.4 Foreign Key Constraints

All foreign keys have been defined with appropriate `ON DELETE` actions:
- `CASCADE`: Delete child records when parent is deleted
- `SET NULL`: Set foreign key to NULL when parent is deleted
- `RESTRICT`: Prevent deletion if child records exist (default)

---

## 6. Stored Procedures and Functions

### 6.1 Distance Calculation Function

```sql
CREATE OR REPLACE FUNCTION calculate_distance_km(
    lat1 DECIMAL, lon1 DECIMAL,
    lat2 DECIMAL, lon2 DECIMAL
) RETURNS DECIMAL AS $$
BEGIN
    RETURN ST_Distance(
        ST_SetSRID(ST_MakePoint(lon1, lat1), 4326)::geography,
        ST_SetSRID(ST_MakePoint(lon2, lat2), 4326)::geography
    ) / 1000;
END;
$$ LANGUAGE plpgsql IMMUTABLE;
```

### 6.2 Find Nearest Rangers Function

```sql
CREATE OR REPLACE FUNCTION find_nearest_rangers(
    alert_location GEOMETRY,
    max_distance_km DECIMAL DEFAULT 10,
    limit_count INTEGER DEFAULT 5
) RETURNS TABLE (
    ranger_id UUID,
    user_id UUID,
    full_name VARCHAR,
    distance_km DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        r.ranger_id,
        r.user_id,
        u.full_name,
        ROUND((ST_Distance(
            r.current_location::geography,
            alert_location::geography
        ) / 1000)::NUMERIC, 2) AS distance_km
    FROM rangers r
    JOIN users u ON r.user_id = u.user_id
    WHERE r.on_duty = TRUE
        AND r.availability_status IN ('available', 'on_patrol')
        AND r.current_location IS NOT NULL
        AND ST_DWithin(
            r.current_location::geography,
            alert_location::geography,
            max_distance_km * 1000
        )
    ORDER BY r.current_location <-> alert_location
    LIMIT limit_count;
END;
$$ LANGUAGE plpgsql;
```

### 6.3 Check Geofence Violations Function

```sql
CREATE OR REPLACE FUNCTION check_geofence_violations(
    p_animal_id UUID,
    p_location GEOMETRY
) RETURNS TABLE (
    geofence_id UUID,
    geofence_name VARCHAR,
    fence_type VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        g.geofence_id,
        g.name,
        g.fence_type
    FROM geofences g
    LEFT JOIN animal_geofences ag ON g.geofence_id = ag.geofence_id 
        AND ag.animal_id = p_animal_id
    WHERE g.is_active = TRUE
        AND g.fence_type IN ('reserve', 'danger')
        AND NOT ST_Contains(g.boundary, p_location)
        AND ag.animal_id IS NOT NULL; -- Only check assigned geofences
END;
$$ LANGUAGE plpgsql;
```

### 6.4 Update Timestamps Trigger

```sql
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply to relevant tables
CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_animals_updated_at
    BEFORE UPDATE ON animals
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
```

---

## 7. Data Types and Conventions

### 7.1 Naming Conventions

**Tables**: 
- Lowercase with underscores
- Plural nouns (e.g., `users`, `animals`, `alerts`)

**Columns**:
- Lowercase with underscores
- Descriptive names (e.g., `created_at`, `full_name`)

**Primary Keys**:
- UUID for distributed systems
- Format: `{table_name}_id` (e.g., `user_id`, `alert_id`)

**Foreign Keys**:
- Same name as referenced primary key

**Indexes**:
- Format: `idx_{table}_{column(s)}` (e.g., `idx_users_email`)

### 7.2 Spatial Reference System

- **SRID 4326**: WGS 84 (GPS coordinate system)
- Latitude: -90 to 90
- Longitude: -180 to 180

### 7.3 JSON/JSONB Usage

Used for flexible, schema-less data:
- User preferences
- Alert metadata
- Evidence chain of custody
- System configuration

---

## 8. Backup and Recovery

### 8.1 Backup Strategy

**Daily Backups**:
```bash
# Full database backup
pg_dump -Fc wmpps_db > backup_$(date +%Y%m%d).dump

# Schema only backup
pg_dump -s wmpps_db > schema_$(date +%Y%m%d).sql
```

**Continuous Archiving (WAL)**:
```
# postgresql.conf
wal_level = replica
archive_mode = on
archive_command = 'cp %p /archive/%f'
```

### 8.2 Point-in-Time Recovery

```bash
# Restore base backup
pg_restore -d wmpps_db backup_20251007.dump

# Replay WAL logs to specific time
# (configured in recovery.conf)
restore_command = 'cp /archive/%f %p'
recovery_target_time = '2025-10-07 14:30:00'
```

### 8.3 Replication

**Streaming Replication** for high availability:
```
# primary server
wal_level = replica
max_wal_senders = 3

# standby server
standby_mode = on
primary_conninfo = 'host=primary_host port=5432 user=replicator'
```

---

## Conclusion

This database design provides:
- **Scalability**: Efficient indexing and partitioning strategies
- **Performance**: Spatial indexes for geospatial queries
- **Data Integrity**: Foreign keys and constraints
- **Flexibility**: JSONB for schema-less data
- **Reliability**: Backup and replication strategies

---

**End of Database Design Document**

