# Software Requirements Specification (SRS)
## Wildlife Monitoring and Poaching Prevention System (WMPPS)

**Version**: 1.0  
**Date**: October 7, 2025  
**Prepared By**: SDL Project Team  

---

## Table of Contents

1. [Introduction](#1-introduction)
   - 1.1 Purpose
   - 1.2 Scope
   - 1.3 Definitions, Acronyms, and Abbreviations
   - 1.4 References
   - 1.5 Overview
2. [Overall Description](#2-overall-description)
   - 2.1 Product Perspective
   - 2.2 Product Functions
   - 2.3 User Characteristics
   - 2.4 Constraints
   - 2.5 Assumptions and Dependencies
3. [Specific Requirements](#3-specific-requirements)
   - 3.1 Functional Requirements
   - 3.2 Non-Functional Requirements
   - 3.3 Interface Requirements
4. [System Models](#4-system-models)
5. [Appendices](#5-appendices)

---

## 1. Introduction

### 1.1 Purpose

This Software Requirements Specification (SRS) document provides a complete description of the Wildlife Monitoring and Poaching Prevention System (WMPPS). It describes the functional and non-functional requirements, system interfaces, and constraints for the development of this system.

The intended audience includes:
- Development team members
- Project managers
- Quality assurance team
- Stakeholders (wildlife conservation authorities)
- End users (rangers, wildlife biologists, system administrators)

### 1.2 Scope

The Wildlife Monitoring and Poaching Prevention System (WMPPS) is a comprehensive software solution designed to:

**Goals:**
- Monitor wildlife movement patterns in real-time
- Detect and prevent poaching activities
- Coordinate ranger patrol operations
- Provide analytics for conservation decision-making
- Generate reports for wildlife management authorities

**Benefits:**
- Reduced poaching incidents through early detection
- Improved ranger response times
- Data-driven conservation strategies
- Enhanced wildlife population monitoring
- Better resource allocation for patrol activities

**System Boundaries:**
- The system will manage wildlife tracking data from GPS collars and IoT sensors
- The system will process camera trap images and acoustic sensor data
- The system will provide web-based interfaces for rangers and administrators
- The system will NOT manufacture hardware devices (sensors, cameras, collars)
- The system will NOT provide real-time video surveillance (only periodic images)

### 1.3 Definitions, Acronyms, and Abbreviations

| Term | Definition |
|------|------------|
| WMPPS | Wildlife Monitoring and Poaching Prevention System |
| GPS | Global Positioning System |
| IoT | Internet of Things |
| REST | Representational State Transfer |
| API | Application Programming Interface |
| GIS | Geographic Information System |
| UI | User Interface |
| SMS | Short Message Service |
| AI | Artificial Intelligence |
| ML | Machine Learning |
| SRS | Software Requirements Specification |
| Ranger | Wildlife protection personnel who patrol conservation areas |
| Camera Trap | Motion-activated camera for wildlife photography |
| GPS Collar | Tracking device attached to animals |
| Hotspot | Geographic area with high poaching risk |
| Incident | Any suspicious activity or confirmed poaching event |

### 1.4 References

1. IEEE Std 830-1998, IEEE Recommended Practice for Software Requirements Specifications
2. UML 1.x Specification
3. ISO/IEC 9126 - Software Quality Characteristics
4. ISO 9001:2015 - Quality Management Systems
5. Agile Software Development Principles

### 1.5 Overview

This SRS document is organized into five main sections:
- Section 1 provides an introduction to the document
- Section 2 describes the overall system perspective and context
- Section 3 details specific functional and non-functional requirements
- Section 4 presents system models using UML diagrams
- Section 5 includes appendices with additional information

---

## 2. Overall Description

### 2.1 Product Perspective

The WMPPS is a new, self-contained system that integrates with existing hardware infrastructure (GPS collars, camera traps, IoT sensors) used by wildlife conservation organizations.

#### System Context

```
┌─────────────────────────────────────────────────────────┐
│                External Systems/Devices                  │
├─────────────────────────────────────────────────────────┤
│  GPS Collars  │  Camera Traps  │  IoT Sensors  │  SMS   │
└─────────┬───────────┬───────────────┬───────────┬───────┘
          │           │               │           │
          └───────────┴───────────────┴───────────┘
                            │
          ┌─────────────────┴─────────────────┐
          │                                   │
    ┌─────▼─────┐                      ┌─────▼─────┐
    │  Backend  │◄────────────────────►│  Frontend │
    │  (API)    │                      │  (Web UI) │
    └─────┬─────┘                      └───────────┘
          │
    ┌─────▼─────┐
    │ Database  │
    │ (PostGIS) │
    └───────────┘
```

#### System Interfaces

1. **Hardware Interfaces**:
   - GPS collar data receivers (GPRS/Satellite communication)
   - Camera trap image upload (WiFi/Cellular)
   - IoT sensor network (LoRaWAN/Zigbee)
   - Acoustic sensors (edge computing devices)

2. **Software Interfaces**:
   - PostgreSQL 14+ with PostGIS extension
   - Redis cache server
   - RabbitMQ message broker
   - SMS Gateway API (Twilio/similar)
   - Email service (SMTP)

3. **Communication Interfaces**:
   - RESTful HTTP/HTTPS APIs
   - WebSocket for real-time updates
   - JSON data format
   - JWT authentication

### 2.2 Product Functions

The major functions of WMPPS include:

#### F1. Wildlife Tracking Module
- Receive and store GPS location data from animal collars
- Display animal locations on interactive maps
- Track movement patterns and migration routes
- Generate movement history reports

#### F2. Poaching Detection Module
- Analyze camera trap images for human presence
- Detect gunshot sounds from acoustic sensors
- Identify unusual animal movement patterns
- Generate automated alerts for suspicious activities

#### F3. Alert Management Module
- Create and prioritize alerts based on threat level
- Send notifications via SMS, email, and in-app
- Track alert status (new, assigned, investigating, resolved)
- Maintain alert history and resolution notes

#### F4. Ranger Management Module
- Track ranger locations during patrol
- Assign patrol routes and tasks
- Coordinate multi-ranger responses
- Record patrol logs and observations

#### F5. Analytics & Reporting Module
- Visualize wildlife movement patterns
- Generate incident trend reports
- Identify poaching hotspots
- Predict high-risk areas using ML models
- Export data in various formats (PDF, CSV, Excel)

#### F6. Camera Trap Management Module
- Register and configure camera traps
- Store and organize captured images
- Perform AI-based species identification
- Monitor trap health and battery status

#### F7. User Management Module
- User registration and authentication
- Role-based access control (Admin, Ranger, Analyst, Viewer)
- User profile management
- Audit logging of user actions

#### F8. System Administration Module
- System configuration management
- Database backup and restore
- Performance monitoring
- Log management

### 2.3 User Characteristics

#### User Classes and Characteristics

| User Class | Description | Technical Expertise | Access Level |
|------------|-------------|---------------------|--------------|
| **System Administrator** | IT personnel managing the system | High | Full access to all system functions |
| **Conservation Manager** | Wildlife authorities making strategic decisions | Medium | Read access to all data, report generation |
| **Field Ranger** | Personnel conducting patrols | Low-Medium | Mobile-optimized interface, alert management |
| **Wildlife Analyst** | Biologists analyzing wildlife data | Medium-High | Analytics tools, report generation |
| **Alert Dispatcher** | Staff coordinating emergency responses | Medium | Alert management, ranger coordination |

#### User Requirements
- Rangers need mobile-friendly interfaces with offline capabilities
- Administrators require comprehensive configuration options
- Analysts need advanced data visualization and export features
- All users need multi-language support (English, Local languages)

### 2.4 Constraints

#### 2.4.1 Regulatory Constraints
- Must comply with wildlife data privacy regulations
- Sensitive location data must be encrypted and access-controlled
- System must maintain audit trails for compliance

#### 2.4.2 Hardware Limitations
- GPS collar battery life (typically 1-2 years)
- Camera trap storage capacity and battery constraints
- Network connectivity in remote wildlife areas (intermittent)

#### 2.4.3 Technology Constraints
- Must support web browsers (Chrome, Firefox, Safari, Edge)
- Backend must be scalable to handle 10,000+ GPS updates/hour
- Database must efficiently handle geospatial queries
- System must work with existing hardware protocols

#### 2.4.4 Design Constraints
- Must follow MVC architectural pattern
- Must implement RESTful API design principles
- Must use responsive design for cross-device compatibility
- Code must maintain cyclomatic complexity < 10

#### 2.4.5 Security Constraints
- All data transmission must use TLS/SSL encryption
- Password must meet complexity requirements
- Session timeout after 30 minutes of inactivity
- Failed login attempts must be logged and limited

### 2.5 Assumptions and Dependencies

#### Assumptions
1. GPS collars transmit location data at least every 30 minutes
2. Camera traps can connect to cellular networks or WiFi periodically
3. Rangers have access to smartphones or tablets
4. Conservation areas have partial cellular network coverage
5. Users have basic computer literacy

#### Dependencies
1. Availability of GPS satellite signals in conservation areas
2. Cellular network infrastructure for data transmission
3. Regular maintenance of camera traps and sensors
4. Third-party SMS gateway service availability
5. Map tile services (OpenStreetMap) availability
6. Continuous power supply or backup generators at base stations

---

## 3. Specific Requirements

### 3.1 Functional Requirements

#### 3.1.1 User Management (UM)

**UM-1: User Registration**
- **Description**: System shall allow administrators to register new users
- **Input**: Username, email, password, full name, role, contact number
- **Process**: Validate input, hash password, create user account
- **Output**: User account created, confirmation email sent
- **Priority**: High

**UM-2: User Authentication**
- **Description**: System shall authenticate users using email and password
- **Input**: Email, password
- **Process**: Verify credentials, generate JWT token
- **Output**: Authentication token, user session created
- **Priority**: High

**UM-3: Role-Based Access Control**
- **Description**: System shall restrict access based on user roles
- **Roles**: Admin, Manager, Ranger, Analyst, Viewer
- **Process**: Check user role before allowing access to features
- **Priority**: High

**UM-4: Password Reset**
- **Description**: System shall allow users to reset forgotten passwords
- **Input**: Email address
- **Process**: Send reset link via email, verify token, update password
- **Output**: Password updated successfully
- **Priority**: Medium

**UM-5: User Profile Management**
- **Description**: Users shall be able to update their profile information
- **Input**: Name, contact number, preferences
- **Process**: Validate and update user data
- **Output**: Profile updated confirmation
- **Priority**: Medium

#### 3.1.2 Wildlife Tracking (WT)

**WT-1: GPS Data Ingestion**
- **Description**: System shall receive GPS location data from collars
- **Input**: Animal ID, latitude, longitude, timestamp, altitude, accuracy
- **Process**: Validate coordinates, store in database with spatial indexing
- **Output**: Location record saved
- **Priority**: High

**WT-2: Real-Time Location Display**
- **Description**: System shall display animal locations on interactive map
- **Input**: Animal ID or group filter
- **Process**: Query latest locations, render on map with markers
- **Output**: Map with animal positions
- **Priority**: High

**WT-3: Movement History**
- **Description**: System shall show historical movement paths
- **Input**: Animal ID, date range
- **Process**: Retrieve location history, generate path line
- **Output**: Movement trail displayed on map
- **Priority**: Medium

**WT-4: Geofencing**
- **Description**: System shall alert when animals leave designated zones
- **Input**: Geofence boundaries, animal locations
- **Process**: Check if location is outside boundary, trigger alert
- **Output**: Boundary violation alert
- **Priority**: High

**WT-5: Animal Profile Management**
- **Description**: System shall maintain animal profiles
- **Input**: Species, age, sex, collar ID, health status
- **Process**: Store and retrieve animal information
- **Output**: Animal database
- **Priority**: Medium

#### 3.1.3 Poaching Detection (PD)

**PD-1: Camera Trap Image Processing**
- **Description**: System shall process uploaded camera trap images
- **Input**: Image file, camera ID, timestamp
- **Process**: Store image, extract metadata, queue for analysis
- **Output**: Image stored and indexed
- **Priority**: High

**PD-2: Human Detection in Images**
- **Description**: System shall detect human presence in camera images
- **Input**: Camera trap image
- **Process**: Run AI/ML model to detect humans, weapons, vehicles
- **Output**: Detection result with confidence score
- **Priority**: High

**PD-3: Acoustic Gunshot Detection**
- **Description**: System shall detect gunshot sounds
- **Input**: Audio data from acoustic sensors
- **Process**: Analyze audio signature, identify gunshot patterns
- **Output**: Gunshot detection alert with location
- **Priority**: High

**PD-4: Movement Anomaly Detection**
- **Description**: System shall identify unusual animal movement
- **Input**: GPS location stream
- **Process**: Compare with normal patterns, detect anomalies
- **Output**: Anomaly alert (e.g., rapid movement, sudden stop)
- **Priority**: Medium

**PD-5: Incident Recording**
- **Description**: System shall record confirmed poaching incidents
- **Input**: Incident type, location, time, description, evidence
- **Process**: Store incident details, link to alerts
- **Output**: Incident record created
- **Priority**: High

#### 3.1.4 Alert Management (AM)

**AM-1: Alert Generation**
- **Description**: System shall automatically generate alerts
- **Input**: Detection events (human presence, gunshot, geofence breach)
- **Process**: Create alert with type, location, severity, timestamp
- **Output**: Alert created in system
- **Priority**: High

**AM-2: Alert Prioritization**
- **Description**: System shall prioritize alerts by severity
- **Levels**: Critical, High, Medium, Low
- **Process**: Assign priority based on threat level and context
- **Output**: Prioritized alert queue
- **Priority**: High

**AM-3: Alert Notification**
- **Description**: System shall send notifications to rangers
- **Channels**: SMS, Email, Push notification, In-app
- **Process**: Retrieve ranger contacts, send via multiple channels
- **Output**: Notifications delivered
- **Priority**: High

**AM-4: Alert Assignment**
- **Description**: Dispatchers shall assign alerts to rangers
- **Input**: Alert ID, ranger ID(s)
- **Process**: Update alert status, notify assigned rangers
- **Output**: Alert assigned
- **Priority**: High

**AM-5: Alert Status Tracking**
- **Description**: System shall track alert lifecycle
- **States**: New, Assigned, Investigating, Resolved, False Alarm
- **Process**: Update status with timestamps and notes
- **Output**: Alert history maintained
- **Priority**: Medium

**AM-6: Alert Resolution**
- **Description**: Rangers shall close alerts with resolution notes
- **Input**: Alert ID, resolution type, notes, evidence
- **Process**: Mark alert as resolved, store outcome
- **Output**: Alert closed
- **Priority**: Medium

#### 3.1.5 Ranger Management (RM)

**RM-1: Ranger Location Tracking**
- **Description**: System shall track ranger GPS locations
- **Input**: Ranger ID, latitude, longitude, timestamp
- **Process**: Store location, display on map
- **Output**: Ranger position visible to dispatchers
- **Priority**: High

**RM-2: Patrol Route Planning**
- **Description**: System shall allow planning patrol routes
- **Input**: Start point, waypoints, end point, estimated time
- **Process**: Create route on map, assign to ranger
- **Output**: Patrol route created
- **Priority**: Medium

**RM-3: Task Assignment**
- **Description**: Managers shall assign tasks to rangers
- **Input**: Task description, location, priority, assigned ranger(s)
- **Process**: Create task, notify rangers
- **Output**: Task created and assigned
- **Priority**: Medium

**RM-4: Patrol Log Recording**
- **Description**: Rangers shall record patrol observations
- **Input**: Timestamp, location, observations, photos
- **Process**: Store patrol log entry
- **Output**: Patrol record saved
- **Priority**: Medium

**RM-5: Ranger Availability Status**
- **Description**: Rangers shall update their availability status
- **States**: Available, On Patrol, Responding, Off Duty
- **Process**: Update status, visible to dispatchers
- **Output**: Ranger status updated
- **Priority**: Medium

#### 3.1.6 Analytics & Reporting (AR)

**AR-1: Movement Pattern Visualization**
- **Description**: System shall visualize animal movement patterns
- **Input**: Animal ID(s), date range
- **Process**: Generate heat maps and path visualizations
- **Output**: Movement pattern charts and maps
- **Priority**: Medium

**AR-2: Incident Trend Analysis**
- **Description**: System shall analyze poaching incident trends
- **Input**: Date range, incident types
- **Process**: Aggregate data, generate trend charts
- **Output**: Trend reports with graphs
- **Priority**: Medium

**AR-3: Hotspot Identification**
- **Description**: System shall identify high-risk areas
- **Input**: Historical incident data
- **Process**: Perform spatial clustering analysis
- **Output**: Heat map of high-risk zones
- **Priority**: Medium

**AR-4: Predictive Analytics**
- **Description**: System shall predict future poaching risks
- **Input**: Historical data, environmental factors
- **Process**: Run ML prediction models
- **Output**: Risk prediction for areas and time periods
- **Priority**: Low

**AR-5: Report Generation**
- **Description**: System shall generate various reports
- **Types**: Daily activity, weekly summary, monthly statistics, custom
- **Format**: PDF, Excel, CSV
- **Priority**: Medium

**AR-6: Data Export**
- **Description**: System shall allow exporting data
- **Input**: Data type, filters, date range
- **Process**: Query data, format as requested
- **Output**: Downloadable file
- **Priority**: Low

#### 3.1.7 Camera Trap Management (CT)

**CT-1: Camera Registration**
- **Description**: System shall register camera traps
- **Input**: Camera ID, location, model, installation date
- **Process**: Add camera to database
- **Output**: Camera registered
- **Priority**: Medium

**CT-2: Image Storage**
- **Description**: System shall store camera trap images
- **Input**: Image file, camera ID, timestamp
- **Process**: Upload to storage, create thumbnail, index
- **Output**: Image stored and accessible
- **Priority**: High

**CT-3: Species Identification**
- **Description**: System shall identify species in images
- **Input**: Camera trap image
- **Process**: Run AI model to classify species
- **Output**: Species identified with confidence score
- **Priority**: Medium

**CT-4: Camera Health Monitoring**
- **Description**: System shall monitor camera trap status
- **Input**: Battery level, last communication, image count
- **Process**: Check health metrics, alert if issues
- **Output**: Camera status dashboard
- **Priority**: Low

#### 3.1.8 System Administration (SA)

**SA-1: Configuration Management**
- **Description**: Admins shall configure system settings
- **Settings**: Alert thresholds, notification preferences, map settings
- **Process**: Update configuration, apply changes
- **Output**: System configured
- **Priority**: Medium

**SA-2: Database Backup**
- **Description**: System shall perform automated backups
- **Frequency**: Daily at 2:00 AM
- **Process**: Export database, store securely
- **Output**: Backup file created
- **Priority**: High

**SA-3: Audit Logging**
- **Description**: System shall log all user actions
- **Logged Actions**: Login, data access, modifications, deletions
- **Process**: Write to audit log with timestamp and user
- **Output**: Comprehensive audit trail
- **Priority**: High

**SA-4: System Monitoring**
- **Description**: System shall monitor performance metrics
- **Metrics**: CPU usage, memory, disk space, API response times
- **Process**: Collect metrics, alert if thresholds exceeded
- **Output**: Monitoring dashboard
- **Priority**: Medium

### 3.2 Non-Functional Requirements

#### 3.2.1 Performance Requirements

**NFR-P1: Response Time**
- Web pages shall load within 2 seconds under normal load
- API requests shall respond within 500ms (95th percentile)
- Map rendering shall complete within 3 seconds for 1000 markers
- Real-time alerts shall be delivered within 10 seconds of detection

**NFR-P2: Throughput**
- System shall handle 10,000 GPS location updates per hour
- System shall process 500 camera trap images per day
- System shall support 100 concurrent users
- Database shall execute geospatial queries in < 100ms

**NFR-P3: Capacity**
- System shall store data for at least 500 animals
- System shall maintain 5 years of historical location data
- System shall store 100,000 camera trap images
- System shall support 200 registered users

**NFR-P4: Resource Utilization**
- Backend shall use < 4GB RAM under normal load
- Database shall be optimized with proper indexing
- Image storage shall implement compression (80% quality)
- API shall implement caching for frequently accessed data

#### 3.2.2 Security Requirements

**NFR-S1: Authentication**
- All users must authenticate before accessing the system
- Passwords must be hashed using bcrypt (cost factor 12)
- Session tokens must expire after 30 minutes of inactivity
- Failed login attempts must be limited (5 attempts, then 15-min lockout)

**NFR-S2: Authorization**
- Role-based access control must be enforced on all endpoints
- Sensitive data access must be logged
- Rangers shall only access data for their assigned areas
- Analysts shall have read-only access to operational data

**NFR-S3: Data Encryption**
- All network communication must use TLS 1.3
- Sensitive data at rest must be encrypted (AES-256)
- GPS location data must be encrypted in the database
- Backup files must be encrypted

**NFR-S4: Privacy**
- Personally identifiable information must be protected
- Location data access must be restricted and logged
- System must comply with data protection regulations
- Users shall be able to access their own data (GDPR compliance)

**NFR-S5: Input Validation**
- All user inputs must be validated and sanitized
- SQL injection prevention must be implemented
- Cross-site scripting (XSS) protection must be enforced
- File uploads must be scanned and validated

#### 3.2.3 Reliability Requirements

**NFR-R1: Availability**
- System shall maintain 99.5% uptime (excluding maintenance)
- Planned maintenance windows shall be scheduled monthly
- Critical services (alert delivery) shall have 99.9% availability
- System shall recover from failures within 1 hour

**NFR-R2: Fault Tolerance**
- System shall continue operating if a non-critical component fails
- Database shall have automatic failover capabilities
- Message queues shall persist data during service restarts
- Frontend shall handle API failures gracefully

**NFR-R3: Data Integrity**
- All database transactions must be ACID-compliant
- GPS location data must be validated before storage
- Concurrent data modifications must be handled correctly
- Data backup integrity must be verified weekly

**NFR-R4: Recoverability**
- System shall provide daily automated backups
- Recovery Point Objective (RPO): 24 hours
- Recovery Time Objective (RTO): 4 hours
- Backup restoration procedures must be documented and tested

#### 3.2.4 Usability Requirements

**NFR-U1: User Interface**
- UI shall follow Material Design guidelines
- Interface shall be intuitive for users with basic computer skills
- Critical actions (alerts) shall be prominently displayed
- Color scheme shall be accessible (WCAG 2.1 AA compliant)

**NFR-U2: Responsiveness**
- Application shall be fully responsive (mobile, tablet, desktop)
- Mobile interface shall be optimized for field use
- Touch targets shall be at least 44x44 pixels
- Maps shall support pinch-to-zoom and pan gestures

**NFR-U3: Learnability**
- New users shall be able to perform basic tasks within 30 minutes
- System shall provide contextual help and tooltips
- Admin panel shall include documentation links
- Error messages shall be clear and actionable

**NFR-U4: Internationalization**
- System shall support multiple languages (English, Swahili, French)
- Date/time formats shall adapt to user locale
- Units (distance, temperature) shall be configurable
- Right-to-left (RTL) language support shall be considered

#### 3.2.5 Maintainability Requirements

**NFR-M1: Code Quality**
- Code shall follow PEP 8 (Python) and ESLint (JavaScript) standards
- Functions shall have cyclomatic complexity < 10
- Code coverage shall be > 80%
- Code shall be well-documented with docstrings

**NFR-M2: Modularity**
- System shall follow layered architecture (MVC pattern)
- Components shall have loose coupling and high cohesion
- Business logic shall be separated from presentation logic
- Database access shall use ORM (SQLAlchemy)

**NFR-M3: Extensibility**
- System shall support adding new sensor types
- Alert rules shall be configurable without code changes
- New user roles can be added through configuration
- API shall be versioned for backward compatibility

**NFR-M4: Testability**
- Unit tests shall exist for all business logic
- Integration tests shall cover API endpoints
- Test data shall be generated using factories/fixtures
- CI/CD pipeline shall run tests automatically

#### 3.2.6 Portability Requirements

**NFR-PO1: Platform Independence**
- Backend shall run on Linux (Ubuntu 20.04+)
- Frontend shall work on Windows, macOS, Linux
- System shall be containerized using Docker
- Database shall be portable (PostgreSQL 14+)

**NFR-PO2: Browser Compatibility**
- System shall support Chrome (v90+), Firefox (v88+), Safari (v14+), Edge (v90+)
- Progressive Web App (PWA) capabilities for mobile access
- Graceful degradation for older browsers

**NFR-PO3: Scalability**
- System architecture shall support horizontal scaling
- Database shall support read replicas for load distribution
- Stateless backend services for easy scaling
- CDN integration for static assets

#### 3.2.7 Compliance Requirements

**NFR-C1: Standards Compliance**
- Software development shall follow IEEE 830 standards
- Code shall adhere to SOLID principles
- API design shall follow REST architectural constraints
- Version control shall use semantic versioning

**NFR-C2: Regulatory Compliance**
- System shall comply with wildlife data protection regulations
- Audit logs shall be maintained for 7 years
- Data retention policies shall be configurable
- System shall support GDPR requirements

### 3.3 Interface Requirements

#### 3.3.1 User Interfaces

**UI-1: Dashboard**
- Map view showing animal locations and ranger positions
- Alert panel with priority indicators
- Quick statistics (active animals, pending alerts, rangers on duty)
- Recent activity feed

**UI-2: Alert Management Interface**
- Alert list with filters (status, priority, type, date)
- Alert detail view with map location
- Assignment and status update controls
- Resolution form with evidence upload

**UI-3: Wildlife Tracking Interface**
- Interactive map with animal markers
- Animal list with search and filter
- Animal profile view (details, photo, history)
- Movement history timeline and playback

**UI-4: Analytics Dashboard**
- Charts and graphs for various metrics
- Date range selectors
- Customizable widgets
- Export functionality

**UI-5: Admin Panel**
- User management (list, create, edit, delete)
- System configuration forms
- Camera trap registration and management
- Audit log viewer

**UI-6: Mobile Ranger Interface**
- Simplified navigation optimized for field use
- Large buttons for easy touch access
- Offline mode with sync when online
- Quick alert response actions

#### 3.3.2 Hardware Interfaces

**HW-1: GPS Collar Interface**
- Protocol: GPRS/Satellite (varies by collar manufacturer)
- Data Format: NMEA 0183 or proprietary format
- Frequency: Every 30 minutes (configurable)
- Fields: Device ID, Latitude, Longitude, Altitude, Speed, Timestamp, Battery

**HW-2: Camera Trap Interface**
- Protocol: HTTP/HTTPS (WiFi/Cellular)
- Data Format: JPEG images with EXIF metadata
- Trigger: Motion detection
- Upload: Batch upload when connectivity available

**HW-3: Acoustic Sensor Interface**
- Protocol: MQTT over TCP/IP
- Data Format: Audio clips (WAV/MP3) or detection events (JSON)
- Trigger: Sound threshold exceeded
- Processing: Edge processing for gunshot detection

**HW-4: IoT Sensor Network**
- Protocol: LoRaWAN or Zigbee
- Data Format: JSON payload
- Sensors: Motion, temperature, humidity
- Gateway: Data aggregation and forwarding to backend

#### 3.3.3 Software Interfaces

**SW-1: Database Interface**
- System: PostgreSQL 14+ with PostGIS extension
- Access: SQLAlchemy ORM (Python)
- Connection Pooling: Max 20 connections
- Migrations: Alembic

**SW-2: Cache Interface**
- System: Redis 6+
- Purpose: Session storage, API caching
- Data Format: Key-value pairs (JSON serialized)
- Expiration: Configurable per cache key

**SW-3: Message Queue Interface**
- System: RabbitMQ
- Purpose: Asynchronous task processing (image analysis, alerts)
- Pattern: Work queue with multiple consumers
- Persistence: Messages persisted to disk

**SW-4: SMS Gateway Interface**
- Service: Twilio API or similar
- Protocol: REST API over HTTPS
- Authentication: API key
- Rate Limiting: As per service provider

**SW-5: Email Service Interface**
- Protocol: SMTP or API (SendGrid, Mailgun)
- Purpose: Alert notifications, password resets
- Templates: HTML templates with placeholders

#### 3.3.4 Communication Interfaces

**COM-1: REST API**
- Protocol: HTTP/HTTPS
- Data Format: JSON
- Authentication: JWT (JSON Web Tokens)
- API Version: v1 (versioned URLs)
- Base URL: `/api/v1/`

**COM-2: WebSocket**
- Protocol: WebSocket (WSS)
- Purpose: Real-time alert updates, live location tracking
- Library: Socket.IO
- Fallback: Long polling

**COM-3: API Endpoints**

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/auth/login` | POST | User authentication |
| `/auth/logout` | POST | User logout |
| `/users` | GET, POST | User management |
| `/users/{id}` | GET, PUT, DELETE | Individual user operations |
| `/animals` | GET, POST | Animal management |
| `/animals/{id}/locations` | GET | Get location history |
| `/alerts` | GET, POST | Alert management |
| `/alerts/{id}` | GET, PUT, DELETE | Individual alert operations |
| `/alerts/{id}/assign` | POST | Assign alert to ranger |
| `/rangers` | GET | Get ranger list |
| `/rangers/{id}/location` | POST | Update ranger location |
| `/cameras` | GET, POST | Camera trap management |
| `/cameras/{id}/images` | GET, POST | Camera images |
| `/incidents` | GET, POST | Incident management |
| `/analytics/heatmap` | GET | Get poaching risk heatmap |
| `/analytics/trends` | GET | Get incident trends |
| `/reports/generate` | POST | Generate report |

---

## 4. System Models

The following UML diagrams provide visual representations of the system. Detailed diagrams are available in the `02_UML_Diagrams/` directory.

### 4.1 Use Case Diagram

High-level actors and their interactions:
- **Field Ranger**: Responds to alerts, logs patrols, views animal locations
- **Alert Dispatcher**: Manages alerts, assigns tasks to rangers
- **Wildlife Analyst**: Analyzes data, generates reports
- **System Administrator**: Manages users, configures system
- **Conservation Manager**: Views reports, makes strategic decisions

### 4.2 Class Diagram

Major classes and relationships:
- User, Role, Permission
- Animal, Species, GPSLocation
- Alert, Incident, AlertAssignment
- Ranger, PatrolLog, Task
- CameraTrap, CameraImage, Detection
- Report, Analytics

### 4.3 Sequence Diagrams

Key scenarios:
1. User login and authentication
2. GPS location update processing
3. Alert generation and notification
4. Alert assignment and resolution
5. Camera image upload and analysis

### 4.4 Activity Diagrams

Major workflows:
1. Alert handling workflow
2. Patrol planning and execution
3. Incident reporting process
4. Report generation process

---

## 5. Appendices

### 5.1 Sample Alert Scenarios

**Scenario 1: Gunshot Detection**
1. Acoustic sensor detects gunshot sound
2. System creates critical alert with location
3. Nearest rangers receive SMS and push notification
4. Dispatcher assigns alert to Ranger Team A
5. Rangers investigate and report outcome
6. Alert is resolved with incident recorded

**Scenario 2: Geofence Breach**
1. Elephant with GPS collar crosses reserve boundary
2. System generates high-priority alert
3. Rangers are notified
4. Rangers locate and guide elephant back
5. Alert is resolved as "Animal Recovered"

### 5.2 Data Dictionary

**Animal Entity**
- animal_id: UUID (Primary Key)
- species_id: Integer (Foreign Key)
- name: String (50 characters)
- age: Integer (years)
- sex: Enum (Male, Female, Unknown)
- collar_id: String (20 characters)
- status: Enum (Active, Inactive, Deceased)
- created_at: Timestamp

**Alert Entity**
- alert_id: UUID (Primary Key)
- type: Enum (Gunshot, Human Detection, Geofence Breach, Movement Anomaly)
- priority: Enum (Critical, High, Medium, Low)
- status: Enum (New, Assigned, Investigating, Resolved, False Alarm)
- location: Point (PostGIS geometry)
- description: Text
- created_at: Timestamp
- resolved_at: Timestamp (nullable)

### 5.3 Glossary

- **Biodiversity**: Variety of plant and animal life in a particular habitat
- **Conservation Area**: Protected region for wildlife preservation
- **Endangered Species**: Species at risk of extinction
- **False Positive**: Alert triggered incorrectly (e.g., human detection on ranger)
- **Geofence**: Virtual boundary in geographic area
- **Poaching**: Illegal hunting or capturing of wild animals
- **Ranger**: Wildlife protection officer
- **Wildlife Corridor**: Natural passage used by animals for migration

### 5.4 Change Log

| Version | Date | Changes | Author |
|---------|------|---------|--------|
| 1.0 | 2025-10-07 | Initial SRS document | SDL Team |

---

**Document Approval**

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Project Manager | | | |
| Lead Developer | | | |
| QA Lead | | | |
| Stakeholder | | | |

---

**End of Document**

