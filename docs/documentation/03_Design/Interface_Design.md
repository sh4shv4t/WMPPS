# Interface Design Document
## Wildlife Monitoring and Poaching Prevention System (WMPPS)

**Version**: 1.0  
**Date**: October 7, 2025

---

## Table of Contents

1. [User Interface Design](#1-user-interface-design)
2. [API Interface Design](#2-api-interface-design)
3. [Hardware Interface Design](#3-hardware-interface-design)
4. [Design Principles](#4-design-principles)

---

## 1. User Interface Design

### 1.1 Dashboard (Home Page)

**Purpose**: Central hub showing system overview and critical information

**Layout**:
```
┌────────────────────────────────────────────────────────┐
│  Header: Logo | User Menu | Notifications | Settings  │
├─────────┬──────────────────────────────────────────────┤
│ Sidebar │              Main Content Area               │
│         │ ┌──────────────────────────────────────────┐ │
│  Menu   │ │  Statistics Cards                        │ │
│  Items  │ │  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐   │ │
│         │ │  │Active│ │Active│ │Pending│ │Rangers │ │
│ - Dash  │ │  │Animals Alerts│ │Incidents On Duty │ │
│ - Map   │ │  └──────┘ └──────┘ └──────┘ └──────┘   │ │
│ - Alerts│ │                                          │ │
│ - Animals │ ┌────────────────┐ ┌───────────────────┐│ │
│ - Rangers │ │   Live Map     │ │ Recent Alerts     ││ │
│ - Reports │ │  (Interactive) │ │   - Alert 1       ││ │
│         │ │                │ │   - Alert 2       ││ │
│         │ │  [Animal icons]│ │   - Alert 3       ││ │
│         │ │  [Ranger icons]│ │                   ││ │
│         │ │  [Alert markers]│└───────────────────┘│ │
│         │ └────────────────┘                       │ │
└─────────┴──────────────────────────────────────────────┘
```

**Components**:
- **Header**: Navigation, user profile, notifications bell
- **Sidebar**: Collapsible menu with icons
- **Statistics Cards**: Key metrics with trend indicators
- **Live Map**: Leaflet.js map showing animals, rangers, alerts
- **Recent Alerts Panel**: List of latest alerts with priority badges

**Color Scheme**:
- Primary: #2E7D32 (Green - nature theme)
- Secondary: #1976D2 (Blue - reliability)
- Critical Alert: #D32F2F (Red)
- Warning: #F57C00 (Orange)
- Success: #388E3C (Green)
- Background: #F5F5F5 (Light gray)

### 1.2 Interactive Map View

**Features**:
- **Layers Control**:
  - Animal locations
  - Ranger positions
  - Alerts
  - Camera traps
  - Geofences
  - Heatmap overlay

- **Animal Markers**:
  - Different colors per species
  - Size indicates recency of location
  - Clickable for details popup

- **Ranger Markers**:
  - Real-time position updates
  - Status indicator (available/busy/offline)
  - Trail showing patrol path

- **Alert Markers**:
  - Priority-based icons (critical=red, high=orange)
  - Pulsing animation for new alerts
  - Clustering for multiple alerts

**Interactions**:
- Pan and zoom
- Click marker for popup with details
- Draw geofences
- Measure distance tool
- Search location

### 1.3 Alert Management Interface

**Alert List View**:
```
┌──────────────────────────────────────────────────────┐
│  Filters: [Status ▾] [Priority ▾] [Type ▾] [Date ▾] │
├──────────────────────────────────────────────────────┤
│ ┌─────────────────────────────────────────────────┐ │
│ │ 🔴 CRITICAL | Human Detection | 2 min ago       │ │
│ │ Location: Zone A-3 | Camera #42                 │ │
│ │ [View Details] [Assign Ranger]                   │ │
│ └─────────────────────────────────────────────────┘ │
│ ┌─────────────────────────────────────────────────┐ │
│ │ 🟠 HIGH | Geofence Breach | 15 min ago         │ │
│ │ Animal: Elephant E-23 | Outside Reserve         │ │
│ │ [View Details] [Investigate]                     │ │
│ └─────────────────────────────────────────────────┘ │
│ ┌─────────────────────────────────────────────────┐ │
│ │ 🟡 MEDIUM | Movement Anomaly | 1 hour ago      │ │
│ │ Animal: Lion L-15 | Stationary 8 hours          │ │
│ │ [View Details] [Send Ranger]                     │ │
│ └─────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────┘
```

**Alert Detail Modal**:
```
┌──────────────────────────────────────┐
│  Alert #A-20251007-001        [X]   │
├──────────────────────────────────────┤
│  Type: Human Detection              │
│  Priority: CRITICAL                 │
│  Status: NEW                        │
│  Time: Oct 7, 2025 14:23:45        │
│                                     │
│  Location:                          │
│  [Mini Map showing location]        │
│  Lat: -1.2345, Lon: 36.7890        │
│                                     │
│  Source: Camera Trap #42            │
│  Confidence: 95%                    │
│                                     │
│  Evidence:                          │
│  [Thumbnail images]                 │
│                                     │
│  Nearest Rangers:                   │
│  - Ranger John (2.3 km away)        │
│  - Ranger Mary (4.1 km away)        │
│                                     │
│  [Assign to Ranger ▾] [Acknowledge] │
└──────────────────────────────────────┘
```

### 1.4 Animal Tracking Interface

**Animal List**:
```
┌───────────────────────────────────────────────────┐
│ Search: [_______] | Filter: [Species ▾] [Status ▾]│
├───────────────────────────────────────────────────┤
│ ┌────┬─────────────┬─────────┬──────────────┐    │
│ │ 📷 │ Name        │ Species │ Last Seen    │    │
│ ├────┼─────────────┼─────────┼──────────────┤    │
│ │ 🐘 │ Jumbo       │ Elephant│ 5 min ago    │    │
│ │ 🦁 │ Simba       │ Lion    │ 32 min ago   │    │
│ │ 🦏 │ Thunder     │ Rhino   │ 1 hour ago   │    │
│ │ 🐆 │ Spotty      │ Leopard │ 2 hours ago  │    │
│ └────┴─────────────┴─────────┴──────────────┘    │
│                                                   │
│ [Add New Animal] [Import Data]                    │
└───────────────────────────────────────────────────┘
```

**Animal Profile**:
```
┌──────────────────────────────────────────────────┐
│ ← Back                                           │
├────────────┬─────────────────────────────────────┤
│            │  Elephant E-23 "Jumbo"              │
│  [Photo]   │  Species: African Elephant           │
│            │  Age: 15 years | Sex: Male           │
│            │  Collar ID: COL-E-023                │
│            │  Status: ● Active                    │
├────────────┴─────────────────────────────────────┤
│  Tabs: [Location] [History] [Health] [Notes]     │
├──────────────────────────────────────────────────┤
│  Current Location (Updated 5 min ago):            │
│  [Map showing current position with trail]        │
│                                                   │
│  Movement Statistics (Last 24 hours):             │
│  Distance: 12.3 km | Avg Speed: 0.51 km/h        │
│                                                   │
│  Activity Graph:                                  │
│  [Line chart showing movement over time]          │
└──────────────────────────────────────────────────┘
```

### 1.5 Ranger Management Interface (For Dispatchers)

**Ranger Dashboard**:
```
┌──────────────────────────────────────────────────┐
│  Rangers On Duty: 12 | Available: 7 | Busy: 5    │
├──────────────────────────────────────────────────┤
│ [Map showing ranger positions]                    │
│                                                   │
│ Ranger List:                                      │
│ ┌────────────────────────────────────────────┐  │
│ │ ● Ranger John Smith    | Available          │  │
│ │   Location: Zone A-2   | Last update: 1 min │  │
│ │   [View] [Assign Task] [Contact]            │  │
│ ├────────────────────────────────────────────┤  │
│ │ ● Ranger Mary Johnson  | On Patrol          │  │
│ │   Location: Zone B-5   | Last update: 2 min │  │
│ │   [View] [Track Route] [Contact]            │  │
│ └────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────┘
```

### 1.6 Mobile Ranger Interface

**Optimized for field use**:
```
┌────────────────────┐
│  ☰  WMPPS  🔔  ⚙  │
├────────────────────┤
│ Status: [On Duty▾] │
├────────────────────┤
│ 🚨 Active Alerts   │
│ ┌────────────────┐ │
│ │ Human Detection│ │
│ │ 2.3 km away    │ │
│ │ [Navigate]     │ │
│ └────────────────┘ │
├────────────────────┤
│ 🗺 Quick Actions    │
│ [Log Observation]  │
│ [Take Photo]       │
│ [Report Incident]  │
│ [View Map]         │
├────────────────────┤
│ 📍 My Location     │
│ Zone: A-2          │
│ Updated: 30s ago   │
└────────────────────┘
```

**Large Touch Targets**: Minimum 44x44 pixels  
**Offline Mode**: Local storage with sync  
**GPS Tracking**: Background location updates

### 1.7 Analytics Dashboard

```
┌──────────────────────────────────────────────────┐
│  Date Range: [Last 30 Days ▾]   [Export]         │
├──────────────────────────────────────────────────┤
│  ┌──────────────────┐  ┌──────────────────┐     │
│  │ Incident Trends  │  │ Alert Distribution│     │
│  │ [Line Chart]     │  │ [Pie Chart]      │     │
│  └──────────────────┘  └──────────────────┘     │
│  ┌──────────────────┐  ┌──────────────────┐     │
│  │ Poaching Hotspots│  │ Response Times   │     │
│  │ [Heat Map]       │  │ [Bar Chart]      │     │
│  └──────────────────┘  └──────────────────┘     │
│  ┌───────────────────────────────────────────┐  │
│  │ Monthly Summary                           │  │
│  │ - Total Alerts: 245                       │  │
│  │ - Incidents Prevented: 12                 │  │
│  │ - Avg Response Time: 18 minutes           │  │
│  │ - False Alarm Rate: 15%                   │  │
│  └───────────────────────────────────────────┘  │
└──────────────────────────────────────────────────┘
```

---

## 2. API Interface Design

### 2.1 RESTful API Endpoints

**Base URL**: `https://api.wmpps.org/api/v1`

**Authentication**: JWT Bearer Token
```
Authorization: Bearer <token>
```

### 2.2 Authentication Endpoints

```
POST   /auth/login
POST   /auth/logout
POST   /auth/refresh
POST   /auth/forgot-password
POST   /auth/reset-password
GET    /auth/verify
```

**Example: Login**
```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "ranger@wmpps.org",
  "password": "SecurePassword123"
}

Response: 200 OK
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "user_id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "ranger@wmpps.org",
    "full_name": "John Ranger",
    "role": "ranger"
  },
  "expires_in": 1800
}
```

### 2.3 Wildlife Tracking Endpoints

```
GET    /animals                    # List all animals
POST   /animals                    # Create new animal
GET    /animals/{id}               # Get animal details
PUT    /animals/{id}               # Update animal
DELETE /animals/{id}               # Delete animal
GET    /animals/{id}/locations     # Get location history
POST   /locations                  # Record GPS location
GET    /species                    # List species
```

**Example: Get Animal Locations**
```http
GET /api/v1/animals/550e8400-e29b-41d4-a716-446655440000/locations?start=2025-10-01&end=2025-10-07&limit=100

Response: 200 OK
{
  "animal_id": "550e8400-e29b-41d4-a716-446655440000",
  "animal_name": "Jumbo",
  "locations": [
    {
      "location_id": "...",
      "latitude": -1.2345,
      "longitude": 36.7890,
      "altitude": 1523.5,
      "timestamp": "2025-10-07T14:30:00Z",
      "accuracy": 5.2,
      "speed": 2.1
    },
    ...
  ],
  "total_count": 245,
  "page": 1
}
```

### 2.4 Alert Endpoints

```
GET    /alerts                     # List alerts
POST   /alerts                     # Create alert
GET    /alerts/{id}                # Get alert details
PUT    /alerts/{id}                # Update alert
DELETE /alerts/{id}                # Delete alert
POST   /alerts/{id}/assign         # Assign to ranger
POST   /alerts/{id}/accept         # Accept assignment
POST   /alerts/{id}/resolve        # Resolve alert
GET    /alerts/statistics          # Get alert stats
```

**Example: Create Alert**
```http
POST /api/v1/alerts
Content-Type: application/json

{
  "alert_type": "human_detection",
  "priority": "high",
  "location": {
    "latitude": -1.2345,
    "longitude": 36.7890
  },
  "source_type": "camera",
  "source_id": "camera-42-uuid",
  "description": "Human detected at northern boundary",
  "metadata": {
    "confidence": 0.95,
    "camera_name": "Camera 42"
  }
}

Response: 201 Created
{
  "alert_id": "...",
  "alert_type": "human_detection",
  "priority": "high",
  "status": "new",
  "created_at": "2025-10-07T14:23:45Z",
  "nearest_rangers": [
    {
      "ranger_id": "...",
      "full_name": "Ranger John",
      "distance_km": 2.3
    }
  ]
}
```

### 2.5 Ranger Endpoints

```
GET    /rangers                    # List rangers
GET    /rangers/{id}               # Get ranger details
PUT    /rangers/{id}/location      # Update ranger location
GET    /rangers/{id}/tasks         # Get assigned tasks
POST   /rangers/{id}/patrol        # Start patrol
PUT    /rangers/{id}/status        # Update availability status
```

### 2.6 Incident Endpoints

```
GET    /incidents                  # List incidents
POST   /incidents                  # Create incident
GET    /incidents/{id}             # Get incident details
PUT    /incidents/{id}             # Update incident
POST   /incidents/{id}/evidence    # Add evidence
GET    /incidents/trends           # Get incident trends
```

### 2.7 Analytics Endpoints

```
GET    /analytics/dashboard        # Dashboard metrics
GET    /analytics/trends           # Incident trends
GET    /analytics/heatmap          # Poaching hotspots
GET    /analytics/movement-patterns # Animal movement analysis
POST   /reports/generate           # Generate custom report
GET    /reports/{id}               # Download report
```

### 2.8 WebSocket Interface

**Connection**: `wss://api.wmpps.org/ws`

**Events (Server → Client)**:
```javascript
// New alert created
{
  "event": "alert:new",
  "data": {
    "alert_id": "...",
    "alert_type": "gunshot",
    "priority": "critical",
    "location": {...}
  }
}

// Alert status updated
{
  "event": "alert:updated",
  "data": {
    "alert_id": "...",
    "status": "investigating"
  }
}

// Ranger location updated
{
  "event": "ranger:location",
  "data": {
    "ranger_id": "...",
    "location": {...},
    "timestamp": "..."
  }
}

// Animal location updated
{
  "event": "animal:location",
  "data": {
    "animal_id": "...",
    "location": {...}
  }
}
```

**Events (Client → Server)**:
```javascript
// Subscribe to channels
{
  "action": "subscribe",
  "channels": ["alerts", "rangers", "animals"]
}

// Unsubscribe
{
  "action": "unsubscribe",
  "channels": ["alerts"]
}
```

---

## 3. Hardware Interface Design

### 3.1 GPS Collar Interface

**Protocol**: GPRS / Satellite Communication  
**Data Format**: NMEA 0183 or proprietary binary

**Message Structure**:
```
{
  "device_id": "COL-E-023",
  "timestamp": "2025-10-07T14:30:00Z",
  "latitude": -1.2345,
  "longitude": 36.7890,
  "altitude": 1523.5,
  "speed": 2.1,
  "heading": 145.2,
  "battery_level": 85,
  "temperature": 28.5,
  "checksum": "A3F2"
}
```

**API Endpoint**:
```
POST /api/v1/devices/gps-collar/data
Content-Type: application/json
Authorization: Bearer <device_token>
```

### 3.2 Camera Trap Interface

**Protocol**: HTTP/HTTPS  
**Upload Method**: Multipart form data

**Image Upload**:
```http
POST /api/v1/devices/camera/{camera_id}/images
Content-Type: multipart/form-data
Authorization: Bearer <device_token>

--boundary
Content-Disposition: form-data; name="image"; filename="IMG_20251007_143045.jpg"
Content-Type: image/jpeg

[binary image data]
--boundary
Content-Disposition: form-data; name="metadata"
Content-Type: application/json

{
  "captured_at": "2025-10-07T14:30:45Z",
  "temperature": 25.3,
  "humidity": 65,
  "battery_level": 75,
  "trigger_type": "motion"
}
--boundary--
```

### 3.3 Acoustic Sensor Interface

**Protocol**: MQTT over TCP/IP  
**Topic**: `wmpps/sensors/acoustic/{sensor_id}/events`

**Message Payload**:
```json
{
  "sensor_id": "ACOUSTIC-001",
  "event_type": "gunshot_detected",
  "timestamp": "2025-10-07T14:30:15Z",
  "location": {
    "latitude": -1.2345,
    "longitude": 36.7890
  },
  "confidence": 0.92,
  "audio_clip_url": "s3://wmpps-audio/gunshot_20251007_143015.wav",
  "duration_ms": 1500,
  "peak_frequency_hz": 2500
}
```

---

## 4. Design Principles

### 4.1 User Experience Principles

1. **Simplicity**: Minimize clicks to complete tasks
2. **Consistency**: Uniform design across all interfaces
3. **Responsiveness**: Fast feedback for user actions
4. **Accessibility**: WCAG 2.1 AA compliance
5. **Mobile-First**: Optimize for field ranger mobile use

### 4.2 Visual Design Principles

1. **Hierarchy**: Clear information hierarchy
2. **Contrast**: Sufficient color contrast (4.5:1 minimum)
3. **Typography**: Readable fonts (Roboto, 16px base size)
4. **Whitespace**: Adequate spacing between elements
5. **Icons**: Material Design icons for consistency

### 4.3 Interaction Design Principles

1. **Feedback**: Immediate response to user actions
2. **Confirmation**: Confirm destructive actions
3. **Error Prevention**: Validate inputs before submission
4. **Help**: Contextual help and tooltips
5. **Shortcuts**: Keyboard shortcuts for power users

### 4.4 Performance Guidelines

1. **Page Load**: < 2 seconds on 4G connection
2. **API Response**: < 500ms for most endpoints
3. **Map Rendering**: < 3 seconds for 1000 markers
4. **Real-time Updates**: < 10 seconds latency

---

**End of Interface Design Document**

