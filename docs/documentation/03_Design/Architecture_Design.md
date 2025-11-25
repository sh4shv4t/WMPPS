# Software Architecture Design Document
## Wildlife Monitoring and Poaching Prevention System (WMPPS)

**Version**: 1.0  
**Date**: October 7, 2025  
**Status**: Final  

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Architectural Overview](#2-architectural-overview)
3. [Architectural Patterns](#3-architectural-patterns)
4. [System Components](#4-system-components)
5. [Component Interactions](#5-component-interactions)
6. [Deployment Architecture](#6-deployment-architecture)
7. [Data Flow](#7-data-flow)
8. [Security Architecture](#8-security-architecture)
9. [Scalability and Performance](#9-scalability-and-performance)
10. [Quality Attributes](#10-quality-attributes)

---

## 1. Introduction

### 1.1 Purpose

This document describes the software architecture of the Wildlife Monitoring and Poaching Prevention System (WMPPS). It provides a comprehensive architectural overview of the system, including the architectural patterns, components, interfaces, and deployment strategies.

### 1.2 Scope

The architecture covers:
- High-level system architecture
- Component design and responsibilities
- Communication patterns
- Data storage architecture
- Security considerations
- Scalability strategies
- Technology stack decisions

### 1.3 Architectural Goals

1. **Scalability**: Handle growing data from sensors and users
2. **Reliability**: 99.5% uptime for critical services
3. **Performance**: Real-time alert processing and map rendering
4. **Security**: Protect sensitive wildlife location data
5. **Maintainability**: Modular design for easy updates
6. **Extensibility**: Support for new sensor types and features
7. **Availability**: Geographic redundancy for critical components

---

## 2. Architectural Overview

### 2.1 Architectural Style

The WMPPS follows a **Layered Architecture** combined with **Microservices-inspired** modular design:

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│          (React Frontend, Mobile Apps)                       │
└──────────────────────┬──────────────────────────────────────┘
                       │ HTTPS/WSS
┌──────────────────────┴──────────────────────────────────────┐
│                    API Gateway Layer                         │
│         (Nginx, Load Balancer, Rate Limiting)                │
└──────────────────────┬──────────────────────────────────────┘
                       │ HTTP/REST
┌──────────────────────┴──────────────────────────────────────┐
│                   Application Layer                          │
│    ┌──────────┬──────────┬──────────┬──────────┐           │
│    │  Auth    │  Alert   │  Ranger  │ Analytics│           │
│    │ Service  │ Service  │ Service  │ Service  │           │
│    └──────────┴──────────┴──────────┴──────────┘           │
└──────────────────────┬──────────────────────────────────────┘
                       │
┌──────────────────────┴──────────────────────────────────────┐
│                   Data Access Layer                          │
│              (SQLAlchemy ORM, Repositories)                  │
└──────────────────────┬──────────────────────────────────────┘
                       │
┌──────────────────────┴──────────────────────────────────────┐
│                    Persistence Layer                         │
│     PostgreSQL + PostGIS     │     Redis     │  File Storage│
└──────────────────────────────────────────────────────────────┘
```

### 2.2 System Context Diagram

```
                    External Entities
    ┌──────────┐  ┌──────────┐  ┌──────────┐
    │GPS Collar│  │  Camera  │  │ IoT      │
    │  System  │  │  Trap    │  │ Sensors  │
    └────┬─────┘  └────┬─────┘  └────┬─────┘
         │             │              │
         └─────────────┴──────────────┘
                       │ Data Feed
         ┌─────────────┴─────────────┐
         │                           │
    ┌────▼────────────────────────────▼────┐
    │                                      │
    │   Wildlife Monitoring & Poaching    │
    │      Prevention System (WMPPS)      │
    │                                      │
    └────┬────────────────────────────┬────┘
         │                           │
         │ Notifications             │ API Access
         │                           │
    ┌────▼─────┐                ┌────▼─────┐
    │   SMS    │                │  Users   │
    │ Gateway  │                │(Rangers, │
    └──────────┘                │ Analysts)│
                               └──────────┘
```

### 2.3 High-Level Component Architecture

```
┌───────────────────────────────────────────────────────────┐
│                      Frontend Layer                        │
├───────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │   Web App    │  │  Mobile App  │  │  Admin Panel │   │
│  │  (React.js)  │  │   (PWA)      │  │   (React)    │   │
│  └──────────────┘  └──────────────┘  └──────────────┘   │
└───────────────────────────────────────────────────────────┘
                            ▲
                            │ HTTPS, WebSocket
                            ▼
┌───────────────────────────────────────────────────────────┐
│                   API Gateway & Auth                       │
├───────────────────────────────────────────────────────────┤
│  • Request Routing          • JWT Validation              │
│  • Rate Limiting            • CORS Handling               │
│  • Load Balancing           • SSL Termination             │
└───────────────────────────────────────────────────────────┘
                            ▲
                            │
                            ▼
┌───────────────────────────────────────────────────────────┐
│                    Backend Services                        │
├───────────────────────────────────────────────────────────┤
│  ┌────────────┐ ┌────────────┐ ┌────────────┐           │
│  │   Auth &   │ │   Alert    │ │  Wildlife  │           │
│  │   User     │ │ Management │ │  Tracking  │           │
│  │  Service   │ │  Service   │ │  Service   │           │
│  └────────────┘ └────────────┘ └────────────┘           │
│  ┌────────────┐ ┌────────────┐ ┌────────────┐           │
│  │   Ranger   │ │   Camera   │ │ Analytics  │           │
│  │ Management │ │    Trap    │ │    &       │           │
│  │  Service   │ │  Service   │ │  Reports   │           │
│  └────────────┘ └────────────┘ └────────────┘           │
└───────────────────────────────────────────────────────────┘
                            ▲
                            │
                            ▼
┌───────────────────────────────────────────────────────────┐
│                  Background Workers                        │
├───────────────────────────────────────────────────────────┤
│  • Image Processing         • Location Processing         │
│  • Alert Notifications      • Report Generation           │
│  • Data Aggregation         • System Monitoring           │
└───────────────────────────────────────────────────────────┘
                            ▲
                            │
                            ▼
┌───────────────────────────────────────────────────────────┐
│                   Message Queue                            │
├───────────────────────────────────────────────────────────┤
│               RabbitMQ / Redis Queue                       │
└───────────────────────────────────────────────────────────┘
                            ▲
                            │
                            ▼
┌───────────────────────────────────────────────────────────┐
│                   Data Layer                               │
├───────────────────────────────────────────────────────────┤
│  ┌────────────┐ ┌────────────┐ ┌────────────┐           │
│  │ PostgreSQL │ │   Redis    │ │  File      │           │
│  │  (PostGIS) │ │   Cache    │ │  Storage   │           │
│  └────────────┘ └────────────┘ └────────────┘           │
└───────────────────────────────────────────────────────────┘
```

---

## 3. Architectural Patterns

### 3.1 Layered Architecture (MVC)

**Pattern**: Model-View-Controller

**Implementation**:
- **Model**: SQLAlchemy ORM models (Animal, Alert, User, etc.)
- **View**: React components rendering data
- **Controller**: Flask route handlers and service classes

**Benefits**:
- Clear separation of concerns
- Easy to test and maintain
- Well-understood pattern

### 3.2 Repository Pattern

**Purpose**: Abstract data access logic

**Implementation**:
```python
class AnimalRepository:
    def find_by_id(self, animal_id: UUID) -> Animal:
        # Database query logic
    
    def find_all_active(self) -> List[Animal]:
        # Query active animals
    
    def save(self, animal: Animal) -> Animal:
        # Persist animal record
```

**Benefits**:
- Decouples business logic from data access
- Easy to mock for testing
- Centralized query logic

### 3.3 Service Layer Pattern

**Purpose**: Encapsulate business logic

**Implementation**:
```python
class AlertService:
    def __init__(self, alert_repo, ranger_repo, notification_service):
        self.alert_repo = alert_repo
        self.ranger_repo = ranger_repo
        self.notification_service = notification_service
    
    def create_alert(self, alert_data: Dict) -> Alert:
        # Validation
        # Business logic
        # Persistence
        # Trigger notifications
```

**Benefits**:
- Reusable business logic
- Transaction management
- Coordination of multiple repositories

### 3.4 Dependency Injection

**Purpose**: Manage dependencies and improve testability

**Implementation**:
```python
# Flask application factory pattern
def create_app(config_name):
    app = Flask(__name__)
    app.config.from_object(config[config_name])
    
    # Initialize extensions
    db.init_app(app)
    redis_client.init_app(app)
    
    # Register blueprints
    from app.controllers import api_bp
    app.register_blueprint(api_bp, url_prefix='/api/v1')
    
    return app
```

### 3.5 Observer Pattern

**Purpose**: Real-time updates for connected clients

**Implementation**:
- WebSocket server broadcasts events
- Clients subscribe to specific event channels
- Server publishes events when state changes

**Use Cases**:
- Alert notifications
- Live location tracking
- Dashboard updates

### 3.6 Strategy Pattern

**Purpose**: Different algorithms for priority calculation

**Implementation**:
```python
class PriorityStrategy(ABC):
    @abstractmethod
    def calculate(self, alert: Alert) -> Priority:
        pass

class GunShotPriorityStrategy(PriorityStrategy):
    def calculate(self, alert: Alert) -> Priority:
        return Priority.CRITICAL

class HumanDetectionPriorityStrategy(PriorityStrategy):
    def calculate(self, alert: Alert) -> Priority:
        # Complex calculation based on confidence, location, time
        return calculated_priority
```

### 3.7 Factory Pattern

**Purpose**: Create different types of alerts and notifications

**Implementation**:
```python
class AlertFactory:
    @staticmethod
    def create_alert(alert_type: AlertType, **kwargs) -> Alert:
        if alert_type == AlertType.GUNSHOT:
            return GunshotAlert(**kwargs)
        elif alert_type == AlertType.HUMAN_DETECTION:
            return HumanDetectionAlert(**kwargs)
        # ... more types
```

---

## 4. System Components

### 4.1 Frontend Components

#### 4.1.1 Web Application (React.js)

**Responsibilities**:
- User interface rendering
- User input handling
- State management (Redux)
- API communication
- Real-time updates (WebSocket)

**Key Modules**:
```
src/
├── components/
│   ├── Dashboard/
│   ├── Map/
│   ├── AlertList/
│   ├── AnimalTracker/
│   └── Reports/
├── pages/
│   ├── LoginPage.jsx
│   ├── DashboardPage.jsx
│   ├── AlertsPage.jsx
│   └── AnalyticsPage.jsx
├── services/
│   ├── api.js
│   ├── websocket.js
│   └── auth.js
├── redux/
│   ├── store.js
│   ├── slices/
│   └── middleware/
└── utils/
```

**Technology Stack**:
- React 18+
- Redux Toolkit
- Material-UI
- Leaflet.js (maps)
- Recharts (visualizations)
- Socket.IO client

#### 4.1.2 Mobile PWA

**Responsibilities**:
- Optimized UI for field rangers
- Offline capability
- GPS tracking
- Camera access
- Push notifications

**Key Features**:
- Service Worker for offline mode
- IndexedDB for local storage
- Background sync
- Geolocation API

### 4.2 Backend Components

#### 4.2.1 API Gateway

**Technology**: Nginx

**Responsibilities**:
- Request routing
- Load balancing
- SSL termination
- Rate limiting
- CORS handling
- Static file serving

**Configuration**:
```nginx
upstream backend {
    least_conn;
    server backend1:5000;
    server backend2:5000;
    server backend3:5000;
}

server {
    listen 443 ssl http2;
    server_name api.wmpps.org;
    
    ssl_certificate /etc/ssl/certs/wmpps.crt;
    ssl_certificate_key /etc/ssl/private/wmpps.key;
    
    location /api/ {
        proxy_pass http://backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    
    location /ws/ {
        proxy_pass http://websocket_server;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
}
```

#### 4.2.2 Authentication Service

**Technology**: Flask, JWT

**Responsibilities**:
- User authentication
- Token generation and validation
- Password management
- Session management
- Role-based access control

**Key APIs**:
```
POST   /api/v1/auth/login
POST   /api/v1/auth/logout
POST   /api/v1/auth/refresh
POST   /api/v1/auth/forgot-password
POST   /api/v1/auth/reset-password
GET    /api/v1/auth/verify
```

#### 4.2.3 Alert Management Service

**Technology**: Flask, Celery

**Responsibilities**:
- Alert creation and prioritization
- Alert assignment to rangers
- Alert lifecycle management
- Notification triggering

**Key APIs**:
```
GET    /api/v1/alerts
POST   /api/v1/alerts
GET    /api/v1/alerts/{id}
PUT    /api/v1/alerts/{id}
POST   /api/v1/alerts/{id}/assign
POST   /api/v1/alerts/{id}/accept
POST   /api/v1/alerts/{id}/resolve
```

#### 4.2.4 Wildlife Tracking Service

**Technology**: Flask, PostGIS

**Responsibilities**:
- GPS location ingestion
- Animal management
- Movement history
- Geofence checking

**Key APIs**:
```
GET    /api/v1/animals
POST   /api/v1/animals
GET    /api/v1/animals/{id}
GET    /api/v1/animals/{id}/locations
POST   /api/v1/locations
GET    /api/v1/geofences
POST   /api/v1/geofences
```

#### 4.2.5 Camera Trap Service

**Technology**: Flask, TensorFlow

**Responsibilities**:
- Image storage and management
- AI-based detection
- Species identification
- Camera health monitoring

**Key APIs**:
```
GET    /api/v1/cameras
POST   /api/v1/cameras
POST   /api/v1/cameras/{id}/images
GET    /api/v1/cameras/{id}/images
GET    /api/v1/detections
```

#### 4.2.6 Analytics & Reporting Service

**Technology**: Flask, Pandas, Matplotlib

**Responsibilities**:
- Data aggregation
- Statistical analysis
- Report generation
- Hotspot identification

**Key APIs**:
```
GET    /api/v1/analytics/dashboard
GET    /api/v1/analytics/trends
GET    /api/v1/analytics/heatmap
POST   /api/v1/reports/generate
GET    /api/v1/reports/{id}
```

### 4.3 Background Workers

#### 4.3.1 Image Processing Worker

**Technology**: Celery, OpenCV, TensorFlow

**Tasks**:
```python
@celery.task
def process_camera_image(image_id):
    # Load image
    # Preprocess
    # Run AI detection
    # Store detections
    # Generate alerts if threats detected
```

#### 4.3.2 Location Processing Worker

**Technology**: Celery

**Tasks**:
```python
@celery.task
def process_gps_location(location_data):
    # Validate coordinates
    # Store location
    # Check geofences
    # Analyze movement patterns
    # Generate alerts if needed
```

#### 4.3.3 Notification Worker

**Technology**: Celery, Twilio, SMTP

**Tasks**:
```python
@celery.task
def send_notifications(alert_id, ranger_ids):
    # Fetch alert and ranger details
    # Send SMS via Twilio
    # Send email via SMTP
    # Send push notifications
    # Update notification status
```

### 4.4 Data Layer Components

#### 4.4.1 PostgreSQL Database

**Purpose**: Primary data storage

**Key Features**:
- ACID compliance
- PostGIS extension for spatial data
- Full-text search
- JSON support
- Replication support

**Schema Categories**:
- User management
- Wildlife tracking
- Alert management
- Incident records
- Camera traps
- Audit logs

#### 4.4.2 Redis Cache

**Purpose**: In-memory caching and session storage

**Use Cases**:
- Session tokens
- API response caching
- Frequently accessed data
- Rate limiting counters
- Real-time leaderboards

#### 4.4.3 File Storage

**Technology**: Local filesystem or S3-compatible storage

**Stored Items**:
- Camera trap images
- Evidence photos
- Generated reports
- User profile images
- System backups

---

## 5. Component Interactions

### 5.1 Alert Creation Flow

```
GPS Collar/Camera → Gateway → Message Queue → Location/Image Worker
                                                        ↓
                    Alert Service ← Detection/Violation
                           ↓
                    Priority Calculation
                           ↓
                    Database (INSERT alert)
                           ↓
                    Notification Worker → SMS/Email/Push
                           ↓
                    WebSocket → Connected Clients
```

### 5.2 Authentication Flow

```
User → Frontend → API Gateway → Auth Service
                                      ↓
                            Verify Credentials (DB)
                                      ↓
                            Generate JWT Token
                                      ↓
                            Store Session (Redis)
                                      ↓
                   Frontend ← Token + User Data
                            ↓
                   Store Token (localStorage)
                            ↓
            Subsequent Requests (Authorization: Bearer <token>)
```

### 5.3 Data Query Flow

```
User → Frontend → API Gateway → Backend Service
                                      ↓
                            Check Cache (Redis)
                                      ↓
                        [Cache Hit] → Return Data
                                      ↓
                        [Cache Miss] → Query Database
                                      ↓
                            Store in Cache (TTL)
                                      ↓
                            Return Data to Client
```

---

## 6. Deployment Architecture

### 6.1 Development Environment

```
┌─────────────────────────────────────┐
│     Developer Workstation           │
│  ┌──────────┐  ┌──────────┐        │
│  │ Backend  │  │ Frontend │        │
│  │ (Flask)  │  │  (React) │        │
│  │localhost │  │localhost │        │
│  │  :5000   │  │  :3000   │        │
│  └────┬─────┘  └─────────┘         │
│       │                             │
│  ┌────▼────────────┐                │
│  │  PostgreSQL     │                │
│  │  (Docker)       │                │
│  └─────────────────┘                │
└─────────────────────────────────────┘
```

### 6.2 Production Environment (Docker-based)

```
                    Internet
                       ↓
            ┌──────────────────┐
            │  Load Balancer   │
            │     (Nginx)      │
            └────────┬─────────┘
                     │
         ┌───────────┴───────────┐
         │                       │
    ┌────▼────┐             ┌────▼────┐
    │ Backend │             │ Backend │
    │Instance1│             │Instance2│
    └────┬────┘             └────┬────┘
         │                       │
         └───────────┬───────────┘
                     │
    ┌────────────────┴────────────────┐
    │                                 │
┌───▼────┐  ┌──────────┐  ┌──────────▼┐
│Database│  │  Redis   │  │  Message  │
│(Postgres) │  Cache   │  │   Queue   │
└────────┘  └──────────┘  └───────────┘
```

### 6.3 Docker Compose Architecture

```yaml
version: '3.8'

services:
  nginx:
    image: nginx:latest
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
    depends_on:
      - backend
  
  backend:
    build: ./src/backend
    environment:
      - DATABASE_URL=postgresql://user:pass@db:5432/wmpps
      - REDIS_URL=redis://redis:6379/0
    depends_on:
      - db
      - redis
    deploy:
      replicas: 3
  
  frontend:
    build: ./src/frontend
    ports:
      - "3000:80"
  
  db:
    image: postgis/postgis:14-3.2
    environment:
      - POSTGRES_DB=wmpps_db
      - POSTGRES_USER=wmpps_user
      - POSTGRES_PASSWORD=secure_password
    volumes:
      - postgres_data:/var/lib/postgresql/data
  
  redis:
    image: redis:7-alpine
    volumes:
      - redis_data:/data
  
  rabbitmq:
    image: rabbitmq:3-management
    ports:
      - "15672:15672"
  
  celery_worker:
    build: ./src/backend
    command: celery -A app.celery worker --loglevel=info
    depends_on:
      - rabbitmq
      - redis
      - db

volumes:
  postgres_data:
  redis_data:
```

### 6.4 Cloud Deployment (AWS Example)

```
                     Internet
                         ↓
            ┌─────────────────────┐
            │   Route 53 (DNS)    │
            └──────────┬──────────┘
                       │
            ┌──────────▼──────────┐
            │  CloudFront (CDN)   │
            └──────────┬──────────┘
                       │
            ┌──────────▼──────────┐
            │  Application Load   │
            │     Balancer        │
            └──────────┬──────────┘
                       │
         ┌─────────────┴─────────────┐
         │                           │
    ┌────▼────┐                 ┌────▼────┐
    │  ECS    │                 │  ECS    │
    │ Task 1  │                 │ Task 2  │
    │(Backend)│                 │(Backend)│
    └────┬────┘                 └────┬────┘
         │                           │
         └─────────────┬─────────────┘
                       │
    ┌──────────────────┴──────────────────┐
    │                                     │
┌───▼────┐  ┌──────────┐  ┌──────────┐  ┌──────┐
│  RDS   │  │ElastiCache│ │    SQS   │  │  S3  │
│Postgres│  │  (Redis) │  │  Queue   │  │Storage│
└────────┘  └──────────┘  └──────────┘  └───────┘
```

**AWS Services Used**:
- **Route 53**: DNS management
- **CloudFront**: CDN for static assets
- **ALB**: Application Load Balancer
- **ECS/Fargate**: Container orchestration
- **RDS**: Managed PostgreSQL
- **ElastiCache**: Managed Redis
- **SQS**: Message queue
- **S3**: Object storage
- **CloudWatch**: Monitoring and logging
- **IAM**: Access management

---

## 7. Data Flow

### 7.1 GPS Location Data Flow

```
1. GPS Collar (Field)
   └─> GPRS/Satellite transmission
       └─> Gateway Server (receives raw NMEA data)
           └─> Parse and validate
               └─> Publish to Message Queue (RabbitMQ)
                   └─> Location Worker (Celery)
                       ├─> Validate coordinates
                       ├─> Store in PostgreSQL
                       ├─> Check geofences (PostGIS queries)
                       ├─> Analyze movement patterns
                       ├─> Trigger alerts if needed
                       └─> Broadcast to WebSocket clients
                           └─> Update frontend maps in real-time
```

### 7.2 Camera Image Processing Flow

```
1. Camera Trap (Field)
   └─> WiFi/Cellular upload (batch)
       └─> Upload Service
           ├─> Store image in S3/FileSystem
           ├─> Create database record
           └─> Publish to Image Processing Queue
               └─> Image Worker (Celery)
                   ├─> Download image
                   ├─> Preprocess (resize, normalize)
                   ├─> Run AI detection model
                   ├─> Extract features
                   ├─> Identify species
                   ├─> Detect threats (humans, weapons)
                   ├─> Store detections in database
                   ├─> Generate alerts for threats
                   └─> Update camera image status
```

### 7.3 Alert Notification Flow

```
1. Alert Created (by detection service)
   └─> Alert Service
       ├─> Calculate priority
       ├─> Store in database
       ├─> Find nearest rangers
       └─> Queue notification tasks
           └─> Notification Worker (Celery)
               ├─> Parallel execution:
               │   ├─> SMS (Twilio API)
               │   ├─> Email (SMTP)
               │   ├─> Push Notification
               │   └─> In-app notification
               ├─> Store delivery status
               └─> WebSocket broadcast
                   └─> Real-time dashboard update
```

---

## 8. Security Architecture

### 8.1 Authentication & Authorization

**Authentication**:
- JWT (JSON Web Tokens) for stateless authentication
- Token expiration: 30 minutes (access token)
- Refresh token: 7 days
- Password hashing: bcrypt (cost factor 12)

**Authorization**:
- Role-Based Access Control (RBAC)
- Roles: Admin, Manager, Ranger, Analyst, Viewer
- Permissions checked on every API request
- Resource-level access control

### 8.2 Data Security

**Encryption**:
- **In Transit**: TLS 1.3 for all network communication
- **At Rest**: 
  - Database encryption (PostgreSQL encryption)
  - File storage encryption (AES-256)
  - Backup encryption

**Sensitive Data**:
- GPS coordinates: Encrypted in database
- User passwords: Hashed with bcrypt
- API keys: Stored in environment variables
- Audit logs: Immutable records

### 8.3 Network Security

```
┌───────────────────────────────────────┐
│         DMZ (Public Zone)             │
│  ┌─────────────────────────────────┐  │
│  │  Web Application Firewall (WAF) │  │
│  │  - SQL Injection Prevention     │  │
│  │  - XSS Protection               │  │
│  │  - Rate Limiting                │  │
│  └──────────────┬──────────────────┘  │
└─────────────────┼───────────────────────┘
                  │
┌─────────────────┼───────────────────────┐
│      Application Zone (Private)       │
│  ┌───────────────▼──────────────┐     │
│  │   Load Balancer + API Gateway│     │
│  └───────────────┬───────────────┘     │
│                  │                     │
│  ┌───────────────▼───────────────┐    │
│  │  Backend Services (Containers)│    │
│  │  - No direct internet access  │    │
│  │  - Internal network only      │    │
│  └────────────────────────────────┘    │
└─────────────────┼────────────────────────┘
                  │
┌─────────────────┼────────────────────────┐
│       Data Zone (Highly Restricted)    │
│  ┌───────────────▼──────────────┐      │
│  │   Databases & Storage        │      │
│  │   - No external access       │      │
│  │   - Firewall rules strict    │      │
│  │   - Regular backups          │      │
│  └──────────────────────────────┘      │
└─────────────────────────────────────────┘
```

### 8.4 API Security

**Measures**:
1. **Rate Limiting**: 100 requests/minute per user
2. **Input Validation**: All inputs sanitized and validated
3. **SQL Injection Prevention**: Parameterized queries (ORM)
4. **XSS Prevention**: Output encoding, CSP headers
5. **CSRF Protection**: CSRF tokens for state-changing operations
6. **CORS**: Strict origin policy
7. **API Versioning**: `/api/v1/` for backward compatibility

---

## 9. Scalability and Performance

### 9.1 Horizontal Scaling

**Stateless Backend**:
- Backend services are stateless
- Session data stored in Redis
- Can scale horizontally by adding more instances
- Load balancer distributes traffic

**Database Scaling**:
- Read replicas for heavy read workloads
- Connection pooling (max 20 connections per instance)
- Query optimization and indexing

### 9.2 Caching Strategy

**Cache Layers**:
1. **Browser Cache**: Static assets (CSS, JS, images)
2. **CDN Cache**: Static content distribution
3. **Application Cache (Redis)**:
   - User sessions (TTL: 30 min)
   - Frequently accessed data (TTL: 5-15 min)
   - API responses (TTL: 1-5 min)
4. **Database Query Cache**: PostgreSQL query caching

**Cache Invalidation**:
- Time-based expiration (TTL)
- Event-based invalidation (on data updates)
- Cache-aside pattern

### 9.3 Asynchronous Processing

**Use Cases**:
- Image processing (heavy CPU task)
- Report generation (time-consuming)
- Batch notifications (I/O intensive)
- Data aggregation

**Implementation**:
- Celery task queue
- RabbitMQ message broker
- Multiple worker processes
- Task retry mechanism

### 9.4 Database Optimization

**Indexing Strategy**:
```sql
-- Spatial index for geofence queries
CREATE INDEX idx_gps_location_geom ON gps_locations USING GIST (location_geom);

-- Composite index for alert queries
CREATE INDEX idx_alerts_status_priority ON alerts (status, priority, created_at DESC);

-- Foreign key indexes
CREATE INDEX idx_alerts_animal_id ON alerts (animal_id);
```

**Query Optimization**:
- Use of EXPLAIN ANALYZE
- Avoiding N+1 queries (eager loading)
- Pagination for large result sets
- Database connection pooling

---

## 10. Quality Attributes

### 10.1 Performance

**Requirements**:
- API response time: < 500ms (95th percentile)
- Page load time: < 2 seconds
- Map rendering: < 3 seconds for 1000 markers
- Real-time alerts: < 10 seconds from detection to notification

**Strategies**:
- Efficient algorithms (O(n log n) or better)
- Database indexing
- Caching
- Asynchronous processing
- CDN for static assets

### 10.2 Availability

**Target**: 99.5% uptime (43.8 hours downtime/year)

**Strategies**:
- Redundant servers
- Database replication
- Health checks and auto-restart
- Automated backups
- Disaster recovery plan

### 10.3 Maintainability

**Code Quality**:
- Cyclomatic complexity < 10
- Code coverage > 80%
- Consistent coding standards (PEP 8, ESLint)
- Comprehensive documentation

**Architecture**:
- Modular design
- Loose coupling, high cohesion
- Dependency injection
- Clear separation of concerns

### 10.4 Testability

**Testing Levels**:
- Unit tests (pytest, Jest)
- Integration tests (API testing)
- End-to-end tests (Selenium)
- Performance tests (Locust)

**Test Coverage Goals**:
- Critical paths: 100%
- Business logic: > 90%
- Overall: > 80%

### 10.5 Security

**Compliance**:
- OWASP Top 10 mitigations
- Data protection regulations
- Regular security audits
- Penetration testing

---

## Conclusion

The WMPPS architecture is designed to be:
- **Scalable**: Handle growing data and users
- **Reliable**: High availability for critical operations
- **Secure**: Protect sensitive wildlife data
- **Maintainable**: Easy to update and extend
- **Performant**: Real-time responsiveness

The layered architecture with clear separation of concerns, combined with modern technologies and best practices, ensures a robust and future-proof system.

---

**Document Approval**

| Role | Name | Date |
|------|------|------|
| Lead Architect | | |
| Technical Lead | | |
| Project Manager | | |

---

**End of Architecture Design Document**

