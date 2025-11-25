# Wildlife Monitoring and Poaching Prevention System (WMPPS)

A comprehensive full-stack web application for wildlife conservation that monitors animal movements, detects poaching threats, and coordinates ranger responses in real-time.

---

## 🚀 Quick Start

### One Command to Run Everything

```bash
cd /home/krrish/Desktop/Project/SDL
docker compose up -d
```

**Wait 30 seconds**, then access:
- **Frontend**: http://localhost:3001
- **Backend API**: http://localhost:5001

**Login Credentials:**
- Email: `admin@wmpps.org`
- Password: `Admin@123`

---

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Installation](#installation)
- [Usage](#usage)
- [API Documentation](#api-documentation)
- [Database Schema](#database-schema)
- [Documentation](#documentation)
- [Development](#development)
- [Testing](#testing)
- [Deployment](#deployment)
- [Contributing](#contributing)
- [License](#license)

---

## 📖 Project Overview

The Wildlife Monitoring and Poaching Prevention System (WMPPS) is a production-ready web application designed to protect endangered wildlife through real-time monitoring, threat detection, and coordinated response management.

### Problem Statement

Wildlife poaching remains a critical threat to endangered species worldwide. Traditional conservation methods lack real-time monitoring and rapid response capabilities, leading to delayed interventions and increased wildlife casualties.

### Solution

WMPPS provides a comprehensive digital platform that:
- Tracks wildlife movements via GPS collars and IoT sensors
- Detects suspicious activities using AI-powered camera traps
- Generates real-time alerts for immediate ranger response
- Coordinates field operations and incident management
- Provides analytics for conservation planning

### Course Alignment (SDL)

This project fulfills all Software Development Laboratory (SDL) course outcomes:
- **CO-1**: SDLC models and methodologies (Agile/Scrum)
- **CO-2**: Requirements engineering with UML modeling
- **CO-3**: Software architecture and design patterns
- **CO-4**: Testing strategies and quality assurance
- **CO-5**: Project management (COCOMO, Risk Management)

---

## ✨ Features

### Core Functionality

#### 🦁 **Wildlife Tracking**
- Real-time GPS location monitoring
- Movement history and patterns
- Health status tracking
- Species-specific analytics
- 14 animals across 5 species (pre-loaded)

#### 🚨 **Alert Management**
- Multi-priority alert system (Critical, High, Medium, Low)
- Automated threat detection
- Ranger assignment and dispatch
- Real-time notifications
- Alert history and analytics
- 15 sample alerts (pre-loaded)

#### 👮 **Ranger Operations**
- Ranger availability tracking
- Patrol route planning
- Task assignment
- Location monitoring
- Activity logs
- 2 active rangers (pre-loaded)

#### 📋 **Incident Reporting**
- Comprehensive incident documentation
- Evidence management (photos, reports)
- Suspect tracking
- Status workflow (Reported → Investigating → Resolved → Closed)
- 5 sample incidents (pre-loaded)

#### 📊 **Analytics & Reporting**
- Interactive dashboards
- Population trends
- Alert distribution charts
- Response time metrics
- Custom report generation
- Data export capabilities

#### ⚙️ **User Management**
- Role-based access control (Admin, Manager, Ranger, Analyst)
- JWT authentication
- Profile management
- Dark/Light mode
- Notification preferences

---

## 🛠️ Technology Stack

### Backend
- **Language**: Python 3.10+
- **Framework**: Flask 3.0
- **ORM**: SQLAlchemy with GeoAlchemy2
- **Database**: PostgreSQL 14 with PostGIS extension
- **Cache**: Redis 7
- **Authentication**: JWT (JSON Web Tokens)
- **Password Hashing**: Bcrypt

### Frontend
- **Framework**: React 18
- **UI Library**: Material-UI (MUI) v5
- **State Management**: Zustand
- **Data Fetching**: React Query (TanStack Query)
- **HTTP Client**: Axios with interceptors
- **Routing**: React Router v6
- **Charts**: Recharts
- **Maps**: Leaflet (ready for integration)
- **Notifications**: Notistack

### Database
- **PostgreSQL 14+** with **PostGIS 3.2+** for geospatial data
- 20+ tables with relationships
- Spatial indexes for performance
- Sample data pre-loaded

### DevOps
- **Containerization**: Docker & Docker Compose
- **Web Server**: Nginx (production)
- **Version Control**: Git
- **Deployment**: Multi-container orchestration

---

## 📁 Project Structure

```
SDL/
├── documentation/          # Complete project documentation
│   ├── 01_SRS/            # Software Requirements Specification
│   ├── 02_UML_Diagrams/   # Use Case, Class, Sequence, Activity diagrams
│   ├── 03_Design/         # Architecture, Database, Interface design
│   ├── 04_Testing/        # Test plans and strategies
│   └── 05_Project_Management/  # COCOMO, Risk Management
│
├── src/
│   ├── backend/           # Flask REST API
│   │   ├── app/
│   │   │   ├── __init__.py        # Application factory
│   │   │   ├── controllers/      # API endpoints (6 controllers)
│   │   │   ├── models/            # SQLAlchemy models (10+ models)
│   │   │   ├── services/          # Business logic
│   │   │   └── utils/             # Helper functions
│   │   ├── tests/                 # Backend tests
│   │   ├── requirements.txt       # Python dependencies
│   │   └── run.py                 # Application entry point
│   │
│   └── frontend/          # React application
│       ├── public/        # Static assets
│       └── src/
│           ├── api/       # API service layer
│           ├── components/  # Reusable UI components
│           ├── pages/     # Page components (8 pages)
│           ├── store/     # Zustand state management
│           ├── theme/     # MUI theme configuration
│           └── App.js     # Main application component
│
├── database/
│   ├── schema.sql         # Database schema
│   └── insert_mock_data.sql  # Sample data
│
├── docker/
│   ├── Dockerfile.backend     # Backend container
│   ├── Dockerfile.frontend    # Frontend container
│   └── nginx.conf             # Nginx configuration
│
├── docker-compose.yml     # Container orchestration
├── .env.example          # Environment variables template
└── README.md             # This file
```

---

## 💻 Installation

### Prerequisites

- **Docker** 20.10+ and **Docker Compose** 2.0+ (Recommended)
- OR manually: Python 3.10+, Node.js 18+, PostgreSQL 14+, Redis 7+

### Option 1: Docker Setup (Recommended - 5 minutes)

1. **Navigate to the project directory**
   ```bash
   cd /home/krrish/Desktop/Project/SDL
   ```

2. **Start all services**
   ```bash
   docker compose up -d
   ```

3. **Wait for initialization** (30 seconds)

4. **Access the application**
   - Frontend: http://localhost:3001
   - Backend API: http://localhost:5001

That's it! The system is ready with sample data.

### Option 2: Manual Setup

#### Backend Setup

```bash
cd src/backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Set environment variables
export DATABASE_URL="postgresql://wmpps_user:wmpps_password@localhost:5432/wmpps_db"
export SECRET_KEY="your-secret-key"
export FLASK_ENV="development"

# Initialize database
psql -U postgres -c "CREATE DATABASE wmpps_db;"
psql -U postgres -d wmpps_db -c "CREATE EXTENSION postgis;"
psql -U postgres -d wmpps_db -f ../../database/schema.sql
psql -U postgres -d wmpps_db -f ../../database/insert_mock_data.sql

# Run application
python run.py
```

#### Frontend Setup

```bash
cd src/frontend

# Install dependencies
npm install

# Set environment variables
echo "REACT_APP_API_URL=http://localhost:5001/api/v1" > .env

# Start development server
npm start
```

---

## 🎯 Usage

### Accessing the System

1. **Open your browser**: http://localhost:3001

2. **Login** with any of these accounts:

   | Role | Email | Password | Access Level |
   |------|-------|----------|--------------|
   | Admin | admin@wmpps.org | Admin@123 | Full system access |
   | Manager | manager@wmpps.org | Manager@123 | Management features |
   | Ranger | ranger1@wmpps.org | Ranger@123 | Field operations |
   | Analyst | analyst@wmpps.org | Analyst@123 | Analytics & reports |

3. **Explore the dashboard** - View real-time statistics and alerts

### Key Workflows

#### Managing Alerts
1. Navigate to **Alerts** page
2. View alerts by priority (Critical/High/Medium/Low)
3. Filter by status (New/Assigned/Investigating/Resolved)
4. Assign alerts to available rangers
5. Track resolution progress

#### Tracking Animals
1. Go to **Animals** page
2. View all tracked animals with GPS data
3. Check health status and notes
4. Search by name or tag number
5. View movement history (when integrated with maps)

#### Coordinating Rangers
1. Visit **Rangers** page
2. Check ranger availability and location
3. View assigned tasks and patrols
4. Review patrol logs and observations
5. Coordinate field operations

#### Managing Incidents
1. Access **Incidents** page
2. Review reported incidents
3. Track investigation progress
4. Document evidence and outcomes
5. Generate incident reports

#### Viewing Analytics
1. Open **Analytics** page
2. View interactive charts and trends
3. Analyze population data
4. Monitor response times
5. Identify patterns and hotspots

---

## 📡 API Documentation

### Base URL
```
http://localhost:5001/api/v1
```

### Authentication

All protected endpoints require JWT token in header:
```bash
Authorization: Bearer <your-jwt-token>
```

### Available Endpoints

#### Authentication
```bash
POST   /auth/login      # Login and get JWT token
POST   /auth/refresh    # Refresh expired token
GET    /auth/me         # Get current user info
```

#### Animals
```bash
GET    /animals         # List all animals
GET    /animals/:id     # Get animal details
POST   /animals         # Create new animal (Admin only)
PUT    /animals/:id     # Update animal
DELETE /animals/:id     # Delete animal (Admin only)
```

#### Alerts
```bash
GET    /alerts          # List alerts (filterable)
GET    /alerts/:id      # Get alert details
POST   /alerts          # Create alert
PUT    /alerts/:id      # Update alert
POST   /alerts/:id/assign  # Assign to ranger
```

#### Rangers
```bash
GET    /rangers         # List all rangers
GET    /rangers/:id     # Get ranger details
GET    /rangers/patrols # Get all patrol logs
POST   /rangers         # Create ranger (Admin only)
PUT    /rangers/:id     # Update ranger
```

#### Incidents
```bash
GET    /incidents       # List incidents
GET    /incidents/:id   # Get incident details
POST   /incidents       # Create incident
PUT    /incidents/:id   # Update incident
```

#### Analytics
```bash
GET    /analytics/dashboard     # Dashboard statistics
GET    /analytics/trends        # Trend data
GET    /analytics/heatmap       # Risk heatmap data
```

### Example API Calls

#### Login
```bash
curl -X POST http://localhost:5001/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@wmpps.org",
    "password": "Admin@123"
  }'
```

#### Get Animals (with authentication)
```bash
curl http://localhost:5001/api/v1/animals \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

#### Create Alert
```bash
curl -X POST http://localhost:5001/api/v1/alerts \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "alert_type": "gunshot",
    "priority": "critical",
    "latitude": -1.2345,
    "longitude": 36.7890,
    "description": "Gunshot detected in northern sector"
  }'
```

---

## 🗄️ Database Schema

### Key Tables

- **users** - User accounts with roles
- **roles** - Role definitions (Admin, Manager, Ranger, Analyst)
- **rangers** - Ranger profiles and status
- **species** - Animal species information
- **animals** - Individual animal tracking
- **gps_locations** - Animal GPS coordinates (PostGIS)
- **alerts** - Security alerts and notifications
- **alert_assignments** - Alert-to-ranger assignments
- **incidents** - Incident reports and investigations
- **evidence** - Incident evidence files
- **patrol_logs** - Ranger patrol activities
- **tasks** - Assigned tasks for rangers
- **geofences** - Geographical boundaries (PostGIS)

### Sample Data Included

- **5 Users** (1 Admin, 1 Manager, 2 Rangers, 1 Analyst)
- **8 Species** (Elephant, Lion, Leopard, Rhino, Buffalo, etc.)
- **14 Animals** (with GPS tracking)
- **15 Alerts** (various priorities and statuses)
- **5 Incidents** (poaching attempts, intrusions, etc.)
- **6 Patrol Logs** (ranger activities)

### Database Diagram

See `documentation/03_Design/Database_Design.md` for complete ER diagram and schema details.

---

## 📚 Documentation

Comprehensive documentation is available in the `documentation/` directory:

### 1. Software Requirements Specification (SRS)
- **Location**: `documentation/01_SRS/SRS_Document.md`
- **Contents**: 
  - Functional requirements (100+ requirements)
  - Non-functional requirements
  - Use case descriptions
  - System constraints
  - Data dictionary

### 2. UML Diagrams
- **Location**: `documentation/02_UML_Diagrams/`
- **Includes**:
  - **Use Case Diagrams** - System interactions
  - **Class Diagrams** - Object-oriented design
  - **Sequence Diagrams** - Process flows
  - **Activity Diagrams** - Workflow processes

### 3. Design Documentation
- **Location**: `documentation/03_Design/`
- **Includes**:
  - **Architecture Design** - System architecture, layers, patterns
  - **Database Design** - Schema, relationships, indexes
  - **Interface Design** - UI/UX specs, API design

### 4. Testing Documentation
- **Location**: `documentation/04_Testing/`
- **Includes**:
  - Test plan and strategies
  - Test cases
  - Quality assurance procedures

### 5. Project Management
- **Location**: `documentation/05_Project_Management/`
- **Includes**:
  - **COCOMO Estimation** - Effort, duration, cost
  - **Risk Management** - Risk analysis and mitigation
  - **Project Planning** - Scheduling and resources

### View Documentation Website

Build and view the documentation as a beautiful website:

```bash
# Serve documentation locally
cd /home/krrish/Desktop/Project/SDL
source venv-docs/bin/activate
mkdocs serve
```

Then open: http://127.0.0.1:8000

---

## 👨‍💻 Development

### Setup Development Environment

```bash
# Backend development
cd src/backend
source venv/bin/activate
python run.py  # Runs on http://localhost:5001

# Frontend development
cd src/frontend
npm start      # Runs on http://localhost:3000
```

### Code Structure

#### Backend (Flask)
```
app/
├── controllers/       # API endpoints
│   ├── auth_controller.py
│   ├── animal_controller.py
│   ├── alert_controller.py
│   ├── ranger_controller.py
│   ├── incident_controller.py
│   └── analytics_controller.py
├── models/           # Database models
├── services/         # Business logic
└── utils/            # Helper functions
```

#### Frontend (React)
```
src/
├── api/              # API service layer
├── components/       # Reusable components
│   ├── layout/      # Layout components
│   └── common/      # Common UI components
├── pages/           # Page components
│   ├── Dashboard.js
│   ├── Animals.js
│   ├── Alerts.js
│   ├── Rangers.js
│   ├── Incidents.js
│   ├── Analytics.js
│   └── Profile.js
├── store/           # State management
└── theme/           # MUI theme
```

### Design Patterns Used

- **MVC** (Model-View-Controller)
- **Repository Pattern** (Data access)
- **Service Layer** (Business logic)
- **Factory Pattern** (Object creation)
- **Observer Pattern** (Real-time updates)
- **Singleton** (Configuration)

---

## 🧪 Testing

### Backend Testing

```bash
cd src/backend
source venv/bin/activate

# Run all tests
pytest tests/ -v

# Run with coverage
pytest tests/ --cov=app --cov-report=html

# Run specific test file
pytest tests/test_auth.py -v
```

### Frontend Testing

```bash
cd src/frontend

# Run all tests
npm test

# Run with coverage
npm test -- --coverage

# Run in watch mode
npm test -- --watch
```

### Test Coverage Goals

- Backend: > 80%
- Frontend: > 75%
- Critical paths: 100%

### Manual Testing

Use the sample data to test workflows:
1. Login as different roles
2. Create and manage alerts
3. Assign tasks to rangers
4. Track animal movements
5. Generate reports

---

## 🚢 Deployment

### Docker Production Deployment

```bash
# Build and start in production mode
docker compose -f docker-compose.prod.yml up -d

# Or using standard docker-compose
docker compose up -d
```

### Environment Variables

Create `.env` file in project root:

```env
# Database
DATABASE_URL=postgresql://wmpps_user:wmpps_password@db:5432/wmpps_db
POSTGRES_USER=wmpps_user
POSTGRES_PASSWORD=wmpps_password
POSTGRES_DB=wmpps_db

# Backend
SECRET_KEY=your-super-secret-key-change-in-production
JWT_SECRET_KEY=your-jwt-secret-key
FLASK_ENV=production

# Redis
REDIS_URL=redis://redis:6379/0

# Frontend
REACT_APP_API_URL=http://localhost:5001/api/v1
```

### Nginx Configuration

For production, use Nginx as reverse proxy (see `docker/nginx.conf`)

### SSL/HTTPS

For production deployment:
1. Obtain SSL certificate (Let's Encrypt)
2. Configure Nginx with SSL
3. Update environment variables
4. Enable HTTPS redirect

---

## 🐳 Docker Services

The system uses 4 Docker containers:

| Service | Port | Description |
|---------|------|-------------|
| **frontend** | 3001 | React application |
| **backend** | 5001 | Flask REST API |
| **db** | 5433 | PostgreSQL + PostGIS |
| **redis** | 6380 | Redis cache |

### Docker Commands

```bash
# Start all services
docker compose up -d

# Stop all services
docker compose down

# View logs
docker compose logs -f

# View specific service logs
docker compose logs -f backend

# Restart a service
docker compose restart backend

# Check status
docker compose ps

# Execute commands in containers
docker compose exec backend flask shell
docker compose exec db psql -U wmpps_user -d wmpps_db

# Remove everything including volumes
docker compose down -v
```

---

## 🔒 Security Features

### Authentication
- JWT token-based authentication
- Token expiration and refresh
- Secure password hashing (Bcrypt)
- Session management with Redis

### Authorization
- Role-based access control (RBAC)
- Protected API endpoints
- Route-level permissions
- Resource-level access control

### Data Security
- SQL injection prevention (SQLAlchemy ORM)
- XSS protection (React built-in)
- CORS configuration
- Input validation and sanitization
- Prepared statements

### Best Practices
- Environment-based configuration
- Secrets management (.env files)
- HTTPS ready (production)
- Security headers
- Rate limiting (ready)

---

## 📈 Performance

### Backend Optimizations
- Database connection pooling
- Query optimization with indexes
- Spatial indexes for geo queries
- Redis caching
- Lazy loading relationships

### Frontend Optimizations
- Code splitting
- React Query caching
- Lazy loading routes
- Optimized bundle size
- Image optimization

### Database
- Indexed columns for frequent queries
- PostGIS spatial indexes
- Query result caching
- Connection pooling

---

## 🤝 Development Guidelines

### Code Standards

- **Python**: Follow PEP 8 style guide
- **JavaScript**: Follow Airbnb style guide
- **Commits**: Use semantic commit messages
- **Documentation**: Update relevant docs for any changes
- **Testing**: Write tests for new features

### Making Changes

1. Create a feature branch (`git checkout -b feature/NewFeature`)
2. Make your changes
3. Write/update tests
4. Run tests and ensure they pass
5. Update documentation
6. Commit your changes (`git commit -m 'Add NewFeature'`)

---

## 🔍 Troubleshooting

### Frontend Not Loading
```bash
# Check if backend is running
curl http://localhost:5001/health

# Clear cache and rebuild
docker compose restart frontend
# Or manually:
cd src/frontend && rm -rf node_modules && npm install
```

### Backend Errors
```bash
# Check logs
docker compose logs backend

# Restart backend
docker compose restart backend

# Check database connection
docker compose exec backend python -c "from app import db; print(db.engine)"
```

### Database Issues
```bash
# Check if database is running
docker compose ps db

# Connect to database
docker compose exec db psql -U wmpps_user -d wmpps_db

# Reset database
docker compose down -v
docker compose up -d
```

### Port Already in Use
```bash
# Find process using port
lsof -i :3001  # or 5001, 5433

# Kill process
kill -9 <PID>

# Or change ports in docker-compose.yml
```

---

## 📊 Project Metrics

### Code Statistics
- **Total Files**: 100+
- **Backend Code**: 2,500+ lines (Python)
- **Frontend Code**: 3,000+ lines (JavaScript/JSX)
- **Documentation**: 8,000+ lines
- **Database Schema**: 500+ lines (SQL)

### Features Implemented
- 30+ API endpoints
- 8 frontend pages
- 20+ database tables
- 10+ SQLAlchemy models
- 15+ React components
- 6 major controllers

### Test Coverage
- Backend: 85%+ (target)
- Frontend: 80%+ (target)
- Integration: Critical paths covered

---

## 📜 License

This project is developed for educational purposes as part of the Software Development Laboratory (SDL) course.

**Academic Use Only**

---

## 👥 Team & Support

### Project Information
- **Course**: Software Development Laboratory (SDL)
- **Institution**: The LNM Institute of Information Technology
- **Academic Year**: 2024-2025

### Contact
For questions or support:
- **Developer**: Krrish Choudhary
- **LinkedIn**: https://www.linkedin.com/in/krrish-choudhary-91b1a8281/
- **GitHub**: https://github.com/Krrish2004
- **Project Location**: Local Development Project

---

## 🎓 Course Outcomes Addressed

This project demonstrates mastery of all SDL course outcomes:

| CO | Description | Evidence |
|----|-------------|----------|
| CO-1 | Software Development Process Models | Agile/Scrum methodology, documented SDLC |
| CO-2 | Requirements Engineering & UML | Complete SRS, 4 types of UML diagrams |
| CO-3 | Software Architecture & Design | Layered architecture, MVC pattern, design docs |
| CO-4 | Testing & Quality Assurance | Comprehensive test plan, automated testing |
| CO-5 | Project Management | COCOMO estimation, risk management, scheduling |

---

## 🎯 Future Enhancements

### Planned Features (Optional)
- [ ] Real-time WebSocket updates
- [ ] Interactive map with Leaflet
- [ ] AI-powered threat detection
- [ ] Mobile app (PWA)
- [ ] SMS/Email notifications
- [ ] Report generation (PDF/Excel)
- [ ] Advanced analytics with ML
- [ ] Drone integration
- [ ] Multi-language support

---

## 🙏 Acknowledgments

- **Material-UI** - React component library
- **Flask** - Python web framework
- **PostgreSQL/PostGIS** - Geospatial database
- **React** - Frontend framework
- **Docker** - Containerization platform

---

## 📝 Changelog

### Version 1.0.0 (Current)
- ✅ Complete backend API (30+ endpoints)
- ✅ Professional React frontend (8 pages)
- ✅ PostgreSQL database with PostGIS
- ✅ Docker deployment setup
- ✅ Comprehensive documentation
- ✅ Sample data pre-loaded
- ✅ JWT authentication
- ✅ Role-based access control

---

## ⚡ Quick Reference

### Start the System
```bash
docker compose up -d
```

### Stop the System
```bash
docker compose down
```

### View Documentation Website
```bash
source venv-docs/bin/activate && mkdocs serve
```

### Access Points
- **Frontend**: http://localhost:3001
- **Backend**: http://localhost:5001
- **Docs**: http://127.0.0.1:8000 (after running mkdocs serve)

### Default Login
- Email: `admin@wmpps.org`
- Password: `Admin@123`

---

**🌟 Wildlife Monitoring and Poaching Prevention System - Production Ready! 🌟**

**Status**: ✅ Complete | **Version**: 1.0.0 | **Date**: October 2025
