# Use Case Diagrams - Wildlife Monitoring and Poaching Prevention System

## 1. System-Level Use Case Diagram

```plantuml
@startuml
left to right direction
skinparam packageStyle rectangle

actor "Field Ranger" as ranger
actor "Alert Dispatcher" as dispatcher
actor "Wildlife Analyst" as analyst
actor "System Administrator" as admin
actor "Conservation Manager" as manager

rectangle "Wildlife Monitoring and Poaching Prevention System" {
  
  package "Wildlife Tracking" {
    usecase "View Animal Locations" as UC1
    usecase "View Movement History" as UC2
    usecase "Register Animal" as UC3
    usecase "Update Animal Profile" as UC4
  }
  
  package "Alert Management" {
    usecase "View Alerts" as UC5
    usecase "Assign Alert" as UC6
    usecase "Respond to Alert" as UC7
    usecase "Resolve Alert" as UC8
    usecase "View Alert History" as UC9
  }
  
  package "Ranger Operations" {
    usecase "Update Location" as UC10
    usecase "Log Patrol Activity" as UC11
    usecase "View Assigned Tasks" as UC12
    usecase "Update Availability Status" as UC13
  }
  
  package "Camera Trap Management" {
    usecase "Register Camera Trap" as UC14
    usecase "Upload Images" as UC15
    usecase "View Camera Status" as UC16
    usecase "Review Detection Results" as UC17
  }
  
  package "Analytics & Reporting" {
    usecase "Generate Reports" as UC18
    usecase "View Analytics Dashboard" as UC19
    usecase "Analyze Movement Patterns" as UC20
    usecase "Identify Hotspots" as UC21
    usecase "Export Data" as UC22
  }
  
  package "System Administration" {
    usecase "Manage Users" as UC23
    usecase "Configure System" as UC24
    usecase "View Audit Logs" as UC25
    usecase "Manage Database Backup" as UC26
  }
  
  package "Incident Management" {
    usecase "Record Incident" as UC27
    usecase "View Incident History" as UC28
    usecase "Update Incident Status" as UC29
  }
}

' External Systems
actor "GPS Collar System" as gps <<System>>
actor "Camera Trap" as camera <<System>>
actor "SMS Gateway" as sms <<System>>

' Ranger relationships
ranger --> UC1
ranger --> UC2
ranger --> UC7
ranger --> UC8
ranger --> UC10
ranger --> UC11
ranger --> UC12
ranger --> UC13
ranger --> UC27

' Dispatcher relationships
dispatcher --> UC5
dispatcher --> UC6
dispatcher --> UC9
dispatcher --> UC12

' Analyst relationships
analyst --> UC1
analyst --> UC2
analyst --> UC18
analyst --> UC19
analyst --> UC20
analyst --> UC21
analyst --> UC22

' Manager relationships
manager --> UC18
manager --> UC19
manager --> UC28

' Admin relationships
admin --> UC3
admin --> UC4
admin --> UC14
admin --> UC23
admin --> UC24
admin --> UC25
admin --> UC26

' System relationships
gps --> UC1 : sends location data
camera --> UC15 : uploads images
UC6 ..> sms : <<include>>
UC7 ..> sms : <<include>>

' Include relationships
UC7 ..> UC27 : <<include>>
UC8 ..> UC27 : <<extend>>
UC18 ..> UC22 : <<include>>

@enduml
```

## 2. Field Ranger Use Case Diagram (Detailed)

```plantuml
@startuml
left to right direction

actor "Field Ranger" as ranger

rectangle "Ranger Operations Module" {
  usecase "Login to System" as login
  usecase "View Dashboard" as dashboard
  usecase "View Active Alerts" as viewAlerts
  usecase "Respond to Alert" as respond
  usecase "Navigate to Location" as navigate
  usecase "Report Arrival" as arrive
  usecase "Investigate Scene" as investigate
  usecase "Collect Evidence" as evidence
  usecase "Take Photos" as photos
  usecase "Record Observations" as observe
  usecase "Resolve Alert" as resolve
  usecase "Log Patrol Activity" as patrol
  usecase "Update Location" as location
  usecase "View Animal Locations" as animals
  usecase "View Assigned Tasks" as tasks
  usecase "Update Availability" as status
  usecase "Send Emergency SOS" as sos
}

ranger --> login
ranger --> dashboard
ranger --> viewAlerts
ranger --> respond
ranger --> patrol
ranger --> location
ranger --> animals
ranger --> tasks
ranger --> status
ranger --> sos

respond ..> navigate : <<include>>
respond ..> arrive : <<include>>
respond ..> investigate : <<include>>
respond ..> resolve : <<include>>

investigate ..> evidence : <<extend>>
investigate ..> photos : <<extend>>
investigate ..> observe : <<include>>

dashboard ..> viewAlerts : <<include>>
dashboard ..> animals : <<include>>
dashboard ..> tasks : <<include>>

@enduml
```

## 3. Alert Management Use Case Diagram

```plantuml
@startuml
left to right direction

actor "Alert Dispatcher" as dispatcher
actor "Field Ranger" as ranger
actor "System" as system <<System>>

rectangle "Alert Management Module" {
  usecase "Generate Alert" as generate
  usecase "Classify Alert" as classify
  usecase "Prioritize Alert" as prioritize
  usecase "View Alert Queue" as queue
  usecase "Filter Alerts" as filter
  usecase "View Alert Details" as details
  usecase "Assign to Ranger" as assign
  usecase "Notify Ranger" as notify
  usecase "Accept Assignment" as accept
  usecase "Respond to Alert" as respond
  usecase "Update Progress" as update
  usecase "Resolve Alert" as resolve
  usecase "Close False Alarm" as falseAlarm
  usecase "Escalate Alert" as escalate
  usecase "View Alert History" as history
}

system --> generate
system --> classify
system --> prioritize
system --> notify

dispatcher --> queue
dispatcher --> filter
dispatcher --> details
dispatcher --> assign
dispatcher --> escalate
dispatcher --> history

ranger --> accept
ranger --> respond
ranger --> update
ranger --> resolve
ranger --> falseAlarm

generate ..> classify : <<include>>
generate ..> prioritize : <<include>>
assign ..> notify : <<include>>
resolve ..> history : <<include>>
falseAlarm ..> history : <<include>>

@enduml
```

## 4. Analytics Use Case Diagram

```plantuml
@startuml
left to right direction

actor "Wildlife Analyst" as analyst
actor "Conservation Manager" as manager

rectangle "Analytics & Reporting Module" {
  usecase "View Analytics Dashboard" as dashboard
  usecase "Analyze Movement Patterns" as movement
  usecase "Generate Heat Maps" as heatmap
  usecase "Identify Hotspots" as hotspots
  usecase "Analyze Incident Trends" as trends
  usecase "Predict Risk Areas" as predict
  usecase "Generate Custom Report" as custom
  usecase "Generate Scheduled Report" as scheduled
  usecase "Export Data" as export
  usecase "Visualize Data" as visualize
  usecase "Compare Time Periods" as compare
  usecase "Filter by Species" as species
  usecase "Filter by Location" as location
}

analyst --> dashboard
analyst --> movement
analyst --> heatmap
analyst --> hotspots
analyst --> trends
analyst --> predict
analyst --> custom
analyst --> export
analyst --> visualize
analyst --> compare

manager --> dashboard
manager --> scheduled
manager --> custom

dashboard ..> visualize : <<include>>
movement ..> visualize : <<include>>
hotspots ..> heatmap : <<include>>

custom ..> species : <<extend>>
custom ..> location : <<extend>>
custom ..> export : <<include>>

@enduml
```

## Use Case Descriptions

### UC1: View Animal Locations

**Actor**: Field Ranger, Wildlife Analyst  
**Description**: View real-time and historical locations of tracked animals on an interactive map.  
**Preconditions**: User is authenticated and authorized.  
**Postconditions**: Animal locations are displayed on the map.

**Main Flow**:
1. User selects "Wildlife Tracking" from the menu
2. System displays interactive map with animal locations
3. User can filter by species, individual animal, or date range
4. System updates the map based on filters
5. User can click on animal markers to view details

**Alternative Flow**:
- If no animals match the filter, system displays "No animals found"
- If GPS data is unavailable, system shows last known location with timestamp

---

### UC5: View Alerts

**Actor**: Field Ranger, Alert Dispatcher  
**Description**: View all alerts with filtering and sorting options.  
**Preconditions**: User is authenticated.  
**Postconditions**: List of alerts is displayed.

**Main Flow**:
1. User navigates to "Alerts" section
2. System retrieves alerts based on user role
3. System displays alerts in a prioritized list
4. User can filter by status, priority, type, or date
5. User can sort by different criteria

**Alternative Flow**:
- Rangers only see alerts in their assigned area
- Dispatchers see all alerts
- If no alerts exist, system displays "No active alerts"

---

### UC7: Respond to Alert

**Actor**: Field Ranger  
**Description**: Ranger responds to an assigned alert and investigates the scene.  
**Preconditions**: Alert is assigned to the ranger.  
**Postconditions**: Alert status is updated, investigation details are recorded.

**Main Flow**:
1. Ranger receives alert notification
2. Ranger opens alert details
3. Ranger accepts the assignment
4. System changes alert status to "Investigating"
5. Ranger navigates to the alert location
6. Ranger reports arrival at the scene
7. Ranger investigates and records observations
8. Ranger uploads photos/evidence
9. Ranger resolves or escalates the alert

**Alternative Flow**:
- If ranger is unavailable, they can decline the assignment
- If scene is unsafe, ranger can request backup
- If it's a false alarm, ranger marks it as such

---

### UC18: Generate Reports

**Actor**: Wildlife Analyst, Conservation Manager  
**Description**: Generate custom or scheduled reports with selected metrics and visualizations.  
**Preconditions**: User has analyst or manager role.  
**Postconditions**: Report is generated and available for download.

**Main Flow**:
1. User navigates to "Reports" section
2. User selects report type (custom or template)
3. User specifies date range and filters
4. User selects metrics and visualizations to include
5. User chooses export format (PDF, Excel, CSV)
6. System generates the report
7. System provides download link
8. User downloads the report

**Alternative Flow**:
- For scheduled reports, system generates automatically at specified intervals
- If data is insufficient, system warns the user
- User can save report configurations for future use

---

### UC23: Manage Users

**Actor**: System Administrator  
**Description**: Create, update, and delete user accounts and manage roles.  
**Preconditions**: User has administrator role.  
**Postconditions**: User accounts are created, modified, or deleted.

**Main Flow**:
1. Admin navigates to "User Management"
2. System displays list of existing users
3. Admin selects an action (Create, Edit, Delete)
4. For Create:
   - Admin enters user details
   - Admin assigns role
   - System sends invitation email
5. For Edit:
   - Admin modifies user details or role
   - System updates user account
6. For Delete:
   - Admin confirms deletion
   - System deactivates user account

**Alternative Flow**:
- If email already exists, system shows error
- Admin can reset user passwords
- Admin can temporarily suspend accounts

---

## Use Case Traceability Matrix

| Use Case ID | Use Case Name | Functional Requirements | Priority |
|-------------|---------------|-------------------------|----------|
| UC1 | View Animal Locations | WT-1, WT-2 | High |
| UC2 | View Movement History | WT-3 | Medium |
| UC3 | Register Animal | WT-5 | Medium |
| UC5 | View Alerts | AM-1, AM-2 | High |
| UC6 | Assign Alert | AM-4 | High |
| UC7 | Respond to Alert | AM-5 | High |
| UC8 | Resolve Alert | AM-6 | Medium |
| UC10 | Update Location | RM-1 | High |
| UC11 | Log Patrol Activity | RM-4 | Medium |
| UC14 | Register Camera Trap | CT-1 | Medium |
| UC15 | Upload Images | CT-2 | High |
| UC18 | Generate Reports | AR-5 | Medium |
| UC19 | View Analytics Dashboard | AR-1, AR-2 | Medium |
| UC23 | Manage Users | UM-1, UM-3 | High |
| UC27 | Record Incident | PD-5 | High |

---

**End of Use Case Diagrams**

