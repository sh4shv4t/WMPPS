# Sequence Diagrams - Wildlife Monitoring and Poaching Prevention System

## 1. User Authentication Sequence Diagram

```plantuml
@startuml
actor User
participant "Web Browser" as Browser
participant "Frontend\n(React)" as Frontend
participant "API Gateway" as API
participant "Auth Service" as Auth
participant "Database" as DB
participant "Redis Cache" as Cache

User -> Browser: Enter credentials
Browser -> Frontend: Login form submission
Frontend -> API: POST /api/v1/auth/login\n{email, password}
API -> Auth: authenticate(email, password)
Auth -> DB: SELECT user WHERE email = ?
DB --> Auth: User record

alt Password Correct
    Auth -> Auth: verify_password(hash, input)
    Auth -> Auth: generate_jwt_token()
    Auth -> Cache: SETEX session_token\n(TTL: 30 min)
    Cache --> Auth: OK
    Auth -> DB: UPDATE last_login
    DB --> Auth: OK
    Auth --> API: {token, user_data, 200}
    API --> Frontend: Success response
    Frontend -> Frontend: Store token in localStorage
    Frontend --> Browser: Redirect to dashboard
    Browser --> User: Show dashboard
else Password Incorrect
    Auth -> DB: INSERT audit_log(failed_login)
    DB --> Auth: OK
    Auth -> Auth: increment_failed_attempts()
    Auth --> API: {error: "Invalid credentials", 401}
    API --> Frontend: Error response
    Frontend --> Browser: Show error message
    Browser --> User: "Invalid credentials"
end

@enduml
```

## 2. GPS Location Update Processing Sequence Diagram

```plantuml
@startuml
participant "GPS Collar" as Collar
participant "Gateway\nServer" as Gateway
participant "Message Queue\n(RabbitMQ)" as Queue
participant "Location\nProcessor" as Processor
participant "Database" as DB
participant "Alert Service" as Alert
participant "Geofence\nChecker" as Geo
participant "Notification\nService" as Notify

Collar -> Gateway: GPRS packet\n{collar_id, lat, lon, timestamp}
Gateway -> Gateway: Parse NMEA data
Gateway -> Queue: Publish location_update event
Queue --> Gateway: ACK

== Asynchronous Processing ==

Queue -> Processor: Consume location_update event
Processor -> DB: SELECT animal WHERE collar_id = ?
DB --> Processor: Animal record

alt Valid Location Data
    Processor -> Processor: validate_coordinates()
    Processor -> DB: INSERT gps_location\n{animal_id, lat, lon, geom, timestamp}
    DB --> Processor: location_id
    
    Processor -> Geo: check_geofences(location, animal)
    Geo -> DB: SELECT geofences WHERE\nST_Contains(boundary, point)
    DB --> Geo: Geofence list
    
    alt Boundary Violation Detected
        Geo -> DB: INSERT boundary_violation
        DB --> Geo: violation_id
        Geo -> Alert: create_alert(\ntype: GEOFENCE_BREACH,\nlocation, animal_id)
        Alert -> DB: INSERT alert
        DB --> Alert: alert_id
        Alert -> Alert: calculate_priority()
        Alert -> DB: SELECT nearest_rangers(location, radius)
        DB --> Alert: Rangers list
        Alert -> Notify: send_notifications(alert, rangers)
        
        par Parallel Notifications
            Notify -> Notify: send_sms(ranger1)
            Notify -> Notify: send_email(ranger1)
            Notify -> Notify: send_push(ranger1)
            Notify -> Notify: send_sms(ranger2)
        end
        
        Notify --> Alert: Notifications sent
        Alert --> Geo: Alert created
    end
    
    Geo --> Processor: Geofence check complete
    Processor --> Queue: ACK (processed)
    
else Invalid Location Data
    Processor -> DB: INSERT error_log
    DB --> Processor: OK
    Processor --> Queue: ACK (failed)
end

@enduml
```

## 3. Alert Generation and Assignment Sequence Diagram

```plantuml
@startuml
participant "Camera Trap" as Camera
participant "Image\nProcessor" as ImgProc
participant "AI Detection\nService" as AI
participant "Alert Service" as Alert
participant "Database" as DB
participant "WebSocket\nServer" as WS
participant "Dispatcher\nUI" as Dispatcher
participant "Notification\nService" as Notify
participant "Ranger\nApp" as Ranger

Camera -> ImgProc: Upload image via HTTP
ImgProc -> DB: INSERT camera_image
DB --> ImgProc: image_id
ImgProc -> AI: analyze_image(image_id)

AI -> AI: Load AI model
AI -> AI: Run object detection
AI -> AI: Extract features

alt Human/Threat Detected
    AI -> DB: INSERT detection\n{type: HUMAN, confidence: 0.95}
    DB --> AI: detection_id
    
    AI -> Alert: create_alert(\ntype: HUMAN_DETECTION,\nlocation: camera_location,\nconfidence: 0.95)
    
    Alert -> Alert: calculate_priority()\n[High - human detected]
    Alert -> DB: INSERT alert\n{type, priority: HIGH, status: NEW}
    DB --> Alert: alert_id
    
    Alert -> WS: broadcast_new_alert(alert_data)
    WS -> Dispatcher: Real-time alert notification
    Dispatcher -> Dispatcher: Display alert in queue
    
    Alert -> DB: SELECT nearest_rangers\n(camera_location, 10km)
    DB --> Alert: Rangers list [R1, R2, R3]
    
    Alert -> Notify: send_immediate_notifications\n(alert, rangers)
    
    par Send Notifications in Parallel
        Notify -> Ranger: SMS to Ranger 1
        Notify -> Ranger: Push notification to Ranger 2
        Notify -> Ranger: SMS to Ranger 3
    end
    
    Ranger --> Notify: Delivery confirmation
    Notify -> DB: UPDATE notifications\n(delivery_status: DELIVERED)
    DB --> Notify: OK
    
    AI --> ImgProc: Detection complete
    
    == Dispatcher Assigns Alert ==
    
    Dispatcher -> Alert: assign_alert(alert_id, ranger_id)
    Alert -> DB: INSERT alert_assignment\n{alert_id, ranger_id, status: PENDING}
    DB --> Alert: assignment_id
    Alert -> WS: broadcast_alert_assigned
    WS -> Ranger: Alert assignment notification
    Ranger -> Ranger: Display alert details
    
    Alert -> Notify: send_assignment_notification(ranger)
    Notify -> Ranger: SMS "Alert #123 assigned to you"
    
    Alert --> Dispatcher: Assignment successful
    Dispatcher -> Dispatcher: Update alert status: ASSIGNED
    
else No Threat Detected
    AI -> DB: INSERT detection\n{type: ANIMAL, species_id: 5}
    DB --> AI: detection_id
    AI --> ImgProc: No threat detected
end

ImgProc --> Camera: Upload complete

@enduml
```

## 4. Alert Response by Ranger Sequence Diagram

```plantuml
@startuml
actor Ranger
participant "Mobile App" as App
participant "API Gateway" as API
participant "Alert Service" as AlertSvc
participant "Ranger Service" as RangerSvc
participant "Database" as DB
participant "WebSocket" as WS
participant "Dispatcher\nDashboard" as Dispatcher
participant "Notification\nService" as Notify

== Ranger Receives Alert ==

WS -> App: alert_assigned event
App -> App: Show notification banner
Ranger -> App: Tap on alert notification
App -> API: GET /api/v1/alerts/{alert_id}
API -> AlertSvc: get_alert_details(alert_id)
AlertSvc -> DB: SELECT alert, location, source
DB --> AlertSvc: Alert details
AlertSvc --> API: Alert data
API --> App: Alert details with map
App --> Ranger: Display alert screen

== Ranger Accepts Alert ==

Ranger -> App: Tap "Accept Assignment"
App -> API: POST /api/v1/alerts/{alert_id}/accept
API -> AlertSvc: accept_assignment(alert_id, ranger_id)
AlertSvc -> DB: UPDATE alert_assignment\nSET status = 'ACCEPTED', accepted_at = NOW()
DB --> AlertSvc: OK
AlertSvc -> DB: UPDATE alert SET status = 'INVESTIGATING'
DB --> AlertSvc: OK

AlertSvc -> WS: broadcast_alert_status_update
WS -> Dispatcher: Alert status changed
Dispatcher -> Dispatcher: Update UI (status: INVESTIGATING)

AlertSvc --> API: Acceptance confirmed
API --> App: Success response
App -> App: Start navigation to location
App --> Ranger: Show route on map

== Ranger Updates Location ==

loop Every 30 seconds while investigating
    App -> API: POST /api/v1/rangers/location\n{lat, lon, timestamp}
    API -> RangerSvc: update_location(ranger_id, location)
    RangerSvc -> DB: UPDATE ranger SET current_location
    DB --> RangerSvc: OK
    RangerSvc -> WS: broadcast_ranger_location
    WS -> Dispatcher: Update ranger position on map
    RangerSvc --> API: Location updated
    API --> App: OK
end

== Ranger Arrives at Scene ==

Ranger -> App: Tap "Arrived at scene"
App -> API: POST /api/v1/alerts/{alert_id}/status\n{status: "ARRIVED"}
API -> AlertSvc: update_alert_status()
AlertSvc -> DB: INSERT status_history
DB --> AlertSvc: OK
AlertSvc -> WS: broadcast_status_update
WS -> Dispatcher: Ranger arrived at scene
AlertSvc --> API: Status updated
API --> App: OK

== Ranger Investigates ==

Ranger -> App: Take photos
App -> App: Capture images
Ranger -> App: Add observations
App -> App: Record text notes
Ranger -> App: Record GPS coordinates

== Ranger Resolves Alert ==

Ranger -> App: Tap "Resolve Alert"
App --> Ranger: Show resolution form

Ranger -> App: Fill form:\n- Resolution type: FALSE_ALARM\n- Notes: "Wind triggered camera"\n- Upload 3 photos
App -> API: POST /api/v1/alerts/{alert_id}/resolve\n{type, notes, evidence}
API -> AlertSvc: resolve_alert(alert_id, resolution_data)

AlertSvc -> DB: BEGIN TRANSACTION
AlertSvc -> DB: INSERT incident (if needed)
DB --> AlertSvc: incident_id

loop For each evidence file
    AlertSvc -> DB: INSERT evidence\n{file_path, description}
    DB --> AlertSvc: evidence_id
end

AlertSvc -> DB: INSERT resolution\n{alert_id, type, summary}
DB --> AlertSvc: resolution_id

AlertSvc -> DB: UPDATE alert\nSET status = 'RESOLVED',\nresolved_at = NOW()
DB --> AlertSvc: OK

AlertSvc -> DB: UPDATE alert_assignment\nSET status = 'COMPLETED'
DB --> AlertSvc: OK

AlertSvc -> DB: COMMIT TRANSACTION
DB --> AlertSvc: Transaction committed

AlertSvc -> WS: broadcast_alert_resolved
WS -> Dispatcher: Alert resolved notification
Dispatcher -> Dispatcher: Move alert to resolved queue

AlertSvc -> Notify: send_resolution_notification\n(assigned_by, alert, resolution)
Notify -> Dispatcher: Email with resolution summary

AlertSvc --> API: Alert resolved successfully
API --> App: Success response
App --> Ranger: "Alert #123 resolved successfully"

@enduml
```

## 5. Camera Image Upload and Analysis Sequence Diagram

```plantuml
@startuml
participant "Camera Trap" as Camera
participant "Upload\nService" as Upload
participant "Storage\n(S3)" as Storage
participant "Message Queue" as Queue
participant "Image\nProcessor" as ImgProc
participant "AI Service" as AI
participant "Database" as DB
participant "Alert Service" as Alert

== Image Capture ==

Camera -> Camera: Motion detected
Camera -> Camera: Capture image
Camera -> Camera: Store locally
Camera -> Camera: Wait for network

== Batch Upload (When Connected) ==

Camera -> Upload: POST /api/v1/cameras/{id}/images\n[image1.jpg, image2.jpg, ...]

loop For each image
    Upload -> Storage: upload_file(image)
    Storage --> Upload: file_url, file_path
    
    Upload -> DB: INSERT camera_image\n{camera_id, file_path, captured_at, metadata}
    DB --> Upload: image_id
    
    Upload -> Queue: publish(image_analysis_task)\n{image_id, file_path, camera_id}
    Queue --> Upload: ACK
end

Upload --> Camera: Upload complete\n{uploaded: 15, failed: 0}

== Asynchronous Image Analysis ==

Queue -> ImgProc: consume(image_analysis_task)
ImgProc -> DB: UPDATE camera_image\nSET processing_status = 'PROCESSING'
DB --> ImgProc: OK

ImgProc -> Storage: download_image(file_path)
Storage --> ImgProc: image_data

ImgProc -> ImgProc: Preprocess image\n- Resize\n- Normalize\n- Enhance

ImgProc -> AI: detect_objects(image_data)
AI -> AI: Load detection model
AI -> AI: Run inference

alt Objects Detected
    AI --> ImgProc: detections[\n  {type: ANIMAL, species: ELEPHANT, conf: 0.96},\n  {type: HUMAN, conf: 0.88}\n]
    
    loop For each detection
        ImgProc -> DB: INSERT detection\n{image_id, type, species_id, confidence, bbox}
        DB --> ImgProc: detection_id
        
        alt Threat Detected (Human, Weapon, Vehicle)
            ImgProc -> Alert: create_threat_alert(\ndetection, camera_location)
            Alert -> Alert: calculate_priority()
            Alert -> DB: INSERT alert
            DB --> Alert: alert_id
            Alert --> ImgProc: Alert created
        end
    end
    
    ImgProc -> DB: UPDATE camera_image\nSET processing_status = 'COMPLETED',\nprocessed = TRUE
    DB --> ImgProc: OK
    
else No Objects Detected
    AI --> ImgProc: empty_detections[]
    ImgProc -> DB: UPDATE camera_image\nSET processing_status = 'COMPLETED',\nprocessed = TRUE
    DB --> ImgProc: OK
end

ImgProc --> Queue: ACK (task complete)

@enduml
```

## 6. Report Generation Sequence Diagram

```plantuml
@startuml
actor Analyst
participant "Web UI" as UI
participant "API Gateway" as API
participant "Report Service" as ReportSvc
participant "Analytics\nService" as Analytics
participant "Database" as DB
participant "Chart\nGenerator" as Chart
participant "PDF\nGenerator" as PDF
participant "Storage" as Storage
participant "Email\nService" as Email

Analyst -> UI: Navigate to Reports
UI -> API: GET /api/v1/reports/templates
API -> ReportSvc: get_templates()
ReportSvc -> DB: SELECT report_templates
DB --> ReportSvc: Template list
ReportSvc --> API: Templates
API --> UI: Available templates
UI --> Analyst: Display report templates

Analyst -> UI: Select "Monthly Incident Report"
UI --> Analyst: Show configuration form

Analyst -> UI: Configure report:\n- Date range: Sept 2025\n- Include: Charts, Maps, Photos\n- Format: PDF

Analyst -> UI: Click "Generate Report"
UI -> API: POST /api/v1/reports/generate\n{template, config, filters}
API -> ReportSvc: generate_report(config)

ReportSvc -> DB: INSERT report\n{type, status: 'GENERATING', user_id}
DB --> ReportSvc: report_id

ReportSvc --> API: {report_id, status: 'GENERATING'}
API --> UI: Report queued (report_id)
UI --> Analyst: "Report is being generated..."

== Asynchronous Report Generation ==

ReportSvc -> Analytics: fetch_incident_data(date_range)
Analytics -> DB: SELECT incidents\nWHERE occurred_at BETWEEN ? AND ?
DB --> Analytics: Incident records
Analytics -> Analytics: Calculate statistics:\n- Total incidents: 45\n- By type, severity\n- Response times
Analytics --> ReportSvc: Aggregated data

ReportSvc -> Analytics: fetch_alert_data(date_range)
Analytics -> DB: SELECT alerts WHERE created_at BETWEEN ? AND ?
DB --> Analytics: Alert records
Analytics -> Analytics: Calculate:\n- Total alerts: 125\n- Resolution rates\n- False alarm rate
Analytics --> ReportSvc: Alert statistics

ReportSvc -> Analytics: generate_hotspot_analysis()
Analytics -> DB: SELECT incidents, locations\nGROUP BY ST_SnapToGrid(location)
DB --> Analytics: Spatial data
Analytics -> Analytics: Perform clustering analysis
Analytics --> ReportSvc: Hotspot coordinates

ReportSvc -> Chart: generate_charts(data)
Chart -> Chart: Create incident trend chart
Chart -> Chart: Create alert priority pie chart
Chart -> Chart: Create response time histogram
Chart --> ReportSvc: Chart images [chart1.png, chart2.png, ...]

ReportSvc -> Chart: generate_heatmap(hotspot_data)
Chart -> Chart: Create risk heatmap overlay
Chart --> ReportSvc: heatmap.png

ReportSvc -> DB: SELECT representative_images\nFROM evidence LIMIT 10
DB --> ReportSvc: Evidence photos

ReportSvc -> PDF: compile_pdf(template, data, charts, images)
PDF -> PDF: Load template
PDF -> PDF: Populate data sections
PDF -> PDF: Embed charts and images
PDF -> PDF: Generate table of contents
PDF -> PDF: Add page numbers
PDF -> PDF: Generate PDF file

PDF --> ReportSvc: report_file.pdf

ReportSvc -> Storage: upload_file(report_file.pdf)
Storage --> ReportSvc: file_url

ReportSvc -> DB: UPDATE report\nSET status = 'COMPLETED',\nfile_path = ?, generated_at = NOW()
DB --> ReportSvc: OK

ReportSvc -> Email: send_notification(\nanalyst.email,\n"Report Ready",\ndownload_link)
Email -> Email: Compose email
Email --> Analyst: Email "Your report is ready"

== Analyst Downloads Report ==

Analyst -> UI: Check report status (polling)
UI -> API: GET /api/v1/reports/{report_id}
API -> ReportSvc: get_report_status(report_id)
ReportSvc -> DB: SELECT report WHERE report_id = ?
DB --> ReportSvc: Report record {status: COMPLETED, file_path}
ReportSvc --> API: Report details
API --> UI: {status: COMPLETED, download_url}
UI --> Analyst: "Report ready - Download"

Analyst -> UI: Click download button
UI -> Storage: GET file_url (authenticated)
Storage --> UI: PDF file stream
UI --> Analyst: Download report.pdf

@enduml
```

## 7. System Backup Sequence Diagram

```plantuml
@startuml
participant "Cron\nScheduler" as Cron
participant "Backup\nService" as Backup
participant "Database" as DB
participant "Redis" as Redis
participant "Storage\n(S3)" as Storage
participant "Encryption\nService" as Encrypt
participant "Email\nService" as Email
participant "Admin" as Admin

== Scheduled Backup (Daily at 2:00 AM) ==

Cron -> Backup: trigger_backup()
Backup -> Backup: Start backup process
Backup -> DB: INSERT backup_log\n{status: 'STARTED', started_at: NOW()}
DB --> Backup: log_id

== Database Backup ==

Backup -> DB: pg_dump wmpps_db
DB -> DB: Lock tables (briefly)
DB -> DB: Export schema and data
DB --> Backup: database_dump.sql (compressed)

Backup -> Backup: Calculate checksum

== Redis Backup ==

Backup -> Redis: BGSAVE
Redis -> Redis: Create RDB snapshot
Redis --> Backup: dump.rdb

== File Storage Backup ==

Backup -> Storage: List objects in buckets
Storage --> Backup: File manifest

== Encryption ==

Backup -> Encrypt: encrypt_backup(\n  database_dump.sql,\n  dump.rdb,\n  manifest.json\n)
Encrypt -> Encrypt: Generate AES-256 key
Encrypt -> Encrypt: Encrypt files
Encrypt --> Backup: Encrypted archive (.enc)

== Upload to Backup Storage ==

Backup -> Storage: upload_to_backup_bucket(\n  backup_2025_10_07.tar.gz.enc\n)
Storage --> Backup: backup_url

== Verify Backup ==

Backup -> Storage: download_and_verify()
Storage --> Backup: Downloaded file
Backup -> Backup: Verify checksum
Backup -> Backup: Test restore (sample)

alt Backup Successful
    Backup -> DB: UPDATE backup_log\nSET status = 'COMPLETED',\ncompleted_at = NOW(),\nfile_size = ?, checksum = ?
    DB --> Backup: OK
    
    Backup -> Email: send_success_notification(admin)
    Email --> Admin: "Backup completed successfully"
    
    == Cleanup Old Backups ==
    Backup -> Storage: list_old_backups(retention: 90 days)
    Storage --> Backup: Old backup list
    loop For each old backup
        Backup -> Storage: delete_object(old_backup)
        Storage --> Backup: Deleted
    end
    
else Backup Failed
    Backup -> DB: UPDATE backup_log\nSET status = 'FAILED', error = ?
    DB --> Backup: OK
    
    Backup -> Email: send_failure_alert(admin)
    Email --> Admin: "URGENT: Backup failed!"
    
    Backup -> Backup: Retry backup (max 3 attempts)
end

Backup -> Backup: End backup process

@enduml
```

## Sequence Diagram Notes

### Key Interactions

1. **Synchronous Operations**:
   - User authentication
   - API requests/responses
   - Database queries (simple reads)

2. **Asynchronous Operations**:
   - GPS location processing
   - Image analysis
   - Report generation
   - Backup operations

3. **Real-time Communication**:
   - WebSocket for live updates
   - Push notifications for alerts
   - SMS for critical notifications

### Performance Considerations

- **Message Queues**: Used for decoupling and handling spikes in load
- **Caching**: Redis used for session management and frequently accessed data
- **Parallel Processing**: Notifications sent in parallel to multiple rangers
- **Batch Operations**: Camera images uploaded in batches

### Error Handling

- Transaction management for critical operations
- Retry mechanisms for network failures
- Fallback notifications (SMS if push fails)
- Audit logging for all state changes

---

**End of Sequence Diagrams**

